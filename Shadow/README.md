Shadow
======

A bar that grows one LED at a time on the [AC6502 KIM](https://github.com/AC6502/AC6502-KIM). The LED latch can't be read back,
so the program keeps a shadow copy of the row in zero page and writes the latch from
it. It returns with the row lit.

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
