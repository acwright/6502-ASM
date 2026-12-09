.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Bit Toggle
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. This one does not RTS on its
;            own — it toggles forever. ESC aborts it.
;   Size:    38 bytes (`make view`) — loaded with `make run` or over serial
;
;   ONE INSTRUCTION, TWO OPPOSITE RESULTS.  A mask walks along the row one
;   LED per frame, and every frame it is EOR'd into the LED state. Nothing
;   in this program ever asks whether a lamp is currently on or off — and
;   that is precisely the point:
;
;     the bit was off  ->  EOR turns it ON
;     the bit was on   ->  EOR turns it OFF
;
;   So the first lap fills the row from LED 0 up to LED 7, and the second lap
;   empties it in the same order, forever, out of a single EOR with no branch
;   anywhere near it. AND clears bits, ORA sets them, EOR is the only one of
;   the three that does not care what was there before. Watch the row fill
;   and drain and you have watched the difference.
;
;   THE STATE HAS TO BE KEPT HERE, not read back from the LEDs. The 74HC373
;   is write-only — a read of $9400 returns open bus, not the byte you last
;   wrote — so State below is our own copy of it. EOR needs a previous value
;   to toggle against, and the hardware will not give us one.
;
;   The delay is KittScanner's nested loop, in a subroutine.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF — the KC Monitor is live underneath us and
; keeps its own state in the rest of the "free" page.

State := $3A             ; Our copy of the write-only latch
Mask  := $3B             ; The single bit being toggled this frame

OUTER = $C8              ; Delay tuning — 200 outer passes of 250 inner counts.
INNER = $FA              ; Measured at 251,240 cycles a frame: 251 ms at 1 MHz,
                         ; so the row fills in two seconds and empties in two
                         ; more. Half of BinaryCounter's, which calls the
                         ; same routine twice.

; =============================================================================
;   Start
; =============================================================================

Start:
  stz State              ; every lamp off, and our copy agrees
  lda #%00000001         ; the mask starts on LED 0
  sta Mask

; =============================================================================
;   Frame — toggle one bit, show the row, move the mask along
; =============================================================================

Frame:
  lda Mask
  eor State              ; THE instruction. No test, no branch, no idea
  sta State              ; whether that lamp was lit a moment ago
  sta LEDS               ; a write anywhere in the window latches

  jsr Delay

; --- Walk the mask one LED left, wrapping $80 back around to $01 -------------
; ASL alone would shift the bit off the top and leave $00, which would toggle
; nothing forever. CMP #$80 puts bit 7 into the carry first, so ROL brings it
; back in at the bottom — an 8-bit circular rotate from a CMP and a ROL.

  lda Mask
  cmp #%10000000
  rol
  sta Mask

  bra Frame

; =============================================================================
;   Delay — one pass of OUTER * INNER, clobbers X and Y
; =============================================================================
;   Which is why Mask and State live in zero page rather than in registers:
;   the frame needs A for the toggle and this needs X and Y, so no register
;   is free to hold either of them across the call.
; =============================================================================

Delay:
  ldy #OUTER
@Outer:
  ldx #INNER
@Inner:
  dex                    ; down-counting loop — the free-BNE idiom, ep 09
  bne @Inner
  dey
  bne @Outer

  rts

; =============================================================================
;   Data
; =============================================================================
;   None. State and Mask are zero-page variables, not a table.
