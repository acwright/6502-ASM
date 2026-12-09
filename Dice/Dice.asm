.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Dice
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. Then press any key to roll,
;            and ◄ when you have had enough.
;   Size:    83 bytes (`make view`) — loaded with `make run` or over serial
;
;   The row goes dark and waits. Press a key: the eight LEDs boil for a
;   moment while the shift register runs visibly, then settle into a bar of
;   one to six lit lamps — the roll. Press again to roll again. Press ◄ and
;   the program hands you back to the monitor.
;
;   Two hard things arrive here, and neither of them is dice: a random number
;   on a machine with no randomness in it, and a key press read by a program
;   that is not the monitor. A die is small enough that both stay visible
;   while they work — the shift register runs on the lamps where you can watch
;   it, and the wait for your press is the thing that seeds it.
; =============================================================================
;   WHERE THE RANDOMNESS COMES FROM
; =============================================================================
;   There is no RANDOM instruction, and there is nothing to read that is not
;   deterministic. A linear-feedback shift register fixes half of that: shift
;   the byte right, and when a 1 falls out of the bottom, fold the taps back
;   in with EOR. Two instructions and a branch, and the state walks all 255
;   non-zero values before it repeats.
;
;     lsr           ; bit 0 out into carry
;     bcc @NoTap    ; a 0 fell out — nothing to fold
;     eor #$B4      ; a 1 did — x^8 + x^6 + x^5 + x^3 + 1
;
;   THE ALL-ZERO STATE IS A BLACK HOLE. Shift $00 right and you get $00 with
;   the carry clear, so nothing is folded in and the next state is $00 again,
;   for ever. Every LFSR has this state and no LFSR can leave it, which is
;   why the seed is checked before every roll rather than trusted: each press
;   re-seeds from wherever the register was left, so any roll can start at
;   $00. It costs six bytes, and it turns one roll in 256 going dark and
;   coming up one into an impossibility.
;
;   The other half is the seed, and a shift register does not help there: the
;   same seed gives the same rolls in the same order, every time, on a
;   machine that is deterministic by design. HW_PRESENT is $10 and nothing
;   else — no RTC, no VIA timer, nothing free-running to sample.
;
;   THE ONLY CLOCK ON THIS MACHINE IS THE PERSON USING IT. Wait counts up
;   while it waits for a key and stops when one arrives. The loop turns over
;   every 11 microseconds, so the counter wraps every 2.8 ms, and nobody is
;   repeatable to 2.8 ms. That is the whole seeding strategy, and it costs
;   one instruction, the INC — because the program had to wait for the press
;   anyway.
; =============================================================================
;   READING THE KEYPAD — the mailbox, NOT Chrin
; =============================================================================
;   Chrin is the obvious answer and it cannot read the keypad on a fitted
;   KIM. CartReset repoints IRQ_PTR at the Keypad Card's own KeyIrq, and
;   KeyIrq never calls WriteBuffer, so no key press ever reaches the Kernal's
;   ring buffer and Chrin has no key to return. (It can return a SERIAL byte:
;   BIOS 1.6's Chrout puts one that lands mid-send into the ring itself. That
;   is timing, not input — the one exception HelloKim notes.) HelloKim
;   leaves Chrin out for this reason.
;
;   The real answer is the one-deep mailbox KeyIrq fills in zero page:
;
;     KEY_READY ($45)   non-zero when a press is waiting
;     KEY_CODE  ($44)   the encoder code of that press
;
;   Read KEY_READY; if it is set, take KEY_CODE and zero KEY_READY. These are
;   the cartridge's own variables rather than a published API, and they are
;   still the lesser evil: KeyPoll sits in ROM with no jump-table entry, so
;   calling it would mean hardcoding an address that moves with every
;   firmware build.
;
;   DRAIN IT EVERY FRAME, HIT OR MISS. The mailbox holds its press
;   indefinitely — it is a latch, not a queue, and nothing expires. The
;   tumble loop below therefore clears KEY_READY on every single frame and
;   throws the press away. Take that STZ out and a key pressed while the dice
;   are rolling is still sitting in the mailbox when the roll finishes, and
;   the program instantly rolls again on a press that was meant for the roll
;   you were watching.
;
;   AND NEVER LEAVE I SET. There is no SEI anywhere in this listing. If you
;   add one to close the race between reading KEY_CODE and clearing
;   KEY_READY, the CLI is not optional: ESC is delivered by the same
;   interrupt as everything else, and an interrupt-disabled program with no
;   exit is a program that needs the RESET button.
; =============================================================================
;   THE ROLL, AND THE BIAS NOBODY MENTIONS
; =============================================================================
;   A byte is 0-255 and a die is 1-6, and 256 does not divide by 6. Masking
;   with #$07 gives 0-7, and taking that modulo 6 would fold the sixes onto 0
;   and the sevens onto 1, so those two faces turn up TWICE as often as the
;   other four — a loaded die, from perfectly good randomness, in one
;   instruction. (Over one full period of the register the eight masked values
;   come up 31, 32, 32, 32, 32, 32, 32, 32 times, so the mask itself is as even
;   as a byte gets. The bias is entirely in the reduction.)
;
;   So this rejects instead: draw three bits, and if they came out 6 or 7,
;   throw the draw away and shift again. Every value that survives is one of
;   six equally likely ones. It costs two instructions and an unbounded loop
;   — 64 of the register's 255 draws are thrown away, leaving 191 — and it is
;   the honest version. Independent random bits would average 1.335 draws a
;   roll; this register averages 1.5 and never needs more than 8, because a
;   rejected draw leaves a 1 in the middle bit of the next one, so rejections
;   come in runs, and the longest run in the whole period is 7.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; $3A-$3F and $52-$FF, per 6502-KIM.inc — the KC Monitor owns $40-$51 underneath
; us, which is where KEY_CODE and KEY_READY live.

