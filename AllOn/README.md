All On
======

Lights all eight LEDs on the [AC6502 KIM](https://github.com/AC6502/AC6502-KIM), in six bytes. It assembles to exactly
`A9 FF 8D 00 94 60`, short enough to assemble by hand and key in on the pad, and
`make view` shows that the assembler agrees.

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
