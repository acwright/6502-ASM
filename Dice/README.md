Dice
====

Press a key to roll: the [AC6502 KIM](https://github.com/AC6502/AC6502-KIM)'s LEDs boil while a shift register runs, then settle
on one to six lamps. It reads the keypad through the KC Monitor's mailbox, not
`Chrin`. Press `◄` to stop.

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
