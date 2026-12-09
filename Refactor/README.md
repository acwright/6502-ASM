Refactor
========

KittScanner again, for the [AC6502 KIM](https://github.com/acwright/6502-KIM), with "show one frame" moved into a subroutine
called with `JSR`: the same sweep, read as three steps instead of one long block. It runs until you press `ESC`.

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
