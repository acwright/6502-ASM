.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   KITT Scanner
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. This one does not RTS on its
;            own — it sweeps forever, like the real thing. ESC aborts it.
;   Size:    41 bytes (`make view`) — short enough to key in by hand
;
;   THE DELAY IS COUNTED BY HAND.  Nothing in this machine ticks, so the
;   only way to hold a frame on the LEDs is to give the CPU something
;   pointless to do and let it take a while: a loop inside a loop, counting
;   down to zero. That is what makes this a nested-loop program rather than
;   a loop program, and the two constants below are the whole tempo.
;
;   There is a ROM routine that does the same job in three instructions, and
;   HelloKim calls it. Counting the time out yourself once is
;   how you know what that routine is doing for you.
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
  lda Pattern,x          ; indexed load — FiveWays' addressing mode, put
  sta LEDS               ; to work walking a table for the first time

; --- Nested delay: OUTER passes of INNER (256) DEC/BNE pairs -----------------
  ldy #OUTER
@Outer:
  lda #INNER
@Inner:
  dec a                  ; 65C02 accumulator DEC — no memory operand needed
  bne @Inner
  dey
  bne @Outer

  inx                    ; next frame
  cpx #PATLEN            ; walked off the end of the table?
  bne Frame
  ldx #$00               ; wrap — back to the start of the sweep
  bra Frame

; =============================================================================
;   Data
; =============================================================================
;   One lit bit climbing LED 0 -> LED 7, then back down to LED 1 — fourteen
;   frames, not sixteen, so the scanner doesn't visibly pause at either end.

Pattern:
  .byte $01, $02, $04, $08, $10, $20, $40, $80
  .byte $40, $20, $10, $08, $04, $02
