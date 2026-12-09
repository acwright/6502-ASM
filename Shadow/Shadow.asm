.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Shadow
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`.
;   Size:    44 bytes (`make view`) — loaded with `make run` or over serial
;
;   A BAR THAT GROWS, ONE LAMP AT A TIME. LED 0 lights, then 0 and 1, then
;   0, 1 and 2, up to all eight — and then the program returns, leaving the
;   row lit. Eight frames, one ORA each.
;
;   The obvious way to write it is three instructions, and it does not work:
;
;       lda LEDS           ; <- open bus. NOT the byte you last wrote
;       ora Mask
;       sta LEDS
;
;   The 74HC373 is a latch, not a register. Its outputs go to the LEDs, its
;   output enable is tied to ground, and there is no read strobe back to the
;   CPU, so nothing on IO6 drives the data lines when you read
;   $9400. On the bench
;   you get whatever the bus happened to be floating at; in KIMULATOR you get
;   $00. Either way the bar never grows past one lamp, and — this is the part
;   worth stopping on — it never grows past one lamp WITHOUT ANY ERROR. No
;   crash, no complaint. The read succeeded. It just answered a question the
;   hardware cannot be asked.
;
;   So the byte lives HERE, in zero page, and $9400 gets a copy. Shadow is
;   the truth; the LEDs are an echo of it. BinaryCounter and BitToggle
;   were already doing this — this is the program that gives it a name.
;
;   WHICH zero page, though: not the whole of it. The KC Monitor is live
;   underneath every program you run and keeps its own state at $40-$51 — the
;   keypad mailbox, the serial parser, the ring indices. What is yours is
;   $3A-$3F and $52-$FF, which is what 6502-KIM.inc's SECTION 1 says and why it
;   says it. Put Shadow at $44 and nothing appears to break: the bar fills, the
;   program returns, ESC still aborts. What you have done is overwrite the byte
;   the monitor uses to remember which key was pressed, so a key you press
;   while it runs does something else. That is the failure to be afraid of — not a
;   crash, a machine that keeps working and obeys the wrong instruction.
;
;   The delay is KittScanner's nested loop, in a subroutine.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF.

Shadow := $3A            ; What is lit. The only copy that exists
Mask   := $3B            ; The lamp being added this frame
OpenBus := $3C           ; What a read of $9400 actually gave us — parked here
                         ; so it can be examined in the monitor after the RTS

OUTER = $C8              ; Delay tuning — 200 outer passes of 250 inner counts,
INNER = $FA              ; measured at 251,239 cycles: 251 ms at 1 MHz, so the
                         ; bar takes two seconds to fill. BitToggle's numbers

; =============================================================================
;   Start
; =============================================================================

Start:
  stz Shadow             ; the row is dark, and our copy says so
  lda #%00000001         ; the first lamp to add
  sta Mask

; =============================================================================
;   Frame — add one lamp to the shadow, then copy the shadow to the hardware
; =============================================================================

Frame:
  lda Shadow             ; what is already lit — from RAM, because the latch
  ora Mask               ; will not tell us. Add this frame's lamp
  sta Shadow             ; the shadow is updated first: it is the real state
  sta LEDS               ; and the hardware is told about it second

  jsr Delay

; --- Walk the mask one lamp left --------------------------------------------
; CMP #$80 puts bit 7 into the carry, so ROL comes out an 8-bit circular
; rotate (BitToggle's) — and the carry it leaves behind is that same bit 7,
; which is exactly "was that the last lamp?".

  lda Mask
  cmp #%10000000
  rol
  sta Mask
  bcc Frame              ; more lamps to add — around again

; =============================================================================
;   The read that does not work — done once, on purpose
; =============================================================================
;   All eight lamps are lit and Shadow holds $FF. Read the latch back and
;   park the answer at $3C. Then, in the monitor, look at $3A and $3C:
;
;       $3A = FF     what we wrote, and what the row is showing
;       $3C = 00     what the hardware says when asked
;
;   That difference is the whole program.
; =============================================================================

  lda LEDS               ; open bus — this is not a copy of anything
  sta OpenBus

  rts                    ; back to the monitor, with the row still lit: the
                         ; latch holds its byte whether or not our program is
                         ; still running. It is a byte of hardware, not a
                         ; program that has to keep going

; =============================================================================
;   Delay — one pass of OUTER * INNER, clobbers X and Y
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
;   None. Shadow, Mask and OpenBus are zero-page variables, not a table.
