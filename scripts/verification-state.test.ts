import { afterEach, expect, setDefaultTimeout, test } from "bun:test";
import {
  existsSync,
  mkdtempSync,
  mkdirSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { basename, join } from "node:path";

setDefaultTimeout(15_000);
const cleanup: string[] = [];

afterEach(() => {
  for (const path of cleanup.splice(0)) {
    rmSync(path, { recursive: true, force: true });
  }
});

function fixture() {
  const root = mkdtempSync(join(tmpdir(), "verification-state-"));
  const state = mkdtempSync("/tmp/hook-session-verification-state-");
  cleanup.push(root, state);
  const session = basename(state).slice("hook-session-".length);
  mkdirSync(join(root, "bin"));
  writeFileSync(
    join(root, "package.json"),
    JSON.stringify({ scripts: { "type:check": "check", test: "bun test" } }),
  );
  writeFileSync(join(root, "index.ts"), "export const value = 1;\n");
  writeFileSync(
    join(root, "bin/bun"),
    [
      "#!/bin/bash",
      'if [ "$2" = "type:check" ]; then exit 0; fi',
      'printf "test\\n" >> "$TEST_CALLS"',
      'printf "%s" "$TEST_OUTPUT"',
      'exit "$TEST_EXIT"',
      "",
    ].join("\n"),
    { mode: 0o755 },
  );
  function git(...args: string[]) {
    const result = Bun.spawnSync(["git", ...args], { cwd: root });
    expect(result.exitCode).toBe(0);
  }
  git("init", "-q");
  git("add", ".");
  git(
    "-c",
    "core.hooksPath=/dev/null",
    "-c",
    "user.name=Fixture",
    "-c",
    "user.email=fixture@example.com",
    "commit",
    "-qm",
    "fixture",
  );
  writeFileSync(join(root, "index.ts"), "export const value = 2;\n");
  writeFileSync(join(state, "session-touched-files"), `${root}/index.ts\n`);
  function run(
    hook: "typecheck-stop" | "starter-typecheck-stop" | "task-completed-gate",
    exit = 0,
    output = "",
    stdinSession = false,
  ) {
    return Bun.spawnSync(
      [
        "/bin/bash",
        new URL(
          hook === "starter-typecheck-stop"
            ? "../frontend-starter-kit/references/quality-gate/scripts/typecheck-stop.sh"
            : `../.claude/hooks/${hook}.sh`,
          import.meta.url,
        ).pathname,
      ],
      {
        cwd: root,
        stdin: Buffer.from(
          JSON.stringify({
            session_id: session,
            hook_event_name:
              hook === "task-completed-gate" ? "TaskCompleted" : "Stop",
            task: { subject: "Finish the implementation" },
          }),
        ),
        env: {
          ...process.env,
          PATH: `${join(root, "bin")}:${process.env.PATH}`,
          CLAUDE_SESSION_ID: stdinSession ? "" : session,
          CODEX_SESSION_ID: "",
          HOOK_METRICS_DISABLED: "1",
          HOOK_STOP_BLOCK_CAP_GUARD: "0",
          HOOK_PROTOCOL: "shell",
          TEST_CALLS: join(root, "test-calls"),
          TEST_EXIT: String(exit),
          TEST_OUTPUT: output,
        },
      },
    );
  }
  return { root, state, run };
}

test.each([
  ["typecheck-stop", false],
  ["starter-typecheck-stop", false],
  ["starter-typecheck-stop", true],
] as const)(
  "a silent failed related-test command records FAIL (%s)",
  (hook, stdinSession) => {
    const f = fixture();
    const result = f.run(hook, 1, "", stdinSession);
    // The starter records findings for its separate quality-gate aggregator.
    expect(result.exitCode).toBe(hook === "typecheck-stop" ? 2 : 0);
    const statusPath = join(f.state, "shared-test-status");
    expect(existsSync(statusPath)).toBe(true);
    expect(readFileSync(statusPath, "utf8").trim()).toBe("FAIL");
    const diagnostics =
      hook === "typecheck-stop"
        ? JSON.parse(result.stderr.toString()).reason
        : readFileSync(join(f.state, "stop-findings"), "utf8");
    expect(diagnostics).toContain("Related tests fail");
  },
);

test.each([false, true])(
  "task completion refreshes a prior failure, stdin session=%s",
  (stdinSession) => {
    const f = fixture();
    expect(
      f.run("typecheck-stop", 1, "broken test", stdinSession).exitCode,
    ).toBe(2);
    expect(
      readFileSync(join(f.state, "shared-test-status"), "utf8").trim(),
    ).toBe("FAIL");
    const result = f.run("task-completed-gate", 0, "", stdinSession);
    expect(result.exitCode).toBe(0);
    expect(result.stderr.toString()).toBe("");
    expect(
      readFileSync(join(f.state, "shared-test-status"), "utf8").trim(),
    ).toBe("PASS");
    expect(readFileSync(join(f.root, "test-calls"), "utf8")).toBe(
      "test\ntest\n",
    );
  },
);

test.each([
  [1, "current failure"],
  [127, ""],
] as const)(
  "task completion still blocks on a current failure (exit %s)",
  (exit, output) => {
    const f = fixture();
    expect(f.run("typecheck-stop", 1, "old failure").exitCode).toBe(2);
    const result = f.run("task-completed-gate", exit, output);
    expect(result.exitCode).toBe(2);
    const { reason } = JSON.parse(result.stderr.toString());
    expect(reason).toContain(`exit ${exit}`);
    expect(reason).toContain(output || "No diagnostics were emitted.");
    expect(
      readFileSync(join(f.state, "shared-test-status"), "utf8").trim(),
    ).toBe("FAIL");
  },
);

test("task completion does not rerun already passing tests", () => {
  const f = fixture();
  expect(f.run("typecheck-stop").exitCode).toBe(0);
  expect(f.run("task-completed-gate", 1).exitCode).toBe(0);
  expect(readFileSync(join(f.root, "test-calls"), "utf8")).toBe("test\n");
});

test("task completion with no recorded result does not invent verification", async () => {
  const f = fixture();
  expect(f.run("task-completed-gate", 1).exitCode).toBe(0);
  expect(await Bun.file(join(f.root, "test-calls")).exists()).toBe(false);
  expect(await Bun.file(join(f.state, "shared-test-status")).exists()).toBe(
    false,
  );
});

test("a prior failure without current session files is not a current verdict", async () => {
  const f = fixture();
  writeFileSync(join(f.state, "shared-test-status"), "FAIL\n");
  writeFileSync(join(f.state, "session-touched-files"), "");
  expect(f.run("task-completed-gate", 1).exitCode).toBe(0);
  expect(await Bun.file(join(f.root, "test-calls")).exists()).toBe(false);
  expect(readFileSync(join(f.state, "shared-test-status"), "utf8").trim()).toBe(
    "FAIL",
  );
});

test("task completion never consumes another worktree's failure state", async () => {
  const f = fixture();
  writeFileSync(join(f.state, "shared-test-status"), "FAIL\n");
  writeFileSync(join(f.state, "bound-worktree"), "/another/worktree\n");
  expect(f.run("task-completed-gate", 1).exitCode).toBe(0);
  expect(await Bun.file(join(f.root, "test-calls")).exists()).toBe(false);
});
