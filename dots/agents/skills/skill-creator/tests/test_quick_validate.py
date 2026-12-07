import importlib.util
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).parents[1] / "scripts" / "quick_validate.py"
SPEC = importlib.util.spec_from_file_location("quick_validate", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class InvocationMetadataTests(unittest.TestCase):
    def validate(self, extra="", codex_metadata=None):
        with tempfile.TemporaryDirectory() as directory:
            skill = Path(directory)
            (skill / "SKILL.md").write_text(
                "---\nname: fixture\ndescription: A fixture skill\n"
                + extra + "\n---\n"
            )
            if codex_metadata is not None:
                (skill / "agents").mkdir()
                (skill / "agents" / "openai.yaml").write_text(codex_metadata)
            return MODULE.validate_skill(skill)

    def test_accepts_matching_invocation_modes(self):
        for claude, codex in (
            ("", None),
            ("", "interface: {display_name: Fixture}"),
            ("", "policy: {}"),
            ("", "policy: {allow_implicit_invocation: true}"),
            ("disable-model-invocation: false", None),
            ("disable-model-invocation: false", "policy: {allow_implicit_invocation: true}"),
            ("disable-model-invocation: true", "policy: {allow_implicit_invocation: false}"),
        ):
            with self.subTest(claude=claude, codex=codex):
                valid, message = self.validate(claude + '\nargument-hint: "A target path"', codex)
                self.assertTrue(valid, message)

    def test_rejects_disagreeing_invocation_modes(self):
        for claude, codex in (
            ("disable-model-invocation: true", None),
            ("disable-model-invocation: true", "policy: {}"),
            ("disable-model-invocation: true", "policy: {allow_implicit_invocation: true}"),
            ("", "policy: {allow_implicit_invocation: false}"),
            ("disable-model-invocation: false", "policy: {allow_implicit_invocation: false}"),
        ):
            with self.subTest(claude=claude, codex=codex):
                valid, message = self.validate(claude, codex)
                self.assertFalse(valid)
                self.assertIn("Invocation settings disagree", message)

    def test_rejects_invalid_codex_metadata(self):
        for codex in (
            "policy: [",
            "[]",
            "policy: false",
            'policy: {allow_implicit_invocation: "true"}',
            "policy: {allow_implicit_invocation: null}",
            "policy: {allow_implicit_invocation: 1}",
            "policy: {allow_implicit_invocation: yes}",
        ):
            with self.subTest(codex=codex):
                valid, message = self.validate(codex_metadata=codex)
                self.assertFalse(valid)
                self.assertIn("Invalid agents/openai.yaml", message)

    def test_rejects_wrong_invocation_metadata_types(self):
        for extra in (
            'disable-model-invocation: "false"',
            "disable-model-invocation: 0",
            "disable-model-invocation: null",
            "argument-hint: false",
            "argument-hint: null",
        ):
            with self.subTest(extra=extra):
                self.assertFalse(self.validate(extra)[0])

    def test_still_rejects_unknown_fields(self):
        self.assertFalse(self.validate("unknown-field: true")[0])


if __name__ == "__main__":
    unittest.main()
