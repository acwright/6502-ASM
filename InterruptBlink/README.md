Interrupt Blink
===============

The main loop does nothing; the keypad's interrupt moves the light. For the
[AC6502 KIM](https://github.com/acwright/6502-KIM): press any key eight times and watch the light walk along the row.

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
