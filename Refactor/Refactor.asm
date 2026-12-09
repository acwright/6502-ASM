.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Refactor
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. This one does not RTS on its
;            own — it sweeps forever, like the real thing. ESC aborts it.
;   Size:    45 bytes (`make view`) — loaded with `make run` or over serial
;
;   THIS IS KITT SCANNER, REFACTORED — same table, same sweep,
;   same hand-counted delay. The only change is that "show one frame" has
;   moved out of the loop and into its own subroutine, called with JSR.
;   Frame now reads
;   as three steps — load, call, advance — instead of one long block, which
;   is the entire case for subroutines: JSR/RTS turn a
;   repeated block into a name.
;
;   ShowPattern doesn't touch X, so the caller's table index survives the
;   call without having to be saved — worth pointing at on screen, since it's
;   the reason this refactor needs no PHX/PLX.
; =============================================================================

OUTER = $28              ; Delay tuning — outer pass count. INNER=$00 gives 256
INNER = $00              ; inner iterations per pass (down-counting from zero
                         ; is the free-BNE idiom: DEC wraps 0 -> $FF first).

PATLEN = 14              ; The table below, by count — the loop's boundary

; =============================================================================
;   Start — walk the table, one lit LED climbing and falling
; =============================================================================

Start:
  ldx #$00               ; table index

Frame:
  lda Pattern,x          ; indexed load — the frame to show next
  jsr ShowPattern        ; latch it and hold it — inline in KittScanner, here a call

  inx                    ; next frame
  cpx #PATLEN            ; walked off the end of the table?
  bne Frame
  ldx #$00               ; wrap — back to the start of the sweep
  bra Frame

; =============================================================================
;   ShowPattern — latch A to the LEDs, then hold for one frame
; =============================================================================
;   Takes the pattern in A. Clobbers A and Y; leaves X alone, which is why
;   Frame's index survives the call untouched. Returns with RTS to whichever
;   JSR called it — the same JSR/RTS pair that brings ▲ back to the monitor.
; =============================================================================

ShowPattern:
  sta LEDS

  ldy #OUTER
@Outer:
  lda #INNER
@Inner:
  dec a                  ; 65C02 accumulator DEC — no memory operand needed
  bne @Inner
  dey
  bne @Outer

  rts

; =============================================================================
;   Data
; =============================================================================
;   One lit bit climbing LED 0 -> LED 7, then back down to LED 1 — fourteen
;   frames, not sixteen, so the scanner doesn't visibly pause at either end.
;   Identical to KittScanner's table — same sweep, refactored driver.

Pattern:
  .byte $01, $02, $04, $08, $10, $20, $40, $80
  .byte $40, $20, $10, $08, $04, $02
