# Rachel - Oric Atmos Client

A playable-client prototype for the Rachel card game, written in 6502 assembly for the Oric-1 and Oric Atmos.

> **Compatibility status:** the client now assembles a real autorunning TAP,
> speaks canonical RUBP v1, and has fixture-backed protocol checks. Emulator
> and physical-hardware play evidence is still pending.

## Requirements

- Oric-1 or Oric Atmos (or emulator like Oricutron)
- A 6551-compatible serial expansion decoded at `$031C-$031F`
- A Hayes-compatible WiFi modem at 9600 baud, 8N1
- A Rachel server reachable on TCP port 6502

## Building

```bash
make
```

Requires xa65 and Python 3. The repository's TAP packer emits the same 14-byte
machine-code header as OSDK's `Header -a1` tool, so OSDK itself is optional.

## Features

- 40x28 text display (TEXT mode)
- Hardware attributes for styling
- Transparent TCP networking through a real 6551/Hayes serial path
- Canonical 64-byte RUBP v1 framing, private-hand sync, play and draw actions
- Hands of up to 32 cards, rendered over multiple rows

## Architecture

The Oric has unique display hardware:
- 40x28 TEXT mode (240x224 HIRES)
- Hardware attribute bytes in display memory
- 6522 VIA for keyboard, printer, sound control and timers

Memory map:
- $0000-$9FFF: RAM
- $A000-$BFFF: Expansion
- $C000-$FFFF: ROM

## Controls

- Left/Right: Move cursor
- Space: Select/deselect card
- Up/Down: Choose the nominated suit when playing an ace
- Return: Play selected cards
- D: Draw card
- Escape: Quit

## Network Protocol

The gameplay code uses canonical RUBP v1:
- 64-byte fixed-size messages
- 16-byte header + 48-byte payload
- Big-endian byte order

CI compares the vendored golden vectors with the canonical protocol repository
and checks the Oric encoder/decoder offsets against them. Runtime conformance is
still awaiting an emulator with both Oric TAP loading and the `$031C` ACIA.
Those gaps are tracked as [Emu198x TAP support #338](https://github.com/emu198x/emu198x/issues/338)
and [Emu198x 6551 ACIA support #1303](https://github.com/emu198x/emu198x/issues/1303).

Full specification: [rachel-multiverse/protocol](https://github.com/rachel-multiverse/protocol) — also rendered at <https://rachel.stevehill.xyz/protocol>.

Enter either an IPv4 address (the client adds port `6502`) or an IPv4 address
and port, such as `192.168.1.20:6502`. The modem must already have WiFi
credentials configured.

## Hardware status

This client targets the existing Oric serial convention emulated by Euphoric:
a 6551 ACIA at `$031C-$031F`. It no longer claims the internal VIA is a serial
port. See [HARDWARE.md](HARDWARE.md) for the buildable electrical contract,
known conflicts, and validation checklist.

## License

MIT License - See LICENSE file
