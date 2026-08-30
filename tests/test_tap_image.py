import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class TapImageTests(unittest.TestCase):
    def test_packer_emits_osdk_machine_code_header(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "program.bin"
            target = Path(directory) / "program.tap"
            source.write_bytes(b"\x01\x02\x03")
            subprocess.run(
                [
                    "python3",
                    str(ROOT / "tools/make_tap.py"),
                    "--load-address",
                    "0x0500",
                    "--autorun",
                    str(source),
                    str(target),
                ],
                check=True,
            )
            image = target.read_bytes()

        self.assertEqual(image[:4], b"\x16\x16\x16\x24")
        self.assertEqual(image[4:8], b"\x00\x00\x80\xc7")
        self.assertEqual(image[8:10], b"\x05\x02")
        self.assertEqual(image[10:12], b"\x05\x00")
        self.assertEqual(image[12:14], b"\x00\x00")
        self.assertEqual(image[14:], b"\x01\x02\x03")

    def test_built_tap_wraps_the_exact_binary(self):
        binary = ROOT / "build/rachel.bin"
        tape = ROOT / "build/rachel.tap"
        if not binary.exists() or not tape.exists():
            self.skipTest("run make before testing the build artifact")
        payload = binary.read_bytes()
        image = tape.read_bytes()
        self.assertEqual(image[14:], payload)
        self.assertEqual(int.from_bytes(image[8:10], "big"), 0x0500 + len(payload) - 1)
        self.assertEqual(int.from_bytes(image[10:12], "big"), 0x0500)
        self.assertEqual(image[7], 0xC7)
