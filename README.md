# Rachel - Oric Atmos Client

A render-only client for the Rachel card game, written in 6502 assembly for the Oric-1 and Oric Atmos.

## Requirements

- Oric-1 or Oric Atmos (or emulator like Oricutron)
- WiFi modem via expansion port or serial
- Rachel iOS host application

## Building

```bash
make
```

Requires xa65 or osdk cross-assembler.

## Features

- 40x28 text display (TEXT mode)
- Hardware attributes for styling
- TCP/IP networking via serial WiFi
- RUBP binary protocol (64-byte messages)

## Architecture

The Oric has unique display hardware:
- 40x28 TEXT mode (240x224 HIRES)
- Hardware attribute bytes in display memory
- 6522 VIA for I/O and serial

Memory map:
- $0000-$9FFF: RAM
- $A000-$BFFF: Expansion
- $C000-$FFFF: ROM

## Controls

- Left/Right: Move cursor
- Space: Select/deselect card
- Return: Play selected cards
- D: Draw card
- Escape: Quit

## Network Protocol

Uses RUBP (Rachel Unified Binary Protocol):
- 64-byte fixed-size messages
- 16-byte header + 48-byte payload
- Big-endian byte order

Full specification: [rachel-multiverse/protocol](https://github.com/rachel-multiverse/protocol) — also rendered at <https://rachel.stevehill.xyz/protocol>.

## License

MIT License - See LICENSE file
