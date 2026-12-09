Threshold
=========

Compare and branch on the [AC6502 KIM](https://github.com/acwright/6502-KIM). Key a byte into `$3A` with the monitor before you
run it, and the LEDs show which side of a threshold it falls on. Change the byte and
run it again.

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
