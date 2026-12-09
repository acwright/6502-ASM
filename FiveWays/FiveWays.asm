.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Five Ways
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`.
;   Size:    32 bytes (`make view`) — loaded with `make run` or over serial
;
;   ONE WRITE, FIVE ENCODINGS.  All five instructions below put the same
;   byte ($FF) at the same address (LEDS, $9400) — only the addressing mode
;   changes.  The `.lst` is where this pays off: read it beside this file and
;   compare each mode's byte count and cycle count.
;
;   Zero page and zero-page-indexed are not demonstrated on LEDS
;   directly — they only reach $0000-$00FF, and $9400
;   is well outside page zero. That is itself the lesson: zero page is
;   faster *because* it is a smaller address, and that only pays off for
;   things that live down there. The pointer this program builds (Ptr, at
;   $3A/$3B) is what lets the indirect modes reach $9400 anyway.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF — the KC Monitor is live underneath us and
; keeps its own state in the rest of the "free" page.

Ptr := $3A               ; Two bytes: $3A/$3B — a pointer to LEDS, built
                         ; below, for the indirect modes to use.

; =============================================================================
;   Start
; =============================================================================

Start:

; --- 1. Absolute -------------------------------------------------------------
  lda #$FF               ; Immediate — the value never changes across all five
  sta LEDS               ; 8D 00 94 — absolute: 3 bytes, 4 cycles

; --- 2. Absolute,X ------------------------------------------------------------
  ldx #$00               ; Index is zero; only the encoding is different
  sta LEDS,x             ; 9D 00 94 — absolute,X: 3 bytes, 5 cycles (STA
                         ; never takes the shortcut that skips the extra
                         ; cycle — it always writes, so it always pays it)

; --- 3. Absolute,Y ------------------------------------------------------------
  ldy #$00
  sta LEDS,y             ; 99 00 94 — absolute,Y: 3 bytes, 5 cycles

; --- Build a zero-page pointer to LEDS, for the two indirect modes -----------
; This is zero-page addressing in its own right (STA Ptr / STA Ptr+1), just
; not on LEDS — it is what makes LEDS reachable from a 2-byte zero-page
; operand at all.
  lda #$00               ; Low byte of $9400 — little-endian, as AllOn's
  sta Ptr                ; bytes show: $9400 is written 00 94
  lda #$94               ; High byte
  sta Ptr+1
  lda #$FF               ; A was clobbered building the pointer — reload it

; --- 4. (Ptr),Y — indirect indexed --------------------------------------------
  ldy #$00               ; Offset from the pointer; zero reaches LEDS itself
  sta (Ptr),y            ; 91 3A — (zp),Y: 2 bytes, 6 cycles

; --- 5. (Ptr) — zero-page indirect, 65C02-only --------------------------------
  sta (Ptr)              ; 92 3A — (zp): 2 bytes, 5 cycles. The NMOS 6502
                         ; does not have this mode at all — it only ever had
                         ; (zp,X) and (zp),Y. One more thing you lose if you
                         ; take this listing to a plain 6502.

End:
  rts                    ; Back to the monitor

; =============================================================================
;   Data
; =============================================================================
;   None. Ptr is built at runtime, in zero page.
