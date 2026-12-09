Kill the Bit
============

*Kill the Bit* in 75 bytes, for the [AC6502 KIM](https://github.com/acwright/6502-KIM). A bit sweeps across the LEDs: press `◄`
as it reaches LED 7 to kill it, and at any other moment you add one. The game is won
when the row is dark. BitRally is the bigger two-player version.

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
