Five Ways
=========

One write, five encodings, for the [AC6502 KIM](https://github.com/AC6502/AC6502-KIM): five instructions each put `$FF` on the
LEDs at `$9400`, each with a different addressing mode. Read `FiveWays.lst` beside the
source to compare each mode's bytes and cycles.

A raw binary. Loads at `$0800`; the first byte of the file is the entry point — no
BASIC startup stub.

## Building

    make        # assemble
    make view   # hexdump
    make run    # launch the emulator, with the LED latch on its breadboards
    make woz    # Wozmon-loadable format
    make clean

On hardware, key `$0800` on the pad and press `▲`, which calls the program as a
subroutine — so `RTS` returns you to the KC Monitor.
