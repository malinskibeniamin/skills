# Bazel 9.4.0: upgrade and use

Use when moving a 9.x repository to [9.4.0](https://github.com/bazelbuild/bazel/releases/tag/9.4.0)
(2026-12-18), when fetches or cache hits fail after that upgrade, or before using a
9.4 flag or Starlark API. Behavior marked **observed** was run on the official 9.3.3 and
9.4.0 macOS arm64 binaries ([probes](research-basis.md#bazel-940-refresh)); the rest
comes from the linked pull requests.

Upstream calls 9.4.0 fully compatible with 9.0.1 and later, and no documented `build`
or `mod` option changed its default since 9.3.3. It still rejects unsafe behavior that
9.3.3 accepted. Rehearse those cases first; they surface in fetches and rulesets, not
in ordinary compile targets. If only the JDK security update is needed, 9.3.3 has it,
unless downloads go through a proxy that needs a password.

**Authenticated proxies:** upstream says 9.1.0 and later 9.x releases could
[send the proxy password to HTTPS download hosts](https://github.com/bazelbuild/bazel/pull/33257).
9.4.0 and the Bazel 10 candidates restrict that header to plain HTTP; the 8.6.0 to 8.9.0
source still does not. A local 9.3.3 probe with a Basic-auth HTTP proxy did **not**
reproduce the leak, so treat this as a reason to upgrade, not as proof of exposure.

## Rehearse without a warm cache

A populated repository cache hides the stricter download rules. **Observed:** a
download that 9.4.0 refuses still passed `build` and `fetch --force` when 9.3.3 had
already cached the file, then failed once that cache was off. A green local upgrade
can therefore fail on a fresh CI runner.

```bash
TARGET=//path/to:existing_test # Replace with a discovered repository target.
export USE_BAZEL_VERSION=9.4.0
bazelisk fetch --force --repository_cache= --repo_contents_cache= "$TARGET"
bazelisk test "$TARGET"
```

The empty values disable those caches for one command; they delete nothing. Run it
with CI's credentials, proxy and downloader config. Then compare the `remote cache
hit` count in the build summary with the same target on the old version.

## Behavior that got stricter

| Change | 9.3.3 | 9.4.0 | Repair |
|---|---|---|---|
| [HTTPS to HTTP redirect](https://github.com/bazelbuild/bazel/pull/33508) | Followed | That URL fails, then the next mirror is tried. **Observed:** `Refusing to follow redirect from https to http` | Point at the final HTTPS URL or fix the mirror |
| [Failing credential helper](https://github.com/bazelbuild/bazel/pull/31744) | Warns, then downloads anonymously | Download fails with the helper's error (**observed**) | Fix or narrow the helper; public hosts may have relied on the anonymous retry |
| [HTTP remote cache certificate](https://github.com/bazelbuild/bazel/pull/33484) | Hostname not checked | Mismatch disables the cache with only a warning. **Observed:** exit 0, action ran locally | Reissue the certificate with the right SAN, or use the name it covers |
| [Repository write through a symlink](https://github.com/bazelbuild/bazel/pull/33259) | Followed the link; **observed** writing into the source tree | `Cannot write outside of the repository directory` | Link individual files instead of a directory you then write into, or use `rctx.copy` |
| [`ctx.actions.declare_symlink`](https://github.com/bazelbuild/bazel/pull/33469) | Could leave the package | Must stay in the current package, like `declare_file` (**observed**) | Declare it from a target in the owning package |
| [Registry `git_repository` source](https://github.com/bazelbuild/bazel/pull/33486) | Unvalidated | `remote` must start with `https://`, `ssh://`, `git://`, `file://` or `git@`; `commit` must be 7 to 64 hex digits; `tag` must not start with `-` | Fix the private registry's `source.json` |

The certificate row applies to `https://` caches only, not `grpcs://`. Never answer
these failures by disabling TLS checks, restoring anonymous access or pinning HTTP.

Two fixes also change results without an error:

- **Native patches now apply fully.** A patch covering several files without
  `diff --git` separators exits 0 on 9.3.3 but leaves the first file unpatched
  (**observed**; [fix](https://github.com/bazelbuild/bazel/pull/31669)). Diff the patched
  repository before and after upgrading; a skipped hunk may now take effect.
- **`exclusive-if-local` tests now run in parallel remotely.**
  [They were serialized before](https://github.com/bazelbuild/bazel/pull/32921). A test
  that needs a shared external resource must use `exclusive`, which also
  [keeps it off remote executors](https://bazel.build/reference/be/common-definitions#common-attributes-tests).

Fallback `test.xml` files gain `bazel.xml.generator` and `bazel.test.status` properties,
and timeouts carry `type="timeout"` (**observed**). Check strict JUnit parsers, then use
these fields to separate timeouts from assertion failures.

## Settings to review

- Move `--cache_computed_file_digests` from `build` to `common` in rc files. `query` and
  `mod` now [use the same cache](https://github.com/bazelbuild/bazel/pull/33306) and resize
  it when the value differs between commands.
- `--file_write_strategy=remote` and `--template_expansion_strategy=remote`
  [keep generated text files off local disk](https://github.com/bazelbuild/bazel/pull/33016).
  Both default to `local` and need a disk or remote cache plus minimal downloads.
  Consider them when many small written files dominate disk use; measure first.
- `--redact_client_env=PATTERN` is a [startup option](https://github.com/bazelbuild/bazel/pull/32853)
  that hides more client variables in the server log. Credential-like names and
  sensitive flags are already redacted. It does not scrub build events or action
  environments. Changing a startup option restarts the server.
- `--experimental_precise_rewinding` is [off by default](https://github.com/bazelbuild/bazel/pull/32953)
  and absent from the help text. Leave it off unless reproducing a rewinding problem.
- `--test_env==HOME` does not unset the default `HOME`. That change was
  [reverted before release](https://github.com/bazelbuild/bazel/pull/32680) and arrives in Bazel 10.

## New tools

| Need | Use |
|---|---|
| Which module registered a toolchain or execution platform, and in what order | `bazel mod show_toolchains --toolchain_type=LABEL`, `bazel mod show_execution_platforms`; add `--output=json` for scripts. [They list candidates](https://github.com/bazelbuild/bazel/pull/33426), not the one selected; use `--toolchain_resolution_debug` for that |
| Add a local module without editing `MODULE.bazel` | [`--inject_module=NAME=PATH`](https://github.com/bazelbuild/bazel/pull/32023). For a module already in the graph use `--override_module`. Add `--lockfile_mode=off` to keep a trial out of the lockfile |
| Edit a local `file://` registry without restarting the server | [`--watch_registry=URL`](https://github.com/bazelbuild/bazel/pull/32075) beside the matching `--registry`; it adds work to every command |
| Find fetched repositories from a script | `bazel info external_directory`, instead of appending `/external` to the output base |
| Watch a remote test live | `--test_output=streamed`, if the [executor supports output streams](https://github.com/bazelbuild/bazel/pull/33181) |
| Trace a flaky action to one worker | `executor_hostname` in the [execution log](https://github.com/bazelbuild/bazel/pull/33273) |

Starlark additions:

- [`ctx.actions.run(stdout=file)`](https://github.com/bazelbuild/bazel/pull/31765) replaces
  shell redirection. Leave the file out of `outputs`; it cannot be combined with
  persistent workers.
- [`copy(src, dst)`](https://github.com/bazelbuild/bazel/pull/32280) on repository and module
  contexts replaces symlinks used as cheap copies. The copy is writable, watched and
  executable by default; pass `executable = False` for data.
- [`File.rlocation_path`](https://github.com/bazelbuild/bazel/pull/32959) replaces paths built by
  hand from `workspace_name` and `short_path`.
- [`module_ctx.root_module` and `defining_module`](https://github.com/bazelbuild/bazel/pull/32960)
  replace hard-coded module names. Either is `None` when that module does not use the
  extension.
- `watch()` accepts several paths in one call.

The release notes omit `stdout`, `copy`, `external_directory` and `--redact_client_env`,
so searching them does not prove a feature is missing. 9.3.3 rejects every flag, command
and API in this section that was probed. Raise `.bazelversion` before using them, and
keep a fallback in published rulesets that support older versions.

## Fixes that matter for agents and long-lived servers

- A killed client [no longer leaves the server holding its lock](https://github.com/bazelbuild/bazel/pull/32963).
  On older versions, a cancelled job can block the next command on that output base.
- `bazel info` between builds [no longer discards completed-target state](https://github.com/bazelbuild/bazel/pull/32420)
  when a disk or remote cache is set. It also [resolves `--platforms` and flag aliases
  like `build`](https://github.com/bazelbuild/bazel/pull/32941), so pass it the build's configs. An
  unknown Starlark flag now fails `bazel info bazel-bin`.
- Shutdown removes stashed sandboxes, `--watchfs` notices case-only directory renames,
  and an empty disk cache [no longer forces repeat remote uploads](https://github.com/bazelbuild/bazel/pull/31987).

## Failures that 9.4.0 fixes

If one of these is the reported symptom, upgrade before building a workaround. These
come from the linked pull requests; only the row marked **observed** was reproduced here.

| Symptom on an older version | Fix |
|---|---|
| Windows: every Starlark test fails analysis when Bash is missing | [Bash is needed only for coverage](https://github.com/bazelbuild/bazel/pull/32289) |
| Windows: DNS fails inside repository rules under `--experimental_strict_repo_env` | [`SYSTEMROOT` and `SYSTEMDRIVE` are kept](https://github.com/bazelbuild/bazel/pull/32879) |
| Windows: the end of `test.log` or `test.xml` is missing | [The wrapper waits for all output](https://github.com/bazelbuild/bazel/pull/32383) |
| `git_repository`: `mismatched algorithms: client sha1; server sha256` | [SHA-256 repositories work](https://github.com/bazelbuild/bazel/pull/33272) |
| `CPU/Platform descriptor ... must not contain /` | [Platform names may contain `/`](https://github.com/bazelbuild/bazel/pull/31705) |
| A path-mapped action gets `bazel-out/cfg` for `ctx.info_file` or `ctx.version_file` | [Status files are no longer mapped](https://github.com/bazelbuild/bazel/pull/33457) |
| A subrule's private tool must be made visible to every rule that uses it | [Visibility is checked from the subrule's package](https://github.com/bazelbuild/bazel/pull/32018) (**observed**) |
| `--keep_going` crashes when a `genquery` scope depends on a failing extension | [Reported as an error](https://github.com/bazelbuild/bazel/pull/31819) |
| A remote build crashes on a pruned runfiles tree after rewinding | [Handled](https://github.com/bazelbuild/bazel/pull/32260) |
| `bazel version` fails outside a workspace when `--downloader_config` is set | [Works](https://github.com/bazelbuild/bazel/pull/32881) |

9.4.0 also [rejects remote server-log paths](https://github.com/bazelbuild/bazel/pull/33485) that would
escape the local log directory.

## Bazel 10 is not a superset yet

10.0.0rc4 (2026-11-19) predates three of the checks above: the HTTPS to HTTP redirect
refusal, repository symlink containment and the `declare_symlink` package check. Tagged
source for rc4 lacks all three. Passing on rc4 does not rehearse 9.4.0, and moving from
9.4.0 to rc4 removes those protections. Check the next candidate's source before
assuming they were carried over.
