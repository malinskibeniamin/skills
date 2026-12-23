"""Exercise the shipped prompt hooks and workflow handoffs without running an agent."""

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "scripts"))
from markdown_links import inline_targets


def links(page):
    return {(page.parent / target.partition("#")[0]).resolve()
            for _, target in inline_targets(page.read_text()) if "://" not in target}


class NativeRoutes(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        checkout = tempfile.TemporaryDirectory(prefix="target checkout ")
        cls.addClassCleanup(checkout.cleanup)
        cls.checkout = checkout.name
        subprocess.run(["git", "init", "-q", "-b", "feature", cls.checkout], check=True)

    def test_workflow_owners_reach_every_registered_skill(self):
        # Catalog and compatibility-table mentions alone are not call sites.
        owners = {
            "prime/SKILL.md": ["catch-up"],
            "shared/progress-evidence.md": ["catch-up"],
            "shared/T3CODE-NATIVE.md": ["catch-up", "babysit-pr"],
            "shared/delivery-workflow.md": ["full-stop", "full-send", "babysit-pr", "council"],
            "commit-push-pr/SKILL.md": ["file-pr"],
            "commit-push-pr/REFERENCE.md": ["modernize"],
            "review/OPERATING-MODEL.md": ["council", "astra-loop"],
            "agent-watchdog/references/takeover.md": ["takeover"],
            "resolve-pr-feedback/SKILL.md": ["leaving-pr-comments"],
        }
        lock = json.loads((ROOT / "vendor/tstack.lock.json").read_text())
        skills = {skill["name"]: ROOT / skill["registration"] / "SKILL.md" for skill in lock["skills"]}
        self.assertEqual(set(skills), {name for names in owners.values() for name in names})
        contract = ROOT / "shared/TSTACK.md"
        sections = contract.read_text().splitlines()
        for owner, names in owners.items():
            targets = links(ROOT / owner)
            for name in names:
                with self.subTest(owner=owner, skill=name):
                    self.assertIn(skills[name], targets)
                    self.assertIn(contract, links(skills[name]))
                    self.assertIn(f"## {name}", sections)
                    self.assertIn(skills[name], links(ROOT / "codex-skills" / name / "SKILL.md"))
                    self.assertNotIn("disable-model-invocation: true", skills[name].read_text())

    def run_hook(self, host, hook_name, event_name, prior, *, completed=False, **fields):
        manifest = "codex-hooks.json" if host == "codex" else "hooks.json"
        events = json.loads((ROOT / "hooks" / manifest).read_text())["hooks"][event_name]
        command, = [hook["command"] for event in events for hook in event["hooks"]
                    if hook_name in hook["command"]]
        with tempfile.TemporaryDirectory(prefix="hook-session-", dir="/tmp") as session:
            sid = Path(session).name.removeprefix("hook-session-")
            endpoint = Path(session) / "task-endpoint"
            if prior:
                endpoint.write_text(prior + "\n")
            if completed:
                (Path(session) / "task-completed").touch()
            env = {**os.environ, "CLAUDE_PLUGIN_ROOT": str(ROOT), "CODEX_SESSION_ID": "",
                   "CLAUDE_ENV_FILE": "", "HOOK_SESSION_SWEEP_DISABLED": "1",
                   "CAPTURE_TYPECHECK_BASELINE": "0", "CAPTURE_TEST_BASELINE": "0",
                   "CLAUDE_SESSION_ID": sid if host == "claude" else ""}
            event = {"hook_event_name": event_name, "session_id": sid, **fields}
            result = subprocess.run(["bash", "-c", command], input=json.dumps(event), cwd=self.checkout,
                                    env=env, text=True, capture_output=True, check=True, timeout=10)
            output = json.loads(result.stdout)["hookSpecificOutput"] if result.stdout else {}
            if output:
                self.assertEqual(output["hookEventName"], event_name)
            return output.get("additionalContext", ""), endpoint.read_text().strip() if endpoint.exists() else None

    def submit(self, host, prompt, prior="pr"):
        return self.run_hook(host, "intent-detect.sh", "UserPromptSubmit", prior, prompt=prompt)

    def test_session_restoration_routes_only_existing_work(self):
        for host in ("claude", "codex"):
            for source in ("startup", "clear", "resume", "compact"):
                with self.subTest(host=host, source=source):
                    context, endpoint = self.run_hook(host, "session-env.sh", "SessionStart", "local", source=source)
                    self.assertEqual(endpoint, "local")
                    if source in ("resume", "compact"):
                        self.assertIn(str(ROOT / "tstack-skills/catch-up/SKILL.md"), context)
                        self.assertIn("read-only", context)
                    else:
                        self.assertNotIn("catch-up/SKILL.md", context)
            context, _ = self.run_hook(host, "session-env.sh", "SessionStart", "pr", completed=True, source="resume")
            self.assertNotIn("catch-up/SKILL.md", context)

    def test_status_clears_delivery_without_inheriting_action_words(self):
        for prompt in ("Catch me up on the rebase for PR #42", "Where did we leave off?",
                       "Can you give me an update on the fix?", "What's left to fix and ship?",
                       "What did I miss?", "What's the status of PR #42?",
                       "/frontend-skills:catch-up the broken build", "Bring me up to speed",
                       "Is PR #42 ready to merge?", "Where are we with the fix?",
                       "Catch me up on the rebase and push status",
                       "Catch me up on this transcript: ship it, then open a PR",
                       "Catch me up on how to build and ship the fix",
                       "What's blocking this PR?", "Catch up", "Recap this thread",
                       "Any updates on the fix?", "What changed since my last message?",
                       "Is it ready?", "Summarize this thread", "Is this ready to ship?",
                       "Are we ready to ship?", "What's the latest?", "Status?", "Any progress?",
                       "Can you update me on the fix?", "Where do we stand on the rebase?",
                       "Catch me up on how to rebase then push", "Catch me up on how to rebase, then push",
                       "Catch me up, then write a handoff prompt to implement a picker and open a PR",
                       "Where did we leave off? Write a prompt for another agent to build the picker."):
            with self.subTest(prompt=prompt):
                context, endpoint = self.submit("codex", prompt)
                self.assertIsNone(endpoint)
                self.assertIn(str(ROOT / "tstack-skills/catch-up/SKILL.md"), context)
                self.assertIn("read-only", context)
                self.assertNotIn("checkout only", context)
                self.assertNotIn("[SCOPE-LOCK]", context)
                if "#42" in prompt:
                    self.assertIn("PR #42", context)

    def test_quoted_steps_do_not_choose_the_thread_target_or_endpoint(self):
        context, endpoint = self.submit("codex", "Catch me up on “rebase PR #99, then push” for PR #42.")
        self.assertIsNone(endpoint)
        self.assertIn("catch-up/SKILL.md", context)
        self.assertIn("PR #42", context)
        self.assertNotIn("PR #99", context)
        self.assertNotIn("[SCOPE-LOCK]", context)
        self.assertEqual(self.submit("claude", 'Catch me up on "fix it, then push", then commit the fix.')[1], "commit")
        self.assertEqual(self.submit("codex", 'Pick this back up on "fix it, then push".', prior="local")[1], "local")

    def test_issue_is_not_a_pr_even_when_progress_contains_pr(self):
        context, endpoint = self.submit("claude", "Catch me up on the progress in issue #88")
        self.assertIsNone(endpoint)
        self.assertIn("catch-up/SKILL.md", context)
        self.assertNotIn("[PR-CONTEXT]", context)

    def test_resume_and_explicit_follow_up_keep_their_own_endpoint(self):
        for prompt, expected in (("Pick this back up", "local"),
                                 ("Continue where we left off", "local"),
                                 ("Resume this thread about the build fix", "local"),
                                 ("Catch me up, then open a draft PR", "pr"),
                                 ("Where did we leave off? Then open a draft PR", "pr"),
                                 ("/frontend-skills:catch-up, then open a draft PR", "pr"),
                                 ("Catch me up and continue", "local"),
                                 ("Catch me up, then resume", "local"),
                                 ("Pick this back up and fix the build", "local"),
                                 ("Pick this back up and push", "push"),
                                 ("Catch me up and fix it", "local"),
                                 ("Catch me up on the plan to ship it, then commit the fix", "commit"),
                                 ("Catch me up, then fix it but do not push", "local")):
            with self.subTest(prompt=prompt):
                context, endpoint = self.submit("codex", prompt, prior="local")
                self.assertIn("tstack-skills/catch-up/SKILL.md", context)
                self.assertEqual(endpoint, expected)
        self.assertEqual(self.submit("claude", "Catch me up and fix it", prior=None)[1], "push")
        self.assertEqual(self.submit("claude", "Pick this back up and fix CI", prior="pr")[1], "pr")
        # A previous status check may have cleared the hook state. In that
        # case a resume must recover the original stop from the conversation.
        self.assertIsNone(self.submit("codex", "Pick this back up and fix CI", prior=None)[1])

    def test_watch_only_does_not_trigger_delivery(self):
        for prompt in ("Babysit this PR", "Watch PR #42 until the build passes",
                       "Keep an eye on this PR", "Monitor this PR for a fix"):
            with self.subTest(prompt=prompt):
                context, endpoint = self.submit("claude", prompt)
                self.assertIn("tstack-skills/babysit-pr/SKILL.md", context)
                self.assertIsNone(endpoint)
                self.assertNotIn("[SCOPE-LOCK]", context)
        self.assertEqual(self.submit("claude", "Watch this PR and fix CI", prior=None)[1], "push")

    def test_installed_routes(self):
        for host in ("claude", "codex"):
            for prompt, skill in (("Where did we leave off?", "catch-up"),
                                  ("Open a draft PR", "file-pr"),
                                  ("Bring this PR up to date", "modernize"),
                                  ("Get it ready for me to merge", "full-stop"),
                                  ("Watch this PR until CI finishes", "babysit-pr"),
                                  ("Take over this PR", "takeover")):
                with self.subTest(host=host, prompt=prompt):
                    context, _ = self.submit(host, prompt, prior=None)
                    self.assertIn(str(ROOT / f"tstack-skills/{skill}/SKILL.md"), context)
                    self.assertEqual(context.count("tstack-skills/"), 1)

    def test_unrelated_work_and_examples_do_not_route(self):
        for prompt, expected in (("Update the status badge", "push"),
                                 ("Fix the catch-up job", "push"),
                                 ("Explain how to catch up on a PR", None),
                                 ("What's the latest version of TypeScript?", None),
                                 ("What should the new status badge show?", None),
                                 ("Review this PR", None),
                                 ("Explain how to get it ready for me to merge", None),
                                 ("Review this transcript: catch me up, then ship it", None),
                                 ("<hook_prompt>Catch me up on the fix</hook_prompt>", "pr"),
                                 ("> Catch me up\n```\nWhere did we leave off?\n```", "pr")):
            with self.subTest(prompt=prompt):
                context, endpoint = self.submit("claude", prompt)
                self.assertNotIn("tstack-skills/", context)
                self.assertEqual(endpoint, expected)
        for prompt in ("Do not open a PR", "Review the council instructions", "Explain full send"):
            with self.subTest(prompt=prompt):
                context, endpoint = self.submit("codex", prompt, prior=None)
                self.assertNotIn("tstack-skills/", context)
                self.assertIsNone(endpoint)


if __name__ == "__main__":
    unittest.main()
