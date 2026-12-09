.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Threshold
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`.
;   Size:    16 bytes (`make view`) — loaded with `make run` or over serial
;
;   WHERE THE BYTE COMES FROM.  You put it there. Input is a zero-page
;   variable at $3A: key a value into it with INS/edit before pressing UP,
;   and the program tests whatever it finds. That is the same "poke a byte,
;   then run" the monitor always does, pointed at a variable
;   instead of an opcode. Change the byte, run it again, watch the row
;   change sides.
;
;   ONE COMPARE, ONE BRANCH, TWO PATTERNS.  CMP subtracts and throws the
;   answer away, keeping only the flags — carry ends up set exactly when
;   Input >= Threshold. BCS on that flag is the whole "if"; BRA (65C02,
;   unconditional, one byte) is the "else" that skips past the alternative
;   once a side is chosen. The NMOS 6502 would need JMP for the same jump,
;   three bytes instead of two, because it has no BRA at all — one more
;   thing you lose if you take this listing to a plain 6502.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF — the KC Monitor is live underneath us and
; keeps its own state in the rest of the "free" page.

Input := $3A             ; The byte under test. Key it in before pressing UP.

; --- Constants -----------------------------------------------------------

Threshold = $80          ; The line Input is tested against

PAT_LOW  = %00001111     ; Below Threshold: the bottom half of the row
PAT_HIGH = %11110000     ; At or above Threshold: the top half

; =============================================================================
;   Start
; =============================================================================

Start:
  lda Input              ; A5 3A — zero page: two bytes and three cycles,
                         ; the fast path $9400 is too high up to use
  cmp #Threshold         ; Subtract and discard — only the flags matter.
                         ; Carry ends up set iff Input >= Threshold
  bcs @High

@Low:
  lda #PAT_LOW
  bra @Show

@High:
  lda #PAT_HIGH          ; Falls straight into @Show — no branch needed

@Show:
  sta LEDS

End:
  rts                    ; Back to the monitor

; =============================================================================
;   Data
; =============================================================================
;   None. Input is a zero-page variable, keyed in before the program runs.
