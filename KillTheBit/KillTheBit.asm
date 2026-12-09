.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Kill the Bit — the small version
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`.
;   Size:    75 bytes (`make view`)
;
;   Seventy-five bytes is the whole game, and the smallness is the point: it
;   fits on one printed page and it uses nothing the smaller programs here have
;   not already shown.  A bigger two-player version — "Bit Rally", with a countdown, a
;   ping-ponging sweep and packed scoring — lives beside it, in BitRally,
;   at 354 bytes, if you want to see where the idea goes when the constraints
;   come off.
; =============================================================================
;   THE GAME
; =============================================================================
;   Dean McDaniel's 1975 Altair 8800 original is eight instructions of game:
;   a bit rotates through the front-panel lamps, the sense switches are read,
;   and the two are XOR'd together.  That single XOR is the whole design —
;
;     hit the switch under the lit lamp   -> the bit is XOR'd out.  Killed.
;     hit it anywhere else                -> a bit is XOR'd IN.  Now there
;                                            are two, and they both come around
;                                            again.
;
;   Nothing else is needed.  There is no hit test, no score, no penalty
;   counter, no game-over check: reward and punishment both fall out of EOR,
;   and you have won when the byte reaches zero.
;
;   That is what this version keeps.  One key stands in for the switch bank:
;
;     LED   7  6  5  4  3  2  1  0
;           ^
;           |
;        press ◄ when the bit is HERE
;
;   The pattern rotates left one LED per frame and wraps from LED 7 back to
;   LED 0, so you watch the bit climb toward the kill zone every lap.  Press
;   ◄ on the frame it stands on LED 7 and it dies.  Press ◄ on any other
;   frame and $80 is XOR'd in regardless — you have just made a second bit,
;   and now you have to kill them both.  Mashing the key is not a strategy;
;   it is how you end up with eight bits.
;
;   The LEDs go dark when the last bit dies, and RTS drops you back into the
;   KC Monitor.  ESC quits at any point and needs no code here — the monitor
;   aborts any running program.
;
;   SPEED below is the difficulty.  Eight frames to a lap.
; =============================================================================
;   INPUT — the KC Monitor's mailbox, NOT Chrin
; =============================================================================
;   Chrin is not the way in on this machine.  CartReset repoints IRQ_PTR at
;   the Keypad Card's own KeyIrq, and KeyIrq never calls WriteBuffer — so no
;   key press ever reaches the Kernal's ring buffer and Chrin has no key to
;   return.  (It can return a SERIAL byte that lands while Chrout is sending —
;   the one exception HelloKim notes — but never the keypad.)  KeyIrq latches the
;   keycode into a one-deep mailbox in zero page instead, and that is what we
;   read.
;
;   The mailbox holds its press indefinitely, so it is drained EVERY frame,
;   hit or miss.  A press left sitting from three frames ago must not be
;   allowed to score when the bit finally arrives.
;
;   There is a race here, and it is left in deliberately: an IRQ landing
;   between reading KEY_CODE and clearing KEY_READY loses that press.  The
;   window is about four cycles out of a frame of ninety thousand, and the
;   cost is one dropped press.  An SEI/CLI pair closes it for two bytes.
;   Leaving it open is a choice, not an oversight — and a bug you have
;   measured and decided to keep is a different thing from one you have not
;   noticed.
; =============================================================================

; =============================================================================
;   Zero page
; =============================================================================
;   $3A-$3F and $52-$FF, per 6502-KIM.inc — the KC Monitor is live underneath us
;   and keeps its own state in the middle of the page, including the key
;   mailbox this program reads.
; =============================================================================

Pattern   := $3A         ; The live bit pattern — our shadow copy of the
                         ; write-only latch (see Shadow)
Seed      := $3B         ; Reaction-time counter, then the LFSR state

; =============================================================================
;   Constants
; =============================================================================

KEY_KILL  = KEY_LEFT     ; ◄ — the code is not the value.  These come off
                         ; the MM74C922 in board order, not key order, which
                         ; is why the name comes from 6502-KIM.inc rather than the
                         ; number being typed in here.
KILL_BIT  = %10000000    ; LED 7 — the kill zone, and the mask that is
                         ; XOR'd in whether you were right or wrong
LFSR_TAP  = $B4          ; x^8 + x^6 + x^5 + x^3 + 1 (as in Dice)
SPEED     = 9            ; Centiseconds per frame.  THE difficulty knob:
                         ; eight frames to a lap, so 720 ms a revolution

; =============================================================================
;   Start — Program entry point ($0800)
; =============================================================================
;   Seed from the only clock this machine has: the player.  HW_PRESENT is $10
;   and nothing else — no RTC, no VIA timer — so we count how long they take
;   to press a key.  The loop turns over about every 11 µs, which wraps the
;   counter every 2.8 ms, and no human is repeatable to 2.8 ms.
; =============================================================================

Start:
  stz KEY_READY          ; Start with an empty mailbox.  The monitor already
                         ; took out the UP that launched us — this is
                         ; insurance, not a fix
@Wait:
  inc Seed               ; Free-running while we wait
  lda KEY_READY
  beq @Wait              ; Round and round until they touch the keypad
  stz KEY_READY          ; That press starts the game; it does not score

; --- One LFSR step, then a starting position -------------------------------
; The raw counter is already close to uniform.  The shift register is what
; makes it robust, as Dice explains.

  lda Seed
  lsr                    ; Bit 0 out into carry...
  bcc @NoTap
  eor #LFSR_TAP          ; ...and if it was set, fold the taps back in
@NoTap:
  sta Seed

  and #%00000111         ; Position 0-7
  tax
  lda #%00000001         ; Walk one lit bit up to it
@Place:
  dex
  bmi @Ready
  asl
  bra @Place
@Ready:
  sta Pattern            ; One bit, somewhere in the row

; =============================================================================
;   Frame — show it, wait, read the keypad, XOR, rotate
; =============================================================================
;   The order is the Altair's: display, delay, read the switches, XOR, rotate.
;   The XOR is scored against the pattern that was on the LEDs for the frame
;   just delayed on — not the one it is about to move to.
; =============================================================================

Frame:
  lda Pattern
  sta LEDS               ; A write anywhere in the window latches
  lda #SPEED
  ldx #$00
  jsr SysDelay           ; A = low, X = high, in centiseconds

  lda #$00               ; Assume no kill this frame
  ldx KEY_READY
  beq @Xor               ; Mailbox empty — mask stays zero
  ldx KEY_CODE
  stz KEY_READY          ; Drain it, hit or miss.  Always.
  cpx #KEY_KILL
  bne @Xor               ; Some other key.  Ignored entirely
  lda #KILL_BIT          ; ◄ was pressed.  In goes the mask — and note
                         ; that nothing here asks whether it was the
                         ; right moment.  The XOR settles that.
@Xor:
  eor Pattern            ; The whole game, in one instruction
  beq Win                ; Zero means every bit is dead

  cmp #$80               ; Carry = bit 7...
  rol                    ; ...so ROL comes out an 8-bit rotate
  sta Pattern
  bra Frame

; =============================================================================
;   Win — the row goes dark
; =============================================================================

Win:
  stz LEDS               ; Nothing left to light
  rts                    ; UP called us as a subroutine, so this lands
                         ; back in the KC Monitor

; =============================================================================
;   Data
; =============================================================================
;   None.  Both variables live in zero page, and the game has no tables.
