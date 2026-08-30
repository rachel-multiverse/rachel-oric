# Rachel Oric serial/WiFi adapter contract

Status: **buildable transport design and RUBP v1 client; emulator validation
and physical-hardware validation pending**.

Emu198x validation depends on its tracked Oric
[TAP support](https://github.com/emu198x/emu198x/issues/338) and
[$031C 6551 ACIA support](https://github.com/emu198x/emu198x/issues/1303).

Rachel targets the established Oric 6551 serial extension convention. Euphoric
documents and emulates a 6551 ACIA at `$031C`; its four registers occupy
`$031C-$031F`.

## Host-visible interface

| Address | 6551 register |
|---|---|
| `$031C` | Data |
| `$031D` | Status / programmed reset on write |
| `$031E` | Command |
| `$031F` | Control |

Rachel polls receive-full and transmit-empty and configures 9600 baud, 8 data
bits, no parity and one stop bit. It needs neither interrupts nor an adapter
ROM. A real 6551/65C51 or a cycle-correct programmable implementation can
provide the interface.

This range conflicts with Microdisc-compatible disk controllers. The first
prototype must be loaded from tape and used without a Microdisc attached. A
later revision can add selectable decoding after software and emulator support
agree on another address.

## Buildable signal path

`Oric expansion bus -> address decode -> 6551 ACIA -> level shifting -> ESP WiFi modem`

- Decode `$031C-$031F`; connect A0-A1, D0-D7, R/W, PHI2 and RESET according to
  a verified Oric expansion-bus design.
- Give a discrete 6551 its specified baud clock (commonly a 1.8432 MHz crystal
  circuit). PHI2 is not a substitute for that clock.
- Translate logic levels both ways. ESP8266/ESP32 pins are 3.3 V and are not
  5 V tolerant; never connect a 5 V ACIA TX output directly to an ESP input.
- Cross TX/RX and share ground. Hardware flow control is optional for this
  polling driver and its 64-byte frames at 9600 baud.
- Use Hayes-compatible firmware supporting `ATDT<host>:<port>` and transparent
  data after `CONNECT`. ZiModem is one known option, but firmware choice is not
  embedded in the Oric program.

Before manufacturing, review the expansion pinout, bus loading and decode
timing, power budget, ESD protection and voltage translation on schematic and
prototype. This is an implementable contract, not a claim that an unreviewed
PCB is production-ready.

## Five-minute validation

1. With no adapter, `net_init` must fail instead of appearing to connect.
2. With it fitted, `$031D` must report transmit-empty after programmed reset.
3. Configure WiFi and verify `ATDT<server>:6502` returns `CONNECT` at 9600 8N1.
4. Join a one-human/one-AI server and capture HELLO, WELCOME, GAME_START and
   GAME_STATE frames.
5. Play or draw, finish the game, and capture PLAYER_WON.

Record adapter revision, ACIA part/vendor, modem firmware, Oric model, power
arrangement, server/client commits, and the result of each step.

## References

- Euphoric manual, section 10 “RS-232”, documents its Oric-1/Atmos 6551 ACIA
  emulation at `$031C`.
- The datasheet for the exact 6551/65C51 part fitted.
- The Oric service manual/schematic for expansion connector and bus details.
