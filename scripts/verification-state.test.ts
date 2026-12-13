import {
  afterAll,
  afterEach,
  beforeAll,
  expect,
  setDefaultTimeout,
  test,
} from "bun:test";
import {
  copyFileSync,
  cpSync,
  existsSync,
  mkdtempSync,
  mkdirSync,
  readFileSync,
  realpathSync,
  rmSync,
  symlinkSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { basename, join } from "node:path";
import { fileURLToPath } from "node:url";

setDefaultTimeout(15_000);
const cleanup: string[] = [];
const hooks = fileURLToPath(new URL("../.claude/hooks/", import.meta.url));
const starter = fileURLToPath(
  new URL(
    "../frontend-starter-kit/references/quality-gate/scripts/",
    import.meta.url,
  ),
);
// Seed Git once; each example still owns its working tree and hook state.
const template = mkdtempSync(join(tmpdir(), "verification-template-"));
beforeAll(() => {
  writeFileSync(join(template, "index.ts"), "export const value = 0;\n");
  function git(...args: string[]) {
    const result = Bun.spawnSync(["git", ...args], { cwd: template });
    expect(result.exitCode).toBe(0);
  }
  git("init", "-q");
  git("add", ".");
  git(
    "-c",
    "core.hooksPath=/dev/null",
    "-c",
    "commit.gpgSign=false",
    "-c",
    "user.name=Fixture",
    "-c",
    "user.email=fixture@example.com",
    "commit",
    "-qm",
    "fixture",
  );
});
afterAll(() => rmSync(template, { recursive: true, force: true }));

afterEach(() => {
  for (const path of cleanup.splice(0))
    rmSync(path, { recursive: true, force: true });
});

type Hook =
  | "typecheck-stop"
  | "starter"
  | "task-completed-gate"
  | "stop-dispatch";

function fixture(script = "bun test") {
  const root = mkdtempSync(join(tmpdir(), "verification state-"));
  const state = mkdtempSync("/tmp/hook-session-verification-state-");
  cleanup.push(root, state);
  cpSync(template, root, { recursive: true });
  const session = basename(state).slice("hook-session-".length);
  const localHooks = join(root, ".claude/hooks");
  mkdirSync(localHooks, { recursive: true });
  const bin = join(root, "bin");
  mkdirSync(bin);
  const jq = Bun.which("jq");
  if (!jq) throw new Error("Hook tests require jq");
  symlinkSync(jq, join(bin, "jq"));
  writeFileSync(
    join(root, "package.json"),
    JSON.stringify({ scripts: { "type:check": "check", test: script } }),
  );
  writeFileSync(
    join(bin, "bun"),
    [
      "#!/bin/bash",
      'if [ "$2" = type:check ]; then printf "%s" "$TYPE_OUTPUT"; exit "$TYPE_EXIT"; fi',
      'printf "test\\n" >> "$STATE/calls"',
      'printf "%s\\n" "$@" > "$STATE/args"',
      'printf "%s" "$TEST_OUTPUT"',
      'exit "$TEST_EXIT"',
      "",
    ].join("\n"),
    { mode: 0o755 },
  );
  writeFileSync(join(root, "index.ts"), "export const value = 10;\n");
  function put(name: string, content: string) {
    writeFileSync(join(state, name), content);
  }
  function read(name: string) {
    const file = join(state, name);
    return existsSync(file) ? readFileSync(file, "utf8").trim() : undefined;
  }
  put("session-touched-files", `${root}/index.ts\n`);
  function run(
    hook: Hook,
    {
      exit = 0,
      output = "",
      stdinSession = false,
      retry = false,
      cwd = root,
      typeExit = 0,
      typeOutput = "",
    } = {},
  ) {
    const path =
      hook === "starter"
        ? join(localHooks, "typecheck-stop.sh")
        : join(hook === "stop-dispatch" ? localHooks : hooks, `${hook}.sh`);
    put(
      "event.json",
      JSON.stringify({
        session_id: session,
        hook_event_name:
          hook === "task-completed-gate" ? "TaskCompleted" : "Stop",
        stop_hook_active: retry,
        task_subject: "Finish the implementation",
      }),
    );
    const result = Bun.spawnSync(["/bin/bash", path], {
      cwd,
      stdin: Bun.file(join(state, "event.json")),
      stdout: "pipe",
      stderr: "pipe",
      env: {
        // Do not discover this repository's Vitest in Bun's inherited PATH.
        PATH: `${bin}:/usr/bin:/bin`,
        HOME: root,
        CLAUDE_SESSION_ID: stdinSession ? "" : session,
        CODEX_SESSION_ID: "",
        HOOK_METRICS_DISABLED: "1",
        HOOK_PROTOCOL: "shell",
        STATE: state,
        TEST_EXIT: String(exit),
        TEST_OUTPUT: output,
        TYPE_EXIT: String(typeExit),
        TYPE_OUTPUT: typeOutput,
      },
    });
    return {
      code: result.exitCode,
      err: result.stderr.toString(),
      out: result.stdout.toString(),
    };
  }
  return { root, state, bin, localHooks, put, read, run };
}

test.each(["typecheck-stop", "starter"] as const)(
  "%s records a silent nonzero exit for the stdin session",
  (hook) => {
    const f = fixture();
    if (hook === "starter") {
      // Copy the documented files into a consumer without the plugin tree.
      for (const file of ["typecheck-stop.sh", "test-perf-stop.sh"]) {
        copyFileSync(join(starter, file), join(f.localHooks, file));
      }
      for (const file of ["source-hook-lib.sh", "_hook-lib.sh"]) {
        copyFileSync(join(hooks, file), join(f.localHooks, file));
      }
    }
    const result = f.run(hook, { exit: 1, stdinSession: true });
    expect(result.code).toBe(2);
    expect(f.read("shared-test-status")).toBe("FAIL");
    const diagnostic = JSON.parse(result.err).reason;
    expect(diagnostic).toContain("Related tests fail (exit 1)");
    expect(diagnostic).toContain("No diagnostics were emitted.");
  },
);

test.each([false, true])(
  "a repaired task clears stale diagnostics once (stdin session: %s)",
  (stdinSession) => {
    const f = fixture();
    expect(
      f.run("typecheck-stop", { exit: 1, output: "old failure", stdinSession })
        .code,
    ).toBe(2);
    expect(f.read("shared-test-status")).toBe("FAIL");
    expect(f.read("shared-test-output")).toBe("old failure");
    expect(f.run("task-completed-gate", { stdinSession })).toEqual({
      code: 0,
      err: "",
      out: "",
    });
    expect(f.read("shared-test-status")).toBe("PASS");
    expect(f.read("shared-test-output")).toBeFalsy();
    expect(f.run("task-completed-gate", { exit: 1, stdinSession }).code).toBe(
      0,
    );
    expect(f.read("calls")).toBe("test\ntest");
  },
);

test.each([
  [1, "current failure"],
  [127, ""],
] as const)("a current failure blocks completion (exit %s)", (exit, output) => {
  const f = fixture();
  f.put("shared-test-status", "FAIL\n");
  f.put("shared-test-output", "outdated");
  const result = f.run("task-completed-gate", { exit, output });
  expect(result.code).toBe(2);
  const { reason } = JSON.parse(result.err);
  expect(reason).toContain(`exit ${exit}`);
  expect(reason).toContain(output || "No diagnostics were emitted.");
  expect(reason).toContain("Finish the implementation");
  expect(f.read("shared-test-status")).toBe("FAIL");
  expect(f.read("shared-test-output") ?? "").toBe(output);
});

test.each([
  "unrecorded",
  "passing",
  "no tracking",
  "no overlap",
  "baseline",
  "wrong worktree",
])("task completion does not run or replace evidence: %s", (scenario) => {
  const f = fixture();
  const status = scenario === "passing" ? "PASS" : "FAIL";
  if (scenario !== "unrecorded") f.put("shared-test-status", status);
  if (scenario === "no tracking")
    rmSync(join(f.state, "session-touched-files"));
  if (scenario === "no overlap")
    f.put("session-touched-files", `${f.root}/other.ts\n`);
  if (scenario === "baseline") f.put("dirty-files-baseline", "index.ts\n");
  if (scenario === "wrong worktree")
    f.put("bound-worktree", "/another/worktree\n");
  expect(f.run("task-completed-gate", { exit: 1 }).code).toBe(0);
  expect(f.read("calls")).toBeUndefined();
  expect(f.read("shared-test-status")).toBe(
    scenario === "unrecorded" ? undefined : status,
  );
});

test("no runnable test is not a passing result, even at Stop", () => {
  const f = fixture("");
  f.put("shared-test-status", "FAIL");
  f.put("shared-test-output", "prior failure");
  for (const hook of ["task-completed-gate", "typecheck-stop"] as const) {
    expect(f.run(hook).code).toBe(0);
    expect(f.read("calls")).toBeUndefined();
    expect(f.read("shared-test-status")).toBe("FAIL");
    expect(f.read("shared-test-output")).toBe("prior failure");
  }
  expect(f.read("last-stop")).toContain("tests SKIP");
});

test("Stop and task completion use the same sibling Bun test fallback", () => {
  const f = fixture("");
  writeFileSync(join(f.root, "index.test.ts"), "");
  f.put(
    "session-touched-files",
    `${f.root}/index.ts\n${f.root}/index.test.ts\n`,
  );
  expect(f.run("typecheck-stop", { exit: 1 }).code).toBe(2);
  expect(f.run("task-completed-gate", { exit: 1 }).code).toBe(2);
  expect(f.read("args")?.split("\n")).toEqual([
    "test",
    join(realpathSync(f.root), "index.test.ts"),
  ]);
  expect(f.run("task-completed-gate").code).toBe(0);
  expect(f.read("shared-test-status")).toBe("PASS");
  expect(f.read("calls")).toBe("test\ntest\ntest");
});

test("an edited test is still verified after its source is restored", () => {
  const f = fixture("");
  // Use the real Bun fallback. A stub cannot tell whether this test actually ran.
  rmSync(join(f.bin, "bun"));
  symlinkSync(process.execPath, join(f.bin, "bun"));
  writeFileSync(
    join(f.root, "package.json"),
    JSON.stringify({ scripts: { "type:check": "true" } }),
  );
  const file = join(f.root, "index.test.ts");
  const source = join(f.root, "index.ts");
  const check = (expected: number) =>
    writeFileSync(
      file,
      `import { test, expect } from "bun:test";
     import { value } from "./index";
     test("owned price", () => expect(value).toBe(${expected}));`,
    );
  check(7);
  expect(f.run("typecheck-stop").code).toBe(2);
  writeFileSync(source, "export const value = 0;\n");
  f.put("session-touched-files", `${source}\n${file}\n`);
  const failed = f.run("task-completed-gate");
  expect(failed.code).toBe(2);
  expect(JSON.parse(failed.err).reason).toContain("owned price");
  check(0);
  expect(f.run("task-completed-gate").code).toBe(0);
  expect(f.read("shared-test-status")).toBe("PASS");
});

test("Vitest receives one literal argument per owned path, even from a nested directory", () => {
  const f = fixture("vitest run");
  symlinkSync("bun", join(f.bin, "vitest"));
  const nested = join(f.root, "src");
  mkdirSync(nested);
  const files = ["price list.ts", "src/[id].tsx"];
  for (const file of files) writeFileSync(join(f.root, file), "");
  f.put(
    "session-touched-files",
    `${files.map((file) => join(f.root, file)).join("\n")}\n`,
  );
  f.put("shared-test-status", "FAIL");
  expect(f.run("task-completed-gate", { exit: 1, cwd: nested }).code).toBe(2);
  expect(f.read("args")?.split("\n")).toEqual([
    "related",
    "--run",
    "--passWithNoTests",
    ...files.map((file) => join(realpathSync(f.root), file)),
  ]);
});

test("a configured but missing runner is a failure, not a skip", () => {
  const f = fixture("rstest run");
  f.put("shared-test-status", "FAIL");
  const result = f.run("task-completed-gate");
  expect(result.code).toBe(2);
  expect(JSON.parse(result.err).reason).toContain(
    "Configured test runner 'rstest' not found",
  );
  expect(f.read("shared-test-status")).toBe("FAIL");
});

test.each(["other session", "pre-existing only"])(
  "an ignored type error (%s) never skips the test runner",
  (scenario) => {
    const f = fixture();
    const file = scenario === "other session" ? "other/index.ts" : "index.ts";
    const typeOutput = `${file}(1,1): error TS2322: wrong type`;
    if (scenario === "pre-existing only")
      f.put("typecheck-baseline", `${typeOutput}\n`);
    const result = f.run("typecheck-stop", {
      typeExit: 1,
      typeOutput,
      exit: 1,
    });
    expect(result.code).toBe(2);
    const { reason } = JSON.parse(result.err);
    expect(reason).toContain("Related tests fail");
    expect(reason).not.toContain("TS2322");
    expect(f.read("shared-test-status")).toBe("FAIL");
    expect(f.read("last-stop")).toBe(
      `typecheck FAIL (${scenario}), tests FAIL`,
    );
    expect(f.run("typecheck-stop", { typeExit: 1, typeOutput }).code).toBe(0);
  },
);

test("an unlocated typecheck failure is not evidence of another session's error", () => {
  const f = fixture();
  f.put("typecheck-baseline", "");
  const result = f.run("typecheck-stop", { typeExit: 7 });
  expect(result.code).toBe(2);
  expect(JSON.parse(result.err).reason).toContain("Type check failed (exit 7)");
  expect(f.read("last-stop")).toBe("typecheck FAIL, tests PASS");
});

test("a standalone Stop retry cannot trigger another continuation", () => {
  const f = fixture();
  expect(f.run("typecheck-stop", { exit: 1, retry: true }).code).toBe(0);
  expect(f.read("calls")).toBeUndefined();
});

test.each(["index.ts", "../index.ts", "[compiler] index.ts"])(
  "passing tests cannot hide an owned type error reported as %s",
  (location) => {
    const f = fixture();
    const cwd = location.startsWith("..") ? join(f.root, "pkg") : f.root;
    if (cwd !== f.root) {
      mkdirSync(cwd);
      copyFileSync(join(f.root, "package.json"), join(cwd, "package.json"));
    }
    const result = f.run("typecheck-stop", {
      cwd,
      typeExit: 1,
      typeOutput: `${location}(1,1): error TS2322: wrong type`,
    });
    expect(result.code).toBe(2);
    expect(JSON.parse(result.err).reason).toContain("TS2322");
    expect(f.read("last-stop")).toBe("typecheck FAIL, tests PASS");
  },
);

test("the real typecheck child rechecks a repair, without releasing unresolved work or looping", () => {
  const f = fixture();
  const dir = f.localHooks;
  for (const name of [
    "stop-dispatch.sh",
    "typecheck-stop.sh",
    "source-hook-lib.sh",
    "_hook-lib.sh",
  ]) {
    copyFileSync(join(hooks, name), join(dir, name));
  }
  writeFileSync(
    join(f.root, "skill-manifest.json"),
    JSON.stringify({ "x-stop-dispatch": ["typecheck-stop.sh"] }),
  );
  writeFileSync(
    join(dir, "pr-review-auto-hook.sh"),
    '#!/bin/bash\necho yes > "$STATE/released"\n',
    { mode: 0o755 },
  );
  expect(f.run("stop-dispatch", { exit: 1, stdinSession: true }).code).toBe(2);
  // The child must report a retry failure to the dispatcher even after the
  // session has spent its continuation budget. The dispatcher will not retry.
  f.put("stop-block-count", "6");
  const unresolved = f.run("stop-dispatch", {
    exit: 1,
    retry: true,
    stdinSession: true,
  });
  expect(unresolved.code).toBe(0);
  expect(unresolved.err).toBe("");
  expect(unresolved.out).toContain("Unresolved");
  expect(unresolved.out).toContain("Related tests fail");
  expect(f.read("released")).toBeUndefined();
  expect(f.read("stop-block-count")).toBe("6");
  expect(f.read("shared-test-status")).toBe("FAIL");
  expect(f.run("stop-dispatch", { retry: true, stdinSession: true })).toEqual({
    code: 0,
    out: "",
    err: "",
  });
  expect(f.read("released")).toBe("yes");
  expect(f.read("shared-test-status")).toBe("PASS");
  expect(f.read("calls")).toBe("test\ntest\ntest");
});
