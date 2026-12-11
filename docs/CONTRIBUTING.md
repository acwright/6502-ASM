# Contributing

For anyone changing this repository's files. To build or run a program, the [README](../README.md) is all you need.

## What you need

- The tools in [Building the programs](building.md#prerequisites): cc65, bin2woz for the `.woz` files, and cffs and the
  `6502` command for the programs that load from BASIC.
- [AC6502-CRT](https://github.com/AC6502/AC6502-CRT), [AC6502-PRG](https://github.com/AC6502/AC6502-PRG),
  [AC6502-BIN](https://github.com/AC6502/AC6502-BIN) and [AC6502-C](https://github.com/AC6502/AC6502-C) checked out
  beside this repository (`../AC6502-CRT` and so on), for `make check-copies`.
- To change `6502.inc` or `6502-VDP.inc`: [AC6502-BIOS](https://github.com/AC6502/AC6502-BIOS) and
  [AC6502-PICOVDP](https://github.com/AC6502/AC6502-PICOVDP) beside it too, for `tools/check-include.py`.
- To change a KIM program: [AC6502-KIM](https://github.com/AC6502/AC6502-KIM), and a KIM or the
  [AC6502-KIMULATOR](https://github.com/AC6502/AC6502-KIMULATOR) to run it on.

## Adding a program

A program here is a directory: the top-level Makefile picks up anything with a
`Makefile` in it, so adding one is the whole of the mechanism.

1. **Start from a template.** Take [AC6502-PRG](https://github.com/AC6502/AC6502-PRG),
   [AC6502-CRT](https://github.com/AC6502/AC6502-CRT) or
   [AC6502-BIN](https://github.com/AC6502/AC6502-BIN) depending on what you are
   building, and copy its source and Makefile into a new directory here. There
   is no template for the KIM: a KIM program starts from the nearest existing
   KIM program in this repository ([the README](../README.md#for-the-kim)
   lists them). Name the directory after the program in CamelCase —
   `HelloWorld`, `BankedDemo` — and give the source and the files it builds
   the same name.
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
   `6502-KIM.cfg`; a program that needs an AC6502-PICOVDP uses `6502-VDP.inc` and
   runs on BIOS 2.x only. Put that in the directory's README, and see
   [Targets, includes and configs](building.md#targets-includes-and-configs) for which
   pair goes with which machine.
5. **Write that README.** What the program does, what hardware it needs, and
   how to build and run it. A few lines is enough — [HelloWorld](../HelloWorld/README.md)
   is the short shape and [BankedDemo](../BankedDemo/README.md) the long one.
6. **Commit what the source builds, not the disk image.** The `.prg`, `.bin` or
   `.crt` and its `.lst` are committed so a reader can see what comes out
   without assembling anything: for a cartridge, the 32 KB `.crt` and every
   Flash Cart size `make all-flash` builds, with and without `VDP=1`. `.img`
   and `.map` are in `.gitignore`; `make cf` rebuilds the disk image.

## Files you don't edit by hand

| File | Made by |
|---|---|
| `6502-128K.cfg`, `6502-256K.cfg`, `6502-512K.cfg`, `6502-1M.cfg` | AC6502-CRT's `tools/make-cart-cfg.mjs` (`make configs` there), then copied here |
| Each program's `.prg`, `.bin` or `.crt`, its `.lst`, and its `.woz` where it has one | `make` in the program's directory |
| `BankedDemo/Gallery.inc` | `make gallery` in `BankedDemo/` |
| `BankedDemo/labels/BankedDemo-label.*` | `make label` in `BankedDemo/` |

A change to a shared include reaches the `.lst` of every program that uses it, so rebuild those programs and commit
the new listings with the change.

## Checks

- **`make check-copies`** at the top level: the two ACE includes still match their copies in AC6502-CRT, AC6502-PRG,
  AC6502-BIN and AC6502-C, and the four banked configs still match AC6502-CRT's.
- **`tools/check-include.py`** after any change to `6502.inc` or `6502-VDP.inc`: the include's contents agree with a
  build of a BIOS tag and with AC6502-PICOVDP's `SPEC.md`. The comment at the top of the script shows how to run it.
- **`node Tests/kimctl.mjs programs`** in AC6502-KIM after changing a KIM program or `6502-KIM.inc`: it builds every
  program here that uses `6502-KIM.cfg`, loads it over serial and runs it, on the KIM or (with `--emu`) on the
  KIMULATOR. AC6502-KIM's [Tests/README.md](https://github.com/AC6502/AC6502-KIM/blob/main/Tests/README.md) has the
  details.
- **`make check-gallery`** in `BankedDemo/` after changing its pictures or `tools/make-gallery.mjs`: `Gallery.inc` is
  not stale.

## Conventions

- **Some files are copies, kept identical with other repositories.** Change the original, then copy it.

  | File here | Original | Check |
  |---|---|---|
  | `6502.inc`, `6502-VDP.inc` | the same bytes in AC6502-CRT, AC6502-PRG, AC6502-BIN and AC6502-C; a change is made in all of them | `make check-copies` |
  | `6502-128K.cfg`, `6502-256K.cfg`, `6502-512K.cfg`, `6502-1M.cfg` | generated in AC6502-CRT | `make check-copies` |
  | `6502-16K.cfg`, `6502.cfg`, `6502-KIM.cfg`, `6502-KIM.inc` | this repository's own | none |

- **Commit what the source builds:** the `.prg`, `.bin` or `.crt` and its `.lst`, for every build a program has.
  `.img` and `.map` are ignored.
- US English, and the names: AC6502 (the family), A.C. Wright (the author), A.C. Wright Design (the copyright holder).

## Sending a change

Open a pull request, one program or one change per request. If the program turned into something with a life of its
own while you were writing it, give it a repository of its own instead and
[add it to the software list](https://docs.ac6502.org/software/) on the documentation site.
