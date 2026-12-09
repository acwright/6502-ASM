.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Binary Counter
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. This one does not RTS on its
;            own — it counts forever, like the real thing. ESC aborts it.
;   Size:    31 bytes (`make view`) — short enough to key in by hand
;
;   BINARY ARITHMETIC IN EIGHT LEDS.  $00 counts up to $FF on the row and
;   rolls back to $00, out of six bytes of counting; everything else in the
;   listing is waiting.
;   The increment is CLC / ADC #1 rather than INC or INX: KittScanner already
;   uses those, and this program is about the carry
;   flag, so the counter earns its keep by using it, even though an INC would
;   land the same byte. Watch the LEDs roll from $FF back to $00 — that is
;   the carry falling out of the top of the byte, right in front of you.
;
;   THE DELAY IS KITT SCANNER'S NESTED LOOP, moved into a subroutine as
;   Refactor does. It is called twice a frame rather than tuned as one
;   longer loop: two 8-bit counters (OUTER × INNER, both capped at 256)
;   cannot reach half a second between them at 1 MHz, and calling the same
;   small routine twice costs fewer bytes than a third nested level would.
;   Counter lives in zero page rather than in a register so that it outlasts
;   the program: ESC hands the registers to the monitor, but $3A keeps the
;   count, and you can key 0 0 3 A to read it. (Delay itself only uses X and
;   Y — A would survive the JSR.)
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF — the KC Monitor is live underneath us and
; keeps its own state in the rest of the "free" page.

Counter := $3A           ; The count. In memory rather than a register, so it
                         ; survives ESC and can be read back on the keypad.

OUTER = $C8              ; Delay tuning, two JSRs per frame: 200 outer passes
INNER = $FA              ; of 250 inner counts. Measured at 502,443 cycles a
                         ; frame — 502 ms at 1 MHz, so almost exactly twice a
                         ; second.

; =============================================================================
;   Start
; =============================================================================

Start:
  stz Counter            ; 65C02 STZ — zero without a wasted LDA #0

Frame:
  lda Counter
  sta LEDS               ; show the current count
  clc                    ; carry must be clear before an add — every time
  adc #1                 ; A still holds Counter (STA doesn't touch it);
  sta Counter            ; $FF + 1 wraps to $00, carry out is simply unused

  jsr Delay
  jsr Delay

  bra Frame

; =============================================================================
;   Delay — one pass of OUTER * INNER, clobbers X and Y
; =============================================================================
;   The same nested down-counting loop as KittScanner, moved into a
;   subroutine (as Refactor does) because calling it twice is
;   shorter than writing it out twice.
; =============================================================================

Delay:
  ldy #OUTER
@Outer:
  ldx #INNER
@Inner:
  dex                    ; down-counting loop — DEX wraps 0 -> $FF first,
  bne @Inner             ; the free-BNE idiom from KittScanner
  dey
  bne @Outer

  rts

; =============================================================================
;   Data
; =============================================================================
;   None. Counter is a zero-page variable, not a table.