Seed  := $3A             ; Reaction-time counter, then the LFSR state
Count := $3B             ; Tumble frames left. In memory rather than in X
                         ; because SysDelay comes back with X and Y zeroed —
                         ; a counter kept in either one is a counter that
                         ; never counts down

; --- Constants ---------------------------------------------------------------

KEY_QUIT = KEY_LEFT      ; ◄ — the code is not the value. These come off the
                         ; MM74C922 in board order, not key order, which is why
                         ; the name comes from 6502-KIM.inc rather than the number
                         ; being typed in here
LFSR_TAP = $B4           ; x^8 + x^6 + x^5 + x^3 + 1 — 255 states, no repeats
TUMBLE   = 24            ; Frames of visible shuffling before it settles
SPEED    = 4             ; Centiseconds a frame — 24 frames is about a second

; =============================================================================
;   Wait — the seed loop, which is also the "press to roll" loop
; =============================================================================
;   One loop doing two jobs. It is how the program waits for the player, and
;   because it counts while it waits, it is also where the entropy comes
;   from: every roll is seeded by how long you took to ask for it.
; =============================================================================

Start:
  stz KEY_READY          ; start with an empty mailbox. The monitor already
                         ; took out the UP that launched us — this is
                         ; insurance, not a fix

Wait:
  inc Seed               ; free-running while nothing is happening
  lda KEY_READY
  beq Wait               ; round and round until they touch the keypad

  lda KEY_CODE           ; which key — read it before the flag is cleared
  stz KEY_READY          ; and drain the mailbox
  cmp #KEY_QUIT
  beq Done               ; ◄ ends it

  lda Seed
  bne Roll               ; any non-zero seed is a good seed
  inc Seed               ; $00 is the LFSR's one inescapable state

; =============================================================================
;   Roll — the shift register, on the LEDs, for a second
; =============================================================================
;   The raw state goes straight to the row — an LFSR made out of light.
;   Whatever a shift register "looks like" is exactly this, and it looks
;   convincingly like noise even though the next byte is a foregone
;   conclusion from the one before it.
; =============================================================================

Roll:
  lda #TUMBLE
  sta Count

@Tumble:
  jsr Next               ; one step of the register
  sta LEDS               ; and out to the row, raw
  stz KEY_READY          ; drain, hit or miss — a press made mid-tumble is
                         ; meant for THIS roll, not the next one
  lda #SPEED
  ldx #$00
  jsr SysDelay           ; A = low, X = high, in centiseconds
  dec Count              ; and this is why Count is not in X
  bne @Tumble

; --- Settle: three bits, 0-5, rejecting anything above ------------------------

@Settle:
  jsr Next
  and #%00000111         ; the bottom three bits: 0-7
  cmp #6
  bcs @Settle            ; 6 or 7 — throw the draw away and shift again

  tax
  lda Pips,x             ; 0-5 becomes a bar of 1-6 lamps
  sta LEDS
  bra Wait               ; and back to waiting, counting all the while

; =============================================================================
;   Done — ◄ was pressed
; =============================================================================

Done:
  stz LEDS               ; leave the row as we found it
  rts                    ; UP called us as a subroutine, so this lands back
                         ; in the KC Monitor

; =============================================================================
;   Next — one step of the shift register
; =============================================================================
;   Returns the new state in A as well as leaving it in Seed, which is what
;   lets the caller write it straight to the LEDs. Galois form: shift first,
;   then fold the taps in only if a 1 fell out.
; =============================================================================

Next:
  lda Seed
  lsr                    ; bit 0 out into the carry...
  bcc @NoTap
  eor #LFSR_TAP          ; ...and if it was a 1, fold the taps back in
@NoTap:
  sta Seed
  rts

; =============================================================================
;   Data
; =============================================================================
;   The faces, as bars rather than as numbers: a five is five lamps, which
;   anybody can read across a room. Indexed by the draw, which is 0-5, so the
;   table does the +1 as well.

Pips:
  .byte %00000001, %00000011, %00000111
  .byte %00001111, %00011111, %00111111
