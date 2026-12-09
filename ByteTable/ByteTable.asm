.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Byte Table
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`.
;   Size:    21 bytes (`make view`) — loaded with `make run` or over serial
;
;   This program is about the table, not about walking it. Reading an entry
;   by number needs indexed addressing (FiveWays, then KittScanner) — so this
;   one only ever reads the table's first byte, with a plain absolute load,
;   the same addressing AllOn's store uses: a label is just a name for an address, and
;   `Pattern` names the address of the table's first byte.
;
;   The table itself is the point: it is a Larson-scanner sweep, one lit LED
;   climbing from bit 0 to bit 7 and back down. Later on a loop walks this
;   exact sequence; here it is enough to prove the bytes are really there.
; =============================================================================

Start:
  lda Pattern            ; the table's first byte — no indexing, just a label
  sta LEDS               ; used as an address

End:
  rts                    ; Back to the monitor

; =============================================================================
;   Data
; =============================================================================
;   The sweep a loop will later walk: one bit climbing LED 0 -> LED 7, then back
;   down to LED 1, about to wrap to LED 0 and repeat. Fourteen frames, not
;   sixteen — the two end positions (bit 0 and bit 7) each appear once per
;   lap, not twice, or the scanner would visibly pause at both ends.

Pattern:
  .byte $01, $02, $04, $08, $10, $20, $40, $80
  .byte $40, $20, $10, $08, $04, $02
