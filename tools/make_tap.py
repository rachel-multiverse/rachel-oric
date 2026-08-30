#!/usr/bin/env python3
"""Wrap a raw Oric machine-code image in the OSDK Header TAP format."""

from __future__ import annotations

import argparse
from pathlib import Path


def make_tap(payload: bytes, load_address: int, autorun: bool) -> bytes:
    if not payload:
        raise ValueError("input binary is empty")
    end_address = load_address + len(payload) - 1
    if not 0 <= load_address <= end_address <= 0xFFFF:
        raise ValueError("image does not fit in the Oric 16-bit address space")

    # Byte-for-byte equivalent to OSDK's Header utility. Addresses are stored
    # end first, then start, both big-endian. $C7 means assembly autorun.
    header = bytes(
        (
            0x16,
            0x16,
            0x16,
            0x24,
            0x00,
            0x00,
            0x80,
            0xC7 if autorun else 0x00,
            end_address >> 8,
            end_address & 0xFF,
            load_address >> 8,
            load_address & 0xFF,
            0x00,
            0x00,
        )
    )
    return header + payload


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--load-address", type=lambda value: int(value, 0), required=True)
    parser.add_argument("--autorun", action="store_true")
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()

    args.output.write_bytes(
        make_tap(args.input.read_bytes(), args.load_address, args.autorun)
    )


if __name__ == "__main__":
    main()
