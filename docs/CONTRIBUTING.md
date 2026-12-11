# Adding a program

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

Then open a pull request. If the program turned into something with a life of
its own while you were writing it, give it a repository of its own instead and
[add it to the software list](https://docs.ac6502.org/software/)
on the documentation site.

