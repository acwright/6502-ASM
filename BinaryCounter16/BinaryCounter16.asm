.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Binary Counter — extended to 16 bits
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. This one does not RTS on its
;            own — it counts forever. ESC aborts it.
;   Size:    41 bytes (`make view`) — loaded with `make run` or over serial
;
;   THIS IS WHERE THE CARRY ACTUALLY DOES SOMETHING.  The 8-bit version's
;   CLC/ADC #1 could have been INC and nobody would see the difference — one
;   byte only has one place for the carry to go, and it goes nowhere. Add a
;   second byte and that stops being true: CLC once, ADC #1 into Lo, then
;   ADC #0 into Hi. Hi only moves when Lo's add actually carried, which is
;   the whole lesson — the ninth bit of one add becomes an input to the next.
;
;   There are still only eight LEDs, so only Lo is shown; Hi is invisible on
;   IO6 and has to be read from the monitor instead — poke
;   around at $3B between takes, or watch it in the debugger, to see it tick
;   once per 256 counts of Lo. That asymmetry is honest: the program counts
;   sixteen bits, the hardware can only show eight of them.
;
;   The delay is the same hand-counted routine as the 8-bit version.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF — the KC Monitor is live underneath us and
; keeps its own state in the rest of the "free" page.

Lo := $3A                ; Low byte — the only one the LEDs ever show
Hi := $3B                ; High byte — visible only in the monitor/debugger

OUTER = $C8              ; Same tuning as the 8-bit version: two JSRs a frame,
INNER = $FA              ; 502 ms, so the low byte still counts twice a second
                         ; and the high byte ticks once every 2 min 8 s

; =============================================================================
;   Start
; =============================================================================

Start:
  stz Lo
  stz Hi

Frame:
  lda Lo
  sta LEDS               ; the row can only ever show the low byte

  clc                    ; carry must be clear before the first add
  lda Lo
  adc #1
  sta Lo
  lda Hi
  adc #0                 ; +0, but WITH the carry Lo's add just produced —
  sta Hi                 ; this line only ever changes once every 256 frames

  jsr Delay
  jsr Delay

  bra Frame

; =============================================================================
;   Delay — one pass of OUTER * INNER, clobbers X and Y
; =============================================================================

Delay:
  ldy #OUTER
@Outer:
  ldx #INNER
@Inner:
  dex
  bne @Inner
  dey
  bne @Outer

  rts

; =============================================================================
;   Data
; =============================================================================
;   None. Lo and Hi are zero-page variables, not a table.
