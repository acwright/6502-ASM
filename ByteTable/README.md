Byte Table
==========

A Larson-scanner sweep stored as a table of bytes, for the [AC6502 KIM](https://github.com/acwright/6502-KIM). It shows the
table's first frame on the LEDs: a label names the address of a table, and a plain
absolute load reads it. KittScanner walks the same table with indexed addressing.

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
