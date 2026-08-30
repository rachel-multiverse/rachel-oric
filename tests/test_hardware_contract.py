import re
import unittest
from pathlib import Path


ROOT = Path(__file__).parents[1]
DRIVER = (ROOT / "src/net/acia.asm").read_text()
MAIN = (ROOT / "src/main.asm").read_text()
HARDWARE = (ROOT / "HARDWARE.md").read_text()


class OricHardwareContractTests(unittest.TestCase):
    def test_established_acia_address_map(self):
        for register, address in {
            "ACIA_DATA": "$031C",
            "ACIA_STATUS": "$031D",
            "ACIA_COMMAND": "$031E",
            "ACIA_CONTROL": "$031F",
        }.items():
            self.assertRegex(DRIVER, rf"(?m)^{register}\s+=\s+{re.escape(address)}$")

    def test_production_build_selects_acia_not_via_experiment(self):
        self.assertIn('.include "net/acia.asm"', MAIN)
        self.assertNotIn('.include "net/wifi.asm"', MAIN)

    def test_hayes_dial_uses_canonical_raw_tcp_port(self):
        self.assertIn('at_dial         .byte   "ATDT", 0', DRIVER)
        self.assertIn('default_port    .byte   ":6502", 0', DRIVER)
        self.assertIn('connect_token   .byte   "CONNECT", 0', DRIVER)

    def test_limitations_are_explicit(self):
        self.assertIn("conflicts with Microdisc-compatible", HARDWARE)
        self.assertIn("physical-hardware validation pending", HARDWARE)
        self.assertIn("never connect a 5 V ACIA TX output directly", HARDWARE)


if __name__ == "__main__":
    unittest.main()
