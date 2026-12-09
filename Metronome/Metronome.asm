.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Metronome
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. This one does not RTS on its
;            own: a metronome that stops is a broken metronome. ESC aborts it.
;   Size:    32 bytes (`make view`) — loaded with `make run` or over serial
;
;   THE WHOLE ROW FLIPS EVERY 500,000 CYCLES. Not "about half a second" —
;   500,000 cycles, exactly, on every beat, forever. PHI2 on this board is
;   1 MHz, so one cycle is one microsecond and 500,000 of them are 500 ms.
;   Two beats a second. 120 BPM, which is a tempo rather than an estimate.
;
;   This is KittScanner's nested delay loop with a third level bolted on and
;   its constants SOLVED FOR rather than guessed at. The scanner's OUTER =
;   $28 was tuned by eye until the sweep looked right; that is a perfectly
;   good way to pick a number and it is not what this program is about.
; =============================================================================
;   COUNTING IT — the arithmetic that produced the three constants
; =============================================================================
;   Every instruction below carries its cost in the right-hand column, taken
;   off the opcode table. Two of them are not fixed:
;
;     * A TAKEN branch costs 3 rather than 2. Every BNE here is taken on
;       every pass but the last one of its loop, which is where the -1s come
;       from below.
;     * A branch that crosses a page boundary costs one MORE (the
;       page-crossing penalty indexed loads pay, the same one cycle). This program is 32
;       bytes at $0800, so it lives entirely inside page $08 and no branch
;       here ever crosses. Move it to $08E9, where the three BNEs sit in
;       page $09 and branch back into page $08, and the beat is 596,799
;       cycles — which is worth doing on camera once, because "where the
;       code sits changes how fast it runs" is not something anyone expects.
;
;   BRA is a branch like any other for costing purposes: the data sheet
;   prices program-counter-relative addressing at 2 cycles, +1 when the
;   branch is taken and +1 more across a page. BRA is always taken, so it is
;   3 here — the same as the BNEs below.
;
;   The fine loop runs F times: F-1 passes of DEC A + BNE taken (5) and one
;   of DEC A + BNE not taken (4), so 5F - 1, plus 2 for its LDA:
;
;       fine section                    = 5F + 1
;       medium pass  = fine + DEY + BNE = 5F + 6   (5F + 5 on the last)
;       medium section                  = M(5F + 6) + 1
;       coarse pass  = med + DEX + BNE  = M(5F + 6) + 6
;       Delay, with its LDX and its RTS = C(M(5F + 6) + 6) + 7
;       Beat's four instructions, + JSR + BRA    = 21
;
;   So a beat is C(M(5F + 6) + 6) + 28 cycles, and the tuning problem is one
;   equation:  C(M(5F + 6) + 6) = 499,972.
;
;   499,972 = 2² x 11² x 1033, and C = 242 divides it, leaving 2,066 for the
;   inner parentheses: M(5F + 6) = 2,060, which M = 10 and F = 40 satisfy
;   exactly. No padding NOPs, no remainder, nothing rounded — and measured
;   rather than assumed: three consecutive beats timed off the emulator's own
;   cycle counter come out at 500,000 each, not one cycle off.
;
;   TWO LEVELS COULD NOT HAVE DONE THIS. KittScanner's shape tops out at
;   329,217 cycles with both counts at zero — about a third of a second —
;   so half a second is not a tuning problem there, it is a structural one.
;   That is the reason for the third level, and it is worth saying out loud
;   before the constants go on screen.
; =============================================================================
;   AND THE ROM ROUTINE, FOR COMPARISON
; =============================================================================
;   SysDelay counts in centiseconds, so `lda #50 / ldx #$00 / jsr SysDelay`
;   asks for the same 500 ms in three instructions instead of ten. It is the
;   right answer nearly always — and it is not exact. There is no VIA on a
;   KIM, so SysDelay falls back to a software loop of its own that runs
;   about 10,296 cycles to the centisecond rather than 10,000. Measured, JSR
;   and RTS included: 514,783 cycles for our 50 — 2.96% long, 14,783 cycles
;   of beat nobody asked for. One minute of that and the metronome is 1.77 s
;   behind, which is three and a half beats.
;
;   Neither number is a criticism. The ROM's job is "wait roughly this long
;   without the caller doing arithmetic", and it does that in three bytes of
;   caller. This program's job is to be a metronome, and a metronome that is
;   3% flat is out of tune. Knowing which of those you are writing is the
;   point.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF, per 6502-KIM.inc — the KC Monitor is live
; underneath us and keeps its own state in the rest.

Level  := $3A            ; Shadow copy of the latch. The row's state cannot be
                         ; read back, so the program has to remember it

; --- The three delay constants, from the arithmetic above ---------------------

COARSE = 242             ; X — outer passes
MEDIUM = 10              ; Y — middle passes per outer pass
FINE   = 40              ; A — DEC A/BNE pairs per middle pass

; =============================================================================
;   Start — the beat
; =============================================================================
;   EOR #$FF flips all eight bits, so the row alternates dark and full: one
;   flip is one tick. Off-beats do not exist here, which is the point — the
;   interval between two writes to $9400 is the thing being measured.
; =============================================================================

Start:
  stz Level              ; start dark, and start from a known byte

Beat:
  lda Level              ; 3   the row as it currently stands
  eor #$FF               ; 2   every LED becomes its opposite (EOR, as BitToggle)
  sta Level              ; 3   remember it, because the latch will not
  sta LEDS               ; 4   and out to the hardware — this is the tick
  jsr Delay              ; 6   exactly 499,979 cycles, RTS included
  bra Beat               ; 3   32 bytes at $0800: no page crossed, no penalty

; =============================================================================
;   Delay — 499,979 cycles, counted rather than estimated
; =============================================================================
;   Three counters because two are not enough (see above). X and Y count down
;   to zero for the free BNE — KittScanner's idiom — and A does the innermost
;   job with the 65C02's DEC A, which costs 2 cycles and no memory access.
;
;   Nothing interrupts this. There is no periodic interrupt source on a KIM:
;   no VIA, no RTC, nothing free-running. The only thing that
;   can steal cycles from this loop is you touching the keypad, and that
;   is also how you stop it. On a machine with a ticking timer, "exactly
;   500,000 cycles" would be a much harder promise to keep.
; =============================================================================

Delay:
  ldx #COARSE            ; 2
@Coarse:
  ldy #MEDIUM            ; 2   per coarse pass
@Medium:
  lda #FINE              ; 2   per medium pass
@Fine:
  dec a                  ; 2   65C02 accumulator decrement
  bne @Fine              ; 3 taken, 2 on the way out
  dey                    ; 2
  bne @Medium            ; 3 / 2
  dex                    ; 2
  bne @Coarse            ; 3 / 2
  rts                    ; 6

; =============================================================================
;   Data
; =============================================================================
;   None. The only variable is Level, in zero page, and the tempo lives in
;   three constants that the assembler folds into immediate operands.
