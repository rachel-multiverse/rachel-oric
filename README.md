# Rachel - Oric Atmos Client

A render-only client for the Rachel card game, written in 6502 assembly for the Oric-1 and Oric Atmos.

> **Compatibility status:** the physical transport now has a buildable target,
> but the gameplay code still uses Rachel's pre-RUBP-v1 message layout. It will
> not interoperate with the current Go server until that protocol migration is
> completed and emulator/hardware evidence is recorded.

## Requirements

- Oric-1 or Oric Atmos (or emulator like Oricutron)
- A 6551-compatible serial expansion decoded at `$031C-$031F`
- A Hayes-compatible WiFi modem at 9600 baud, 8N1
- A Rachel server reachable on TCP port 6502

## Building

```bash
make
```

Requires xa65 or osdk cross-assembler.

## Features

- 40x28 text display (TEXT mode)
- Hardware attributes for styling
- Transparent TCP networking through a real 6551/Hayes serial path
- 64-byte transport framing ready for the RUBP v1 migration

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
- Return: Play selected cards
- D: Draw card
- Escape: Quit

## Network Protocol

The current gameplay code uses a legacy predecessor of RUBP:
- 64-byte fixed-size messages
- 16-byte header + 48-byte payload
- Big-endian byte order

The target contract is canonical RUBP v1 over raw TCP; the legacy message IDs
and payload offsets in this client are tracked as unfinished compatibility work.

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
