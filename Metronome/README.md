Metronome
=========

Flips the [AC6502 KIM](https://github.com/AC6502/AC6502-KIM)'s whole row every 500,000 cycles exactly: 120 beats a minute at
1 MHz, from a three-level delay whose constants are worked out in the comments. It runs until you press `ESC`.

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
