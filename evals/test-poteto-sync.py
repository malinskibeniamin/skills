"""Exercise the vendoring CLI against a synthetic upstream package."""

import json
import subprocess
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / "scripts/vendor-poteto.py"
REVISION = "1234567890abcdef1234567890abcdef12345678"
TDD_OWNER = (
    "---\nname: tdd\ndescription: Test behavior through the public interface.\n---\n"
    "Read [verification](../shared/POTETO-NATIVE.md#verification).\n"
)


class PotetoSyncTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.repo = Path(self.temp.name) / "harness"
        self.source = Path(self.temp.name) / "upstream"
        self.repo.mkdir()
        (self.repo / ".claude-plugin").mkdir()
        (self.repo / ".claude-plugin/plugin.json").write_text(
            json.dumps({"skills": ["./tdd/"], "name": "harness"})
        )
        (self.repo / "tdd").mkdir()
        (self.repo / "tdd/SKILL.md").write_text("existing harness TDD")
        self.write_source("LICENSE", "Copyright fixture author\nMIT\n")
        self.write_source(
            ".cursor-plugin/plugin.json", json.dumps({"version": "1.2.3"})
        )
        for path, title in [
            ("skills/tdd", "tdd"),
            ("skills/poteto-mode", "Poteto Mode"),
            ("automations/benny/skills/setup-benny", "setup-benny"),
        ]:
            self.write_source(
                f"{path}/SKILL.md",
                f'---\nname: {title}\ndescription: "A focused upstream workflow."\n'
                "disable-model-invocation: true\n---\n\nFull upstream instructions.\n",
            )
        self.write_source("skills/tdd/references/example.md", "Supporting evidence\n")
        self.write_source("agents/reviewer.md", "Upstream agent role\n")
        script = self.write_source("skills/poteto-mode/scripts/run.sh", "#!/bin/sh\nexit 0\n")
        script.chmod(0o755)

    def write_source(self, name, content):
        path = self.source / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)
        return path

    def sync(self, *args):
        return subprocess.run(
            ["python3", str(SCRIPT), "--repo-root", str(self.repo), *args],
            capture_output=True,
            text=True,
            check=False,
        )

    def install(self):
        result = self.sync("--source", str(self.source), "--revision", REVISION)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_every_skill_and_support_file_is_shipped_without_collisions(self):
        self.install()
        manifest = json.loads((self.repo / ".claude-plugin/plugin.json").read_text())
        self.assertEqual(
            set(manifest["skills"]),
            {
                "./tdd/",
                "./poteto-skills/poteto-tdd/",
                "./poteto-skills/poteto-mode/",
                "./poteto-skills/poteto-setup-benny/",
            },
        )
        self.assertEqual((self.repo / "tdd/SKILL.md").read_text(), "existing harness TDD")
        for path in self.source.rglob("*"):
            if path.is_file():
                copied = self.repo / "vendor/pstack" / path.relative_to(self.source)
                self.assertEqual(copied.read_bytes(), path.read_bytes())
                self.assertEqual(copied.stat().st_mode & 0o777, path.stat().st_mode & 0o777)
        lock = json.loads((self.repo / "vendor/pstack.lock.json").read_text())
        self.assertEqual(lock["revision"], REVISION)
        self.assertEqual(len(lock["skills"]), 3)
        adapter = (self.repo / "poteto-skills/poteto-tdd/SKILL.md").read_text()
        self.assertIn("name: poteto-tdd\n", adapter)
        self.assertIn("../../vendor/pstack/skills/tdd/SKILL.md", adapter)
        self.assertIn("../../shared/POTETO-COMPATIBILITY.md", adapter)
        self.assertIn("disable-model-invocation: true", adapter)
        result = self.sync("--check")
        self.assertEqual(result.returncode, 0, result.stderr)


    def test_refresh_discovers_new_skills_and_is_idempotent(self):
        self.install()
        self.write_source(
            "skills/future-upstream-workflow/SKILL.md",
            "---\nname: new-workflow\ndescription: A future upstream addition.\n---\nBody\n",
        )
        self.install()
        adapter = self.repo / "poteto-skills/poteto-future-upstream-workflow/SKILL.md"
        self.assertTrue(adapter.is_file())
        self.assertNotIn("disable-model-invocation: true", adapter.read_text())
        before = {p.relative_to(self.repo): p.read_bytes() for p in self.repo.rglob("*") if p.is_file()}
        self.install()
        after = {p.relative_to(self.repo): p.read_bytes() for p in self.repo.rglob("*") if p.is_file()}
        self.assertEqual(before, after)

    def test_folded_description_preserves_source_and_explicit_invocation(self):
        original = self.write_source(
            "skills/make-bot-ui/SKILL.md",
            "---\nname: make-bot-ui\ndescription: >-\n"
            "  Build a custom UI that wakes a bot\n"
            "  over a webhook.\n"
            "disable-model-invocation: true\n---\nFull instructions.\n",
        ).read_bytes()
        self.install()
        lock = json.loads((self.repo / "vendor/pstack.lock.json").read_text())
        skill = next(s for s in lock["skills"] if s["name"] == "poteto-make-bot-ui")
        self.assertEqual(skill["description"], "Poteto: Build a custom UI that wakes a bot over a webhook.")
        adapter = (self.repo / "poteto-skills/poteto-make-bot-ui/SKILL.md").read_text()
        self.assertIn("disable-model-invocation: true\n", adapter)
        self.assertEqual((self.repo / "vendor/pstack/skills/make-bot-ui/SKILL.md").read_bytes(), original)
        result = self.sync("--check")
        self.assertEqual(result.returncode, 0, result.stderr)

        # Earlier importers recorded the folded marker instead of its text.
        skill["description"] = "Poteto: >-"
        (self.repo / "vendor/pstack.lock.json").write_text(json.dumps(lock))
        self.assertNotEqual(self.sync("--check").returncode, 0)
        self.install()
        self.assertEqual(self.sync("--check").returncode, 0)

    def test_refresh_keeps_registration_positions_across_other_vendor_groups(self):
        self.install()
        path = self.repo / ".claude-plugin/plugin.json"
        manifest = json.loads(path.read_text())
        manifest["skills"].insert(2, "./matt-skills/matt-tdd/")
        manifest["skills"].append("./t3code-skills/vendored-assets/")
        path.write_text(json.dumps(manifest, indent=4) + "\n")
        before = path.read_bytes()
        self.install()
        self.assertEqual(path.read_bytes(), before, "No-op imports must not move registrations")

        (self.source / "skills/tdd/SKILL.md").unlink()
        self.write_source(
            "skills/why/SKILL.md",
            "---\nname: why\ndescription: Explain a recorded design decision.\n---\nBody\n",
        )
        self.install()
        self.assertEqual(json.loads(path.read_text())["skills"], [
            "./tdd/", "./poteto-skills/poteto-setup-benny/", "./matt-skills/matt-tdd/",
            "./poteto-skills/poteto-mode/", "./poteto-skills/poteto-why/",
            "./t3code-skills/vendored-assets/",
        ])
        self.assertFalse((self.repo / "poteto-skills/poteto-tdd").exists())
        before = path.read_bytes()
        self.install()
        self.assertEqual(path.read_bytes(), before)

    def test_adapter_metadata_is_bounded_without_rewriting_upstream(self):
        source = self.write_source(
            "skills/tdd/SKILL.md",
            '---\nname: tdd\ndescription: "Use when writing tests — ' + "detail " * 50
            + '"\ndisable-model-invocation: true\n---\nFull instructions.\n',
        )
        original = source.read_bytes()
        self.install()
        adapter = (self.repo / "poteto-skills/poteto-tdd/SKILL.md").read_text()
        description = json.loads(adapter.split("description: ", 1)[1].splitlines()[0])
        self.assertLessEqual(len(description), 100)
        self.assertTrue(description.isascii())
        self.assertNotIn("Use when", description)
        self.assertIn("disable-model-invocation: true", adapter)
        self.assertEqual((self.repo / "vendor/pstack/skills/tdd/SKILL.md").read_bytes(), original)

    def test_native_routing_checks_complete_sources_and_reachable_owners(self):
        self.install()
        native = self.repo / "shared/POTETO-NATIVE.md"
        native.parent.mkdir()
        guidance = (
            "# Native Poteto composition\n\n## Verification\n\n"
            "Owner: [TDD](../tdd/SKILL.md).\n\n"
            "Sources: [tdd](../vendor/pstack/skills/tdd/SKILL.md), "
            "[mode](../vendor/pstack/skills/poteto-mode/SKILL.md), "
            "[setup](../vendor/pstack/automations/benny/skills/setup-benny/SKILL.md).\n"
        )
        owner = self.repo / "tdd/SKILL.md"
        owner.write_text(TDD_OWNER)
        native.write_text(guidance)
        before = {p: p.read_bytes() for p in self.repo.rglob("*") if p.is_file()}
        result = self.sync("--check-routing")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(before, {p: p.read_bytes() for p in self.repo.rglob("*") if p.is_file()})

        native.write_text(guidance.replace("[tdd](../vendor/pstack/skills/tdd/SKILL.md), ", ""))
        result = self.sync("--check-routing")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Unrouted Poteto skills", result.stderr)

        native.write_text(guidance)
        owner.write_text("Existing TDD without automatic composition.\n")
        result = self.sync("--check-routing")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("does not load", result.stderr)

        owner.write_text(TDD_OWNER)
        native.write_text(guidance.replace("../tdd/SKILL.md", "../missing/SKILL.md"))
        result = self.sync("--check-routing")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Broken Poteto reference", result.stderr)

    def test_native_guidance_needs_a_discoverable_owner_not_an_example_or_manual_command(self):
        self.install()
        native = self.repo / "shared/POTETO-NATIVE.md"
        native.parent.mkdir()
        sources = ", ".join(
            f"[{skill['name']}](../vendor/pstack/{skill['source']})"
            for skill in json.loads((self.repo / "vendor/pstack.lock.json").read_text())["skills"]
        )
        guidance = (
            "# Native composition\n\n## Verification\n\nOwner: [TDD](../tdd/SKILL.md).\n\n"
            f"Sources: {sources}.\n"
        )
        native.write_text(guidance)
        owner = self.repo / "tdd/SKILL.md"
        owner.write_text(TDD_OWNER)
        self.assertEqual(self.sync("--check-routing").returncode, 0)
        header, link = TDD_OWNER.rsplit("Read ", 1)
        for example in [f"`{link.strip()}`", f"```md\n{link}```"]:
            owner.write_text(header + example)
            self.assertIn("does not load", self.sync("--check-routing").stderr)
        for invalid in (
            TDD_OWNER.replace("name: tdd", "name: tdd\ndisable-model-invocation: true"),
            TDD_OWNER.replace("name: tdd\n", ""),
            TDD_OWNER.replace("Test behavior through the public interface.", '""'),
        ):
            owner.write_text(invalid)
            self.assertIn("no automatic owner", self.sync("--check-routing").stderr)
        owner.write_text(TDD_OWNER)
        native.write_text(f"```md\n{guidance}```\n")
        self.assertIn("Unrouted Poteto skills", self.sync("--check-routing").stderr)
        native.write_text(guidance)
        manifest = self.repo / ".claude-plugin/plugin.json"
        plugin = json.loads(manifest.read_text())
        plugin["skills"].remove("./tdd/")
        manifest.write_text(json.dumps(plugin))
        self.assertIn("Unregistered Poteto owner", self.sync("--check-routing").stderr)

    def test_native_routing_checks_section_targets_not_only_files(self):
        self.install()
        native = self.repo / "shared/POTETO-NATIVE.md"
        native.parent.mkdir()
        guide = self.repo / "shared/recovery.md"
        guide.write_text("# Recovery\n\n## Retry safely\n\nReconcile observed state.\n")
        sources = ", ".join(
            f"[{skill['name']}](../vendor/pstack/{skill['source']})"
            for skill in json.loads((self.repo / "vendor/pstack.lock.json").read_text())["skills"]
        )
        guidance = (
            "# Native Poteto composition\n\n## Verification\n\n"
            "Owner: [TDD](../tdd/SKILL.md).\n\n"
            "See [this branch](#verification).\n\n"
            "Read [recovery](recovery.md#retry-safely).\n\n"
            f"Sources: {sources}.\n"
        )
        native.write_text(guidance)
        (self.repo / "tdd/SKILL.md").write_text(TDD_OWNER)
        self.assertEqual(self.sync("--check-routing").returncode, 0)
        native.write_text(guidance.replace("#retry-safely", "#missing-section"))
        result = self.sync("--check-routing")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Broken Poteto section: recovery.md#missing-section", result.stderr)

        native.write_text(guidance.replace(
            "[this branch](#verification)", "[this branch](#missing-local-section)"
        ))
        result = self.sync("--check-routing")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Broken Poteto section: #missing-local-section", result.stderr)

        native.write_text(guidance)
        guide.write_text("# Recovery\n\n```md\n## Retry safely\n```\n")
        result = self.sync("--check-routing")
        self.assertNotEqual(result.returncode, 0, "A fenced example is not a navigable heading")
        self.assertIn("Broken Poteto section", result.stderr)

    def test_refresh_includes_measurement_and_correction_skills(self):
        additions = ["benchmark-checklist", "correct", "principle-explain-the-number"]
        for name in additions:
            self.write_source(
                f"skills/{name}/SKILL.md",
                f'---\nname: {name}\ndescription: "An explicit upstream workflow."\n'
                "disable-model-invocation: true\n---\nUnchanged upstream instructions.\n",
            )
        self.install()
        manifest = json.loads((self.repo / ".claude-plugin/plugin.json").read_text())
        for name in additions:
            with self.subTest(skill=name):
                self.assertEqual(manifest["skills"].count(f"./poteto-skills/poteto-{name}/"), 1)
                adapter = (self.repo / f"poteto-skills/poteto-{name}/SKILL.md").read_text()
                description = json.loads(adapter.split("description: ", 1)[1].splitlines()[0])
                self.assertTrue(25 <= len(description) <= 64)
                self.assertTrue(description.isascii())
                self.assertIn("disable-model-invocation: true\n", adapter)
                self.assertEqual(
                    (self.repo / f"vendor/pstack/skills/{name}/SKILL.md").read_bytes(),
                    (self.source / f"skills/{name}/SKILL.md").read_bytes(),
                )
        self.assertEqual(self.sync("--check").returncode, 0)

    def test_model_rule_uses_only_host_routes_without_writes(self):
        config = self.repo / "config/model-routing.json"
        config.parent.mkdir()
        config.write_text(json.dumps({
            "models": {"claude-opus-5-6": {}, "gpt-6.3-astra": {}},
            "selection": {"preferred_models": ["claude-opus-5-6", "gpt-6.3-astra"]},
            "quality_first": {
                "default": {"model": "claude-opus-5-6", "effort": "xhigh"},
                "hard": {"model": "gpt-6.3-astra", "efforts": ["persistent", "xhigh"]},
                "review": {
                    "primary": {"model": "gpt-6.3-astra", "effort": "xhigh"},
                    "secondary": {"model": "claude-opus-5-6", "effort": "xhigh"},
                },
            },
        }))
        before = config.read_bytes()
        result = self.sync("--model-rule")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("alwaysApply: true\n", result.stdout)
        self.assertIn("feature, refactoring: claude-opus-5-6-xhigh\n", result.stdout)
        self.assertIn("reflect tooling: gpt-6.3-astra-xhigh\n", result.stdout)
        self.assertIn("hardest tasks: gpt-6.3-astra-xhigh\n", result.stdout)
        self.assertNotIn("budget: large", result.stdout)
        self.assertIn("interrogate reviewers: gpt-6.3-astra-xhigh, claude-opus-5-6-xhigh\n", result.stdout)
        self.assertNotIn("grok", result.stdout.lower())
        self.assertEqual(config.read_bytes(), before)
        self.assertEqual(sorted(p.name for p in self.repo.iterdir()), [".claude-plugin", "config", "tdd"])
        for location, value in [
            ("default", {"model": "grok-4.7", "effort": "xhigh"}),
            ("default", {"model": "auto", "effort": "xhigh"}),
            ("default", {"model": "claude-opus-5-6", "effort": "max"}),
            ("review", {"primary": {"model": "grok-4.7", "effort": "xhigh"}}),
        ]:
            with self.subTest(route=location, value=value):
                routing = json.loads(before)
                routing["quality_first"][location] = value
                config.write_text(json.dumps(routing))
                result = self.sync("--model-rule")
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual(result.stdout, "")
                self.assertIn("Unsupported pstack model route", result.stderr)
        config.write_bytes(before)
        for retired in ("grok-4.7", "claude-fable-5-2", "gpt-6.1-sol"):
            with self.subTest(retired=retired):
                routing = json.loads(before)
                routing["models"][retired] = {}
                config.write_text(json.dumps(routing))
                result = self.sync("--model-rule")
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual(result.stdout, "")
                self.assertIn("Only Opus 5.6 and GPT-6.3 Astra", result.stderr)


    def test_refresh_includes_prompt_and_verification_skills(self):
        additions = [
            "poteto-help", "ketchup", "sharpen", "in-your-own-words", "reframe",
            "create-formal-verification-skill", "maintain-formal-verification-skill",
        ]
        for name in additions:
            self.write_source(
                f"skills/{name}/SKILL.md",
                f'---\nname: {name}\ndescription: "A user-requested upstream workflow."\n'
                "disable-model-invocation: true\n---\nFull upstream instructions.\n",
            )
        self.install()
        manifest = json.loads((self.repo / ".claude-plugin/plugin.json").read_text())
        for name in additions:
            registered = name if name.startswith("poteto-") else f"poteto-{name}"
            self.assertEqual(manifest["skills"].count(f"./poteto-skills/{registered}/"), 1)
            adapter = (self.repo / f"poteto-skills/{registered}/SKILL.md").read_text()
            description = json.loads(adapter.split("description: ", 1)[1].splitlines()[0])
            self.assertTrue(25 <= len(description) <= 64)
            self.assertTrue(description.isascii())
            self.assertIn("disable-model-invocation: true\n", adapter)
        self.assertEqual(self.sync("--check").returncode, 0)


    def test_check_detects_modified_support_files_and_missing_registration(self):
        self.install()
        copied = self.repo / "vendor/pstack/skills/tdd/references/example.md"
        copied.write_text("Locally modified")
        result = self.sync("--check")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("drifted", result.stderr)
        copied.write_bytes((self.source / "skills/tdd/references/example.md").read_bytes())
        path = self.repo / ".claude-plugin/plugin.json"
        manifest = json.loads(path.read_text())
        manifest["skills"].remove("./poteto-skills/poteto-setup-benny/")
        path.write_text(json.dumps(manifest))
        result = self.sync("--check")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("register every", result.stderr)

    def test_refresh_preserves_local_changes_by_refusing_drift(self):
        self.install()
        modified = self.repo / "vendor/pstack/skills/tdd/references/example.md"
        modified.write_text("Local patch that must survive")
        result = self.sync("--source", str(self.source), "--revision", REVISION)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("drifted", result.stderr)
        self.assertEqual(modified.read_text(), "Local patch that must survive")

    def test_refresh_preserves_unmanaged_adapter_files(self):
        self.install()
        notes = self.repo / "poteto-skills/poteto-tdd/notes.md"
        notes.write_text("User-owned adapter notes")
        result = self.sync("--source", str(self.source), "--revision", REVISION)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(notes.read_text(), "User-owned adapter notes")

    def test_first_install_preserves_an_unmanaged_snapshot(self):
        notes = self.repo / "vendor/pstack/notes.md"
        notes.parent.mkdir(parents=True)
        notes.write_text("User-owned snapshot")
        result = self.sync("--source", str(self.source), "--revision", REVISION)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(notes.read_text(), "User-owned snapshot")

    def test_invalid_package_or_namespace_collision_cannot_overwrite_files(self):
        directory = self.repo / "poteto-skills/poteto-tdd"
        directory.mkdir(parents=True)
        notes = directory / "notes.md"
        notes.write_text("User owned")
        result = self.sync("--source", str(self.source), "--revision", REVISION)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("overwrite", result.stderr)
        self.assertEqual(notes.read_text(), "User owned")
        self.assertFalse((self.repo / "vendor").exists())
        (self.source / "LICENSE").unlink()
        result = self.sync("--source", str(self.source), "--revision", REVISION)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("complete pstack package", result.stderr)
        self.assertFalse((self.repo / "vendor").exists())


if __name__ == "__main__":
    unittest.main()
