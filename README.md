AC6502-ASM
========

Assembly code for the [AC6502](https://github.com/AC6502/AC6502-ACE) family of computer systems.
> 📖 **Guide:** [AC6502 Documentation](https://acwright.github.io/6502-DOCS/) — the user's and programmer's guide for the whole family.
> Several of these programs are walked through line by line in [Worked projects](https://acwright.github.io/6502-DOCS/assembly/projects).

## What this repository is for

This is where small assembly programs for the AC6502 family live: demos,
samples, scratchpads, tests, and anything written to show one thing working.
Each one is a directory with its own source, its own Makefile and its own
README, and the top-level `make` builds all of them.

Anything larger gets a repository of its own. A game or an application has
releases, issues and documentation of its own, and none of that fits in a
directory next to a twenty-line demo.

The same idea in the other two languages:

- [AC6502-BAS](https://github.com/AC6502/AC6502-BAS) — BASIC listings
- [AC6502-C](https://github.com/AC6502/AC6502-C) — C programs, built with cc65

And three templates to start a new program from, so that nothing has to begin
in an empty directory:

| Template | What it makes |
|---|---|
| [AC6502-PRG](https://github.com/AC6502/AC6502-PRG) | A `.prg` — a program in RAM, loaded and started from BASIC with `RUN` |
| [AC6502-CRT](https://github.com/AC6502/AC6502-CRT) | A `.crt` — a cartridge ROM, or a banked Flash Cart |
| [AC6502-BIN](https://github.com/AC6502/AC6502-BIN) | A `.bin` — raw machine code with no BASIC stub, entered at `$0800` |

## Building Programs

Each program directory contains its own Makefile. To build a program, navigate to its directory and use `make`.

### Prerequisites

#### CC65 Compiler

On macOS, install via Homebrew:
```bash
brew install cc65
```

For other platforms or installation methods, refer to the [cc65 project](https://github.com/cc65/cc65).

#### bin2woz

Install from NPM (recommended):
```bash
npm install -g bin2woz
```

Or build from source:
1. Clone the repository:
   ```bash
   git clone https://github.com/acwright/bin2woz.git
   cd bin2woz
   ```

2. Install dependencies and build:
   ```bash
   npm install
   npm run build
   ```

3. Link globally (optional):
   ```bash
   npm link
   ```

For more information, see the [bin2woz project](https://github.com/acwright/bin2woz).

#### cffs

Install from NPM:
```bash
npm install -g cffs-image-tool
```

The `cffs` tool is used to create CompactFlash disk images and add files to them. It's required for the `make cf` target.

For more information, see the [cffs project](https://github.com/AC6502/AC6502-CFFS).

#### 6502 CLI

Installed via the [6502-EMULATOR](https://github.com/acwright/6502-EMULATOR) app's Settings → Command Line → Install. Required for the `make run` target.

### Available Targets

- `make` or `make all` - Build the program (`make VDP=1` builds the 6502-PICOVDP version, see [Choosing a build](#choosing-a-build))
- `make view` - Display hexdump of the built program
- `make woz` - Create a Wozmon compatible file using [bin2woz](https://github.com/acwright/bin2woz)
- `make cf` - Create a CompactFlash disk image containing the program
- `make run` - Launch the emulator app with the built program loaded (`ROM=path/to/BIOS.bin` boots that BIOS image instead of the bundled one)
- `make eeprom` - Burn a cartridge image to an AT28C256 (cartridge targets)
- `make flash` - Burn a Flash Cart in circuit through the Flash Helper (cartridge targets)
- `make all-flash` - Build all four Flash Cart sizes (cartridge targets)
- `make clean` - Remove build artifacts

Not every program offers every target: `woz` and `cf` belong to programs
loaded into RAM, and `eeprom`, `flash` and `all-flash` to cartridges.

At the top level, `make check-copies` checks the files this repository holds a
copy of — the two ACE includes and the four banked cartridge configs — against
the repository that owns them.

### Example

```bash
cd <directory-name>
make        # Build the program
make view   # View the hexdump
make woz    # Create a Wozmon compatible file
make run    # Launch the emulator
```

## Targets, includes and configs

This repository holds three kinds of program, and each picks up a different
pair of files. The Kernal's jump table is the same on every machine here —
what differs is which hardware exists, which BIOS runs it, and where the code
lives.

| Program | Machine | Include | Config | Output |
|---|---|---|---|---|
| `HelloWorld` | AC6502 (ACE), TMS9918A, BIOS 1.x | `6502.inc` | `6502.cfg` | `HelloWorld.prg` loaded at `$0800` |
| `HelloWorld` (`VDP=1`) | ACE with 6502-PICOVDP, BIOS 2.x | `6502-VDP.inc` | `6502.cfg` | `HelloWorld-VDP.prg` loaded at `$0800` |
| `HelloWorldCart` | AC6502 (ACE), TMS9918A, BIOS 1.x | `6502.inc` | `6502-16K.cfg` | `HelloWorldCart.crt` ROM at `$C000` |
| `HelloWorldCart` (`VDP=1`) | ACE with 6502-PICOVDP, BIOS 2.x | `6502-VDP.inc` | `6502-16K.cfg` | `HelloWorldCart-VDP.crt` ROM at `$C000` |
| `HelloWorldCart` (`FLASH=512K`) | AC6502 (ACE), TMS9918A, BIOS 1.x | `6502.inc` | `6502-512K.cfg` | `HelloWorldCart-512K.crt` Flash Cart |
| `BankedDemo` | AC6502 (ACE), TMS9918A, BIOS 1.x | `6502.inc` | `6502-512K.cfg` | `BankedDemo-512K.crt` Flash Cart |
| `BankedDemo` (`VDP=1`) | ACE with 6502-PICOVDP, BIOS 2.x | `6502-VDP.inc` | `6502-512K.cfg` | `BankedDemo-VDP-512K.crt` Flash Cart |
| `VdpTiles` | ACE with 6502-PICOVDP, BIOS 2.x | `6502-VDP.inc` | `6502.cfg` | `VdpTiles.prg` loaded at `$0800` |
| The KIM programs (below) | AC6502 KIM | `6502-KIM.inc` | `6502-KIM.cfg` | `.bin` loaded at `$0800` |

### The includes

`6502.inc` describes a fully fitted ACE with a TMS9918A running BIOS 1.x: the
Kernal jump table, BASIC, the Monitor, video, sound, storage, the RTC and the
VIA. It follows the 1.x line, at **BIOS 1.8** now, and changes only for a 1.x fix.

`6502-VDP.inc` describes an ACE whose video card is a
[6502-PICOVDP](https://github.com/AC6502/AC6502-PICOVDP), running BIOS 2.x.
It stands alone rather than layering on `6502.inc`, and follows its section
order, so `diff 6502.inc 6502-VDP.inc` shows what 2.x changed:

- The PICOVDP's second port pair, its registers, status registers and bit
  fields, as `VC_*` names taken from the card's `SPEC.md`.
- The 2.0 Kernal: the Text-mode console with a colour per cell, the thirteen
  VDP entries from `VdpInfo` to `VdpStatus`, and the video variables.
- No Monitor, and no character set in ROM: the Kernal is all of
  `$A000-$BFFF`, and the font is the card's own, loaded by `InitVideo`.

Names for things the SPEC defines are `VC_*`; names for things the BIOS
defines are copied from the BIOS's `BIOS.inc`. `tools/check-include.py`
checks the file against a build of a BIOS tag and the SPEC's tables.

Both ACE includes are kept identical across the repositories that ship a copy
(AC6502-CRT, AC6502-PRG, AC6502-BIN and AC6502-C). `make check-copies` compares this
repository's against AC6502-CRT's and fails if they have drifted apart.

`6502-KIM.inc` describes the KIM, which is not a stock ACE. The Keypad Card
overlays `$C000-$FFFF` and is decoded before ROM, so the machine boots into a
hex monitor rather than BASIC. As standard it has no video, no sound, no storage, no RTC
and no VIA, and a few addresses mean something else entirely — `$9400` is a
write-only LED latch here, not the family's GPIO window. It also names the
things only a KIM has: the LED latch, and the keypad mailbox that replaces
`Chrin`, which never returns anything on this machine.

Using `6502.inc` for a KIM program is the mistake worth avoiding. It compiles
and it links, but it puts several hundred names in scope for hardware that is
not fitted, and it does not name the hardware that is.

### Choosing a build

`make` builds for every ACE on BIOS 1.x. `make VDP=1` builds for an ACE
converted to a 6502-PICOVDP, on BIOS 2.x, and writes its outputs beside the
legacy ones with a `-VDP` suffix. `make VDP=1` at the top level builds every
program that has a VDP build; the KIM programs ignore it.

A source that builds both ways picks its include with the `VDP` symbol, which
the Makefile passes to ca65 as `--asm-define VDP`:

```asm
.ifdef VDP
.include "../6502-VDP.inc"
.else
.include "../6502.inc"
.endif
```

A program written only for the PICOVDP, like `VdpTiles`, includes
`6502-VDP.inc` directly and has no legacy build.

- **Nothing built with `VDP=1` runs on a TMS9918A.**
- A legacy build that only calls the jump table also runs on 2.x. The 2.x
  `KernalInit` leaves the PICOVDP in the TMS9918-compatible submode and brings
  the Text console up the first time something prints, so a legacy cartridge
  that drives the video chip itself runs unchanged too. `HelloWorld` and
  `HelloWorldCart` build to the same bytes either way.
- The mistake worth avoiding is the KIM one again: `6502-VDP.inc` in a
  program meant for a TMS9918A machine compiles, links and fails at run time.

`make VDP=1 run` passes the emulator `--vdp picovdp`. Until the emulator
bundles BIOS 2.0 for that card, add `ROM=path/to/BIOS.bin` to boot a 2.0
image.

### The configs

`6502.cfg` and `6502-KIM.cfg` are the same layout today — program RAM at
`$0800-$7FFF` — and are kept separate so the KIM's can change without
disturbing the family's. Both ACE builds, legacy and VDP, use the same two
configs: program RAM and the cartridge window are the same on 2.x.

`6502-16K.cfg` is the ROM cartridge layout: 16K of code space at
`$C000-$FFF9`, emitted as a 32K image spanning `$8000-$FFFF` so it can be
burned straight to a 28C256. A cartridge starts at the RESET vector with
nothing initialized and nothing to return to, so it calls `KernalInit` itself
and never exits. See [AC6502-CRT](https://github.com/AC6502/AC6502-CRT) for the
fully commented template.

A `.crt` is a byte-exact image of the chip on a cart — 32 KB for a ROM cart,
128 KB to 1 MB for a Flash Cart. There is no header and no container: what is
in the file is what is on the chip.

### Bigger cartridges

`6502-128K.cfg`, `6502-256K.cfg`, `6502-512K.cfg` and `6502-1M.cfg` are the
AC6502 Flash Cart, which trades the fixed 16 KB for an 8 KB window at
`$C000-$DFFF` onto one bank at a time, plus a fixed 8 KB at `$E000-$FFFF` that
the vectors live in and that the bank register can never take away.

A cartridge project builds one with `FLASH=`:

| Build | Config | Output | Part |
|---|---|---|---|
| `make` | `6502-16K.cfg` | `Name.crt`, 32,768 bytes | 28C256 ROM cart |
| `make FLASH=128K` | `6502-128K.cfg` | `Name-128K.crt`, 131,072 bytes | SST39SF010A |
| `make FLASH=256K` | `6502-256K.cfg` | `Name-256K.crt`, 262,144 bytes | SST39SF020A |
| `make FLASH=512K` | `6502-512K.cfg` | `Name-512K.crt`, 524,288 bytes | SST39SF040 |
| `make FLASH=1M` | `6502-1M.cfg` | `Name-1M.crt`, 1,048,576 bytes | two SST39SF040 |

With `VDP=1` the `-VDP` comes first: `make VDP=1 FLASH=512K` is
`Name-VDP-512K.crt`. **The size in the name is a label; the size in the bytes
is what the machine reads** — everything that loads a `.crt` picks the mapper
from the byte count and only warns when the name disagrees.

The four configs are copies of AC6502-CRT's, which generates them, and
`make check-copies` fails on a stale one. The segment name in them is the
value you write to the bank register: `.segment "BANK07"` is reached with
`lda #$07`. `BankedDemo` is the worked example, and the 6502-DOCS chapter
[Bigger cartridges](https://acwright.github.io/6502-DOCS/assembly/flash-carts)
is the explanation.

`make FLASH=...` needs 6502-EMULATOR 3.4.0 or later to run: an older emulator
drops a cartridge that is not 32,768 bytes without a word, and boots to BASIC.

## The KIM programs

Seventeen small programs for the [AC6502 KIM](https://github.com/AC6502/AC6502-KIM),
most of them on its eight LEDs. They are listed in the order they build on each other:
each one's comments name the earlier program that shows the idea it reuses. Every one
loads at `$0800`, starts from the keypad (`$0800` then `▲`) and returns to the KC
Monitor, or runs until `ESC`.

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

The KIM's own bench test runs them all: `node Tests/kimctl.mjs programs` in
[AC6502-KIM](https://github.com/AC6502/AC6502-KIM) builds every program here that uses
`6502-KIM.cfg`, loads it over serial and runs it, on the machine or on the KIMULATOR.

## Contributing

A program here is a directory: the top-level Makefile picks up anything with a
`Makefile` in it, so adding one is the whole of the mechanism.

1. **Start from a template.** Take [AC6502-PRG](https://github.com/AC6502/AC6502-PRG),
   [AC6502-CRT](https://github.com/AC6502/AC6502-CRT) or
   [AC6502-BIN](https://github.com/AC6502/AC6502-BIN) depending on what you are
   building, and copy its source and Makefile into a new directory here. Name
   the directory after the program in CamelCase — `HelloWorld`, `BankedDemo` —
   and give the source and the files it builds the same name.
2. **Use the shared includes and configs.** Your Makefile reaches `../6502.inc`
   (or `../6502-VDP.inc`, or `../6502-KIM.inc`) and `../6502.cfg` at the top
   level rather than keeping copies of its own. Those top-level files are the
   ones `make check-copies` compares against the repositories that own them,
   and a private copy quietly misses that check. Copying the nearest existing
   Makefile and changing the program name gets this right by default.
3. **Keep the usual targets working.** Every directory answers `make`,
   `make view` and `make clean`, plus whichever of `woz`, `cf`, `run`,
   `eeprom`, `flash` and `all-flash` make sense for what it builds. If the
   program has a VDP build, `make VDP=1` writes it beside the legacy one with a
   `-VDP` suffix.
4. **Say which machine it is for.** A KIM program uses `6502-KIM.inc` and
   `6502-KIM.cfg`; a program that needs a 6502-PICOVDP uses `6502-VDP.inc` and
   runs on BIOS 2.x only. Put that in the directory's README, and see
   [Targets, includes and configs](#targets-includes-and-configs) for which
   pair goes with which machine.
5. **Write that README.** What the program does, what hardware it needs, and
   how to build and run it. A few lines is enough — [HelloWorld](HelloWorld/README.md)
   is the short shape and [BankedDemo](BankedDemo/README.md) the long one.
6. **Commit what the source builds, not the disk image.** The `.prg`, `.bin` or
   `.crt` and its `.lst` are committed so a reader can see what comes out
   without assembling anything: for a cartridge, the 32 KB `.crt` and every
   Flash Cart size `make all-flash` builds, with and without `VDP=1`. `.img`
   and `.map` are in `.gitignore`; `make cf` rebuilds the disk image.

Then open a pull request. If the program turned into something with a life of
its own while you were writing it, give it a repository of its own instead and
[add it to the software list](https://acwright.github.io/6502-DOCS/software/)
on the documentation site.

## Related

- [AC6502-ACE](https://github.com/AC6502/AC6502-ACE) — the hardware, and the index of the whole family
- [AC6502-BIOS](https://github.com/AC6502/AC6502-BIOS) — the firmware behind `6502.inc` (1.x) and `6502-VDP.inc` (2.x)
- [6502-PICOVDP](https://github.com/AC6502/AC6502-PICOVDP) — the video card behind `6502-VDP.inc`, and the `SPEC.md` its `VC_*` names come from
- [6502-EMULATOR](https://github.com/acwright/6502-EMULATOR) — run these programs without hardware
- [AC6502-PRG](https://github.com/AC6502/AC6502-PRG) — template for starting a new program in RAM
- [AC6502-CRT](https://github.com/AC6502/AC6502-CRT) — template for starting a new cartridge
- [AC6502-BIN](https://github.com/AC6502/AC6502-BIN) — template for starting a new raw binary
- [AC6502-BAS](https://github.com/AC6502/AC6502-BAS) — the same kind of collection for BASIC listings
- [AC6502-C](https://github.com/AC6502/AC6502-C) — the same kind of collection for C, built with cc65
- [6502-DOCS](https://github.com/acwright/6502-DOCS) — the documentation site: the assembly guide these programs illustrate

## License

MIT License — see [LICENSE](LICENSE).
