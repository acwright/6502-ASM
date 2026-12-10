AC6502-ASM
==========

Small programs in assembly language for the AC6502 family of homebrew 65C02 computers: seventeen for the KIM, most of
them on its eight LEDs, and four for the ACE. Each one is a directory with its own source, Makefile and README.

**[Website](https://ac6502.org)** · **[Docs](https://docs.ac6502.org/assembly/projects)** · **[The programs](#the-programs)**

## The programs

### For the KIM

Seventeen small programs for the [AC6502 KIM](https://github.com/AC6502/AC6502-KIM), listed in the order they build
on each other: each one's comments name the earlier program that shows the idea it reuses. Every one loads at `$0800`,
starts from the keypad (`$0800` then `▲`), and returns to the KC Monitor or runs until `ESC`.
[The KIM keypad](https://docs.ac6502.org/addons/kim) in the docs covers the keypad, the KC Monitor and the serial
monitor that loads them.

| Program | What it shows |
|---|---|
| [AllOn](AllOn/README.md) | Six bytes that light the row, small enough to key in by hand |
| [ByteTable](ByteTable/README.md) | A table of bytes, and a label as the name of an address |
| [FiveWays](FiveWays/README.md) | One write in five addressing modes, compared in the `.lst` |
| [Threshold](Threshold/README.md) | Compare and branch on a byte you key in |
| [KittScanner](KittScanner/README.md) | A sweep timed by a nested loop counted by hand |
| [Refactor](Refactor/README.md) | The same sweep, with a subroutine |
| [BinaryCounter](BinaryCounter/README.md) | Counting with the carry |
| [BinaryCounter16](BinaryCounter16/README.md) | The carry carried into a second byte |
| [BitToggle](BitToggle/README.md) | `EOR` turning lamps on and off |
| [Shadow](Shadow/README.md) | A copy in RAM for a latch that can't be read back |
| [HelloKim](HelloKim/README.md) | Calling the ROM: text and a timed delay over serial |
| [InterruptBlink](InterruptBlink/README.md) | An interrupt doing the work while the main loop idles |
| [Metronome](Metronome/README.md) | A delay counted to the exact cycle |
| [Dice](Dice/README.md) | A shift register for randomness, and reading the keypad |
| [KillTheBit](KillTheBit/README.md) | A whole game in 75 bytes |
| [Countdown](Countdown/README.md) | An LED countdown |
| [BitRally](BitRally/README.md) | A two-player *Kill the Bit* |

### For the ACE

| Program | What it is |
|---|---|
| [HelloWorld](HelloWorld/README.md) | Prints "Hello, World!": the smallest program loaded from BASIC |
| [HelloWorldCart](HelloWorldCart) | The same as a cartridge, and as a banked Flash Cart with `FLASH=` |
| [BankedDemo](BankedDemo/README.md) | Eight full-screen pictures, one per bank of a Flash Cart, cycled with a key or a joystick |
| [VdpTiles](VdpTiles/README.md) | Scrolling 4bpp tiles and a palette cycle, for an AC6502-PICOVDP on BIOS 2.x |

## Build and run

Install [cc65](https://cc65.github.io/) (`brew install cc65` on macOS), and for a program that loads from BASIC also
`npm install -g bin2woz cffs-image-tool`. `make run` needs the `6502` command, installed from the
[AC6502-EMULATOR](https://github.com/AC6502/AC6502-EMULATOR) app's Settings → Command Line → Install. Then, in a
program's directory:

```bash
make            # build it
make run        # run it in the emulator
make VDP=1      # the build for an AC6502-PICOVDP on BIOS 2.x, where a program has one
```

`make` at the top level builds every program. Each program's README says what it does and how to run it.

## More in this repository

- **[docs/building.md](docs/building.md):** the tools, every make target, and which include file and linker
  configuration each program uses: `6502.inc`, `6502-VDP.inc` and `6502-KIM.inc`, and the ROM and Flash Cart
  configurations.
- **[docs/CONTRIBUTING.md](docs/CONTRIBUTING.md):** adding a program of your own.
- **[AGENTS.md](AGENTS.md):** the files this repository shares with others, and the checks that keep them the same.

To start a program of your own, take a template: [AC6502-PRG](https://github.com/AC6502/AC6502-PRG) for a program
loaded from BASIC, [AC6502-CRT](https://github.com/AC6502/AC6502-CRT) for a cartridge or a Flash Cart, or
[AC6502-BIN](https://github.com/AC6502/AC6502-BIN) for raw machine code with no BASIC stub.
[AC6502-BAS](https://github.com/AC6502/AC6502-BAS) and [AC6502-C](https://github.com/AC6502/AC6502-C) are the same
kind of collection for BASIC and for C.

AC6502 is a family of five 65C02 computers: see [ac6502.org](https://ac6502.org) and
[the family in the docs](https://docs.ac6502.org/family/).

## License

MIT License — see [LICENSE](LICENSE).
