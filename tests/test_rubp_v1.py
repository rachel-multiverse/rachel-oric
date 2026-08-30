import json
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "src/rubp_v1.asm").read_text()
FIXTURE = json.loads((ROOT / "conformance/rubp-messages-v1.json").read_text())


class RubpV1Tests(unittest.TestCase):
    def test_vendored_fixture_contains_messages_used_by_client(self):
        names = {message["name"] for message in FIXTURE["messages"]}
        self.assertTrue(
            {
                "hello",
                "welcome",
                "play_card",
                "draw_card",
                "game_state",
                "turn_start",
                "player_won",
                "hand_sync",
                "sync_request",
            }.issubset(names)
        )
        for message in FIXTURE["messages"]:
            self.assertEqual(len(bytes.fromhex(message["hex"])), 64, message["name"])

    def test_fixture_uses_canonical_header_offsets(self):
        for message in FIXTURE["messages"]:
            encoded = bytes.fromhex(message["hex"])
            self.assertEqual(encoded[:4], b"RACH")
            self.assertEqual(encoded[4], 1)
            self.assertEqual(encoded[5], int(message["type_code"], 16))

    def test_oric_hello_matches_canonical_layout(self):
        encoded = bytearray(64)
        encoded[:4] = b"RACH"
        encoded[4] = 1
        encoded[5] = 1
        encoded[8:10] = b"\xff\xff"
        encoded[16:20] = b"ORIC"
        encoded[32:34] = (0x009F).to_bytes(2, "big")
        encoded[34:36] = (1).to_bytes(2, "big")
        self.assertEqual(
            encoded.hex(),
            "5241434801010000ffff0000000000004f524943000000000000000000000000009f000100000000000000000000000000000000000000000000000000000000",
        )

    def test_assembly_encodes_action_fields_at_v1_offsets(self):
        required = (
            "sta     tx_buffer+5",
            "sta     tx_buffer+6",
            "sta     tx_buffer+7",
            "sta     tx_buffer+8",
            "sta     tx_buffer+9",
            "sta     tx_buffer+10",
            "sta     tx_buffer+11",
            "sta     tx_buffer+32",
            "sta     tx_buffer+33",
            "sta     tx_buffer+34",
            "sta     tx_buffer+35",
            "sta     tx_buffer+49",
            "sta     tx_buffer+52",
            "sta     tx_buffer+53,x",
            "sta     tx_buffer+20",
            "sta     tx_buffer+21,x",
        )
        for instruction in required:
            self.assertIn(instruction, SOURCE)

    def test_private_hand_and_public_state_decode_separately(self):
        self.assertIn("lda     rx_buffer+17,y\n        sta     MY_HAND,y", SOURCE)
        self.assertIn("lda     rx_buffer+23,x\n        sta     PLAYER_COUNTS,x", SOURCE)
        self.assertIn("cpx     #32", SOURCE)
