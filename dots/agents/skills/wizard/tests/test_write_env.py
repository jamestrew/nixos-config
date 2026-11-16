import os
import subprocess
import tempfile
import unittest
from pathlib import Path


TEMPLATE = Path(__file__).parents[1] / "template.sh"
# Load only the library, never the interactive example stages.
LIBRARY = TEMPLATE.read_text().split("# STAGES:", 1)[0]


class WriteEnvTests(unittest.TestCase):
    def test_upsert_preserves_other_values_and_handles_no_remaining_lines(self):
        for initial in ("", "TOKEN=old\n", "KEEP=yes\nTOKEN=old\nTOKEN=older\n"):
            with self.subTest(initial=initial), tempfile.TemporaryDirectory() as directory:
                path = Path(directory) / ".env"
                path.write_text(initial)
                result = subprocess.run(
                    ["bash", "-c", LIBRARY + '\nwrite_env TOKEN new\nwrite_env TOKEN new\n'],
                    env=os.environ | {"ENV_FILE": str(path), "TMPDIR": directory},
                    capture_output=True, text=True,
                )
                self.assertEqual(result.returncode, 0, result.stderr)
                expected = "KEEP=yes\nTOKEN=new\n" if "KEEP=" in initial else "TOKEN=new\n"
                self.assertEqual(path.read_text(), expected)

    def test_grep_error_preserves_original_and_removes_temporary_file(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / ".env"
            original = "KEEP=yes\nTOKEN=old\n"
            path.write_text(original)
            result = subprocess.run(
                ["bash", "-c", LIBRARY + '\ngrep() { printf "partial\\n"; return 2; }\nwrite_env TOKEN new\n'],
                env=os.environ | {"ENV_FILE": str(path), "TMPDIR": directory},
                capture_output=True, text=True,
            )
            self.assertEqual(result.returncode, 2, result.stderr)
            self.assertEqual(path.read_text(), original)
            self.assertEqual(list(Path(directory).iterdir()), [path])


if __name__ == "__main__":
    unittest.main()
