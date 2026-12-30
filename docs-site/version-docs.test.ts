import { describe, expect, test } from "bun:test";
import { mkdir, mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

import {
  pinSnapshotLinksInText,
  runVersionDocs,
  versionIdFromArguments,
} from "./version-docs.ts";

describe("docs version command", () => {
  test("pins generated links to the archived version", () => {
    expect(versionIdFromArguments(["v4.38.0"])).toBe("v4.38.0");
    expect(versionIdFromArguments(["--force", "v4.38.0"])).toBe("v4.38.0");
    expect(
      pinSnapshotLinksInText(
        "https://github.com/malinskibeniamin/skills/blob/main/tdd/REFERENCE.md",
        "v4.38.0",
      ),
    ).toBe(
      "https://github.com/malinskibeniamin/skills/blob/v4.38.0/tdd/REFERENCE.md",
    );
  });

  test("leaves current docs on main when listing versions", () => {
    expect(versionIdFromArguments([])).toBeUndefined();
  });

  test("freezes archived install commands without changing current or older docs", async () => {
    const root = await mkdtemp(join(tmpdir(), "version-docs-"));
    const blume = join(root, "blume");
    const current = join(root, "content", "_snippets", "codex-install.md");
    const older = join(
      root,
      "content",
      "v4.43.0",
      "_snippets",
      "codex-install.md",
    );
    const archived = join(
      root,
      "content",
      "v4.44.0",
      "_snippets",
      "codex-install.md",
    );
    const command =
      "codex plugin marketplace add {{marketplace}} --ref {{ref}}\n";
    const page = '<include ref="main">/_snippets/codex-install.md</include>\n';

    try {
      await mkdir(join(root, "content", "_snippets"), { recursive: true });
      await mkdir(join(root, "content", "v4.43.0", "_snippets"), {
        recursive: true,
      });
      await writeFile(current, command);
      await writeFile(older, command);
      await writeFile(join(root, "content", "getting-started.mdx"), page);
      await writeFile(
        blume,
        "#!/bin/sh\nmkdir -p content/v4.44.0/_snippets\ncp content/_snippets/codex-install.md content/v4.44.0/_snippets/codex-install.md\ncp content/getting-started.mdx content/v4.44.0/getting-started.mdx\n",
        { mode: 0o755 },
      );

      expect(
        await runVersionDocs({ arguments_: ["v4.44.0"], blume, root }),
      ).toBe(0);
      expect(await readFile(archived, "utf8")).toBe(
        command.replace("{{ref}}", "v4.44.0"),
      );
      expect(await readFile(current, "utf8")).toBe(command);
      expect(await readFile(older, "utf8")).toBe(command);
      expect(
        await readFile(
          join(root, "content", "v4.44.0", "getting-started.mdx"),
          "utf8",
        ),
      ).toBe(
        '<include ref="v4.44.0">/v4.44.0/_snippets/codex-install.md</include>\n',
      );
      expect(
        await readFile(join(root, "content", "getting-started.mdx"), "utf8"),
      ).toBe(page);
    } finally {
      await rm(root, { force: true, recursive: true });
    }
  });

  test("rejects duplicate snapshots even when force is explicit", async () => {
    const root = await mkdtemp(join(tmpdir(), "version-docs-"));
    const marker = join(root, "blume-invoked");
    const blume = join(root, "blume");

    try {
      await mkdir(join(root, "content", "v4.38.0"), { recursive: true });
      await writeFile(blume, "#!/bin/sh\nprintf invoked > blume-invoked\n", {
        mode: 0o755,
      });

      const exitCode = await runVersionDocs({
        arguments_: ["v4.38.0"],
        blume,
        root,
      });

      expect(exitCode).toBe(1);
      expect(await Bun.file(marker).exists()).toBeFalse();

      const forcedExitCode = await runVersionDocs({
        arguments_: ["--force", "v4.38.0"],
        blume,
        root,
      });

      expect(forcedExitCode).toBe(1);
      expect(await Bun.file(marker).exists()).toBeFalse();
    } finally {
      await rm(root, { force: true, recursive: true });
    }
  });

  test("keeps archived skill links pinned to their release tags", async () => {
    const archiveFiles = await Array.fromAsync(
      new Bun.Glob("v*/**/*.{md,mdx}").scan({
        absolute: true,
        cwd: fileURLToPath(new URL("./content", import.meta.url)),
      }),
    );
    // Every release adds pages, so sequential reads can exceed the test timeout.
    const mutableLinks = (
      await Promise.all(
        archiveFiles.map(async (archiveFile) =>
          (
            await readFile(archiveFile, "utf8")
          ).includes("github.com/malinskibeniamin/skills/blob/main/")
            ? [archiveFile]
            : [],
        ),
      )
    ).flat();

    expect(archiveFiles.length).toBeGreaterThan(0);
    expect(mutableLinks).toEqual([]);
  });
});
