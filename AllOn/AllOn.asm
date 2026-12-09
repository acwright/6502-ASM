.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   All On, rebuilt
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`.
;   Size:    6 bytes (`make view`) — short enough to key in by hand
;
;   Six bytes is short enough to assemble by hand and key in on the pad, and
;   this is that hand-assembled listing rebuilt from source. It must assemble
;   to exactly A9 FF 8D 00 94 60 — the identity is the whole point, not a
;   coincidence: `make view` and compare.
; =============================================================================

Start:
  lda #$FF               ; Every bit set
  sta LEDS               ; A write anywhere in the window latches the byte

End:
  rts                    ; Back to the monitor

; =============================================================================
;   Data
; =============================================================================
;   None.
