# Working in this repository

For people and agents changing the shared files here. Someone adding a program needs
[docs/CONTRIBUTING.md](docs/CONTRIBUTING.md); someone reading or running one needs the [README](README.md).

## Copied files: change the original, then copy

At the top level, `make check-copies` checks the files this repository holds a
copy of — the two ACE includes and the four banked cartridge configs — against
the repository that owns them.

| File here | Original | Check |
|---|---|---|
| `6502.inc`, `6502-VDP.inc` | the same bytes in AC6502-CRT, AC6502-PRG, AC6502-BIN and AC6502-C; a change is made in all of them | `make check-copies` (`python3 tools/check-copies.py`) |
| `6502-128K.cfg`, `6502-256K.cfg`, `6502-512K.cfg`, `6502-1M.cfg` | generated in AC6502-CRT by `make configs` | `make check-copies` |
| `6502-16K.cfg`, `6502.cfg`, `6502-KIM.cfg`, `6502-KIM.inc` | this repository's own | none |

`tools/check-include.py` checks an include's contents against a build of a BIOS tag and the AC6502-PICOVDP's
`SPEC.md`; the comment at its top shows how to run it. Run it after any change to `6502.inc` or `6502-VDP.inc`.

## Rules that hold here

- **The KIM programs are tested on the machine.** `node Tests/kimctl.mjs programs` in
  [AC6502-KIM](https://github.com/AC6502/AC6502-KIM) builds every program here that uses `6502-KIM.cfg`, loads it over
  serial and runs it, on the KIM or on the KIMULATOR. Run it after changing a KIM program or `6502-KIM.inc`.
- **Commit what the source builds:** the `.prg`, `.bin` or `.crt` and its `.lst`, for every build a program has.
  `.img` and `.map` are ignored.
- **Names:** AC6502 is the family, A.C. Wright the author, A.C. Wright Design the copyright holder. US English.
- **No plan references** (planning files or their item numbers) in any file here.
