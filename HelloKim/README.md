Hello, KIM
==========

Says hello over serial from the [AC6502 KIM](https://github.com/AC6502/AC6502-KIM), then prints the BIOS version, through the
Kernal's jump table, with dots timed by the ROM's own delay routine. It needs the
Serial Card and a terminal at 19200 8-N-1: watch the terminal, not the LEDs.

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
