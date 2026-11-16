import importlib.util
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).parents[1] / "scripts" / "quick_validate.py"
SPEC = importlib.util.spec_from_file_location("quick_validate", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class InvocationMetadataTests(unittest.TestCase):
    def validate(self, extra):
        with tempfile.TemporaryDirectory() as directory:
            (Path(directory) / "SKILL.md").write_text(
                "---\nname: fixture\ndescription: A fixture skill\n"
                + extra + "\n---\n"
            )
            return MODULE.validate_skill(directory)

    def test_accepts_invocation_metadata(self):
        for value in ("true", "false"):
            with self.subTest(value=value):
                valid, message = self.validate(
                    f'disable-model-invocation: {value}\nargument-hint: "A target path"'
                )
                self.assertTrue(valid, message)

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
