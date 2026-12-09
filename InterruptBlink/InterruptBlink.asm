.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Interrupt Blink
; =============================================================================
;   Target:  AC6502 KIM
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. Then press any key eight
;            times and watch the light walk.
;   Size:    59 bytes (`make view`) — loaded with `make run` or over serial
;
;   THE MAIN LOOP DOES NOTHING. Two instructions, and neither of them writes
;   to the LEDs, touches the pattern, or looks at the keypad:
;
;       @Idle:  lda Pattern
;               bne @Idle
;
;   The light moves anyway. Every step of it happens inside Step below, which
;   nothing in this program ever calls — the hardware calls it, in between two
;   instructions of a loop that is busy doing nothing, and hands control back
;   so exactly that the loop cannot tell it happened.
;
;   WHAT MAKES IT FIRE. There is no timer on this machine. HW_PRESENT is $10
;   and nothing else: no VIA, no RTC, nothing free-running to interrupt us on
;   a schedule. What is left is the keypad. Press a key and the
;   encoder pulls the PIA's CA1 line, the PIA pulls IRQ low, and the CPU stops
;   whatever it was doing between instructions. So this program steps once per
;   key press — any key — and a byte arriving on the serial port steps it too,
;   because the ACIA shares the same interrupt line. Eight presses walk the
;   bit off the top of the row and the program ends.
;
;   Which is worth saying out loud, because it is the honest version of "an
;   interrupt is something that happens while your program runs": on a KIM,
;   something has to make it happen. There is no clock in here.
; =============================================================================
;   THE VECTOR, AND WHY WE DO NOT TOUCH $FFFE
; =============================================================================
;   $FFFE belongs to the Keypad Card's ROM and cannot be written. It holds
;   $E515, and $E515 is one instruction:
;
;       E515   6C 00 03   JMP ($0300)
;
;   That is the whole hooking mechanism. The card's vector is an indirect jump
;   through IRQ_PTR at $0300, which is RAM, which is ours to change — the same
;   trick as the Kernal's jump table, one level down. Write our address there
;   and the next interrupt arrives at Step.
;
;   TWO THINGS THE HARDWARE WILL NOT DO FOR US:
;
;   1. NOTHING IS SAVED. $E515 jumps straight through the vector, so Step is
;      entered with A, X and Y exactly as the interrupted code left them, and
;      is responsible for putting back anything it uses. The CPU pushes the
;      program counter and the flags and stops there. Forget the PHA and the
;      main loop's A changes underneath it, at a moment nothing in the listing
;      marks.
;
;   2. THE INTERRUPT IS NOT OURS TO END. The KC Monitor's own handler, KeyIrq,
;      is what reads the PIA and clears the condition that pulled IRQ low in
;      the first place. It is also what notices ESC and aborts a running
;      program, and what fills the keypad mailbox a program can read. So Step
;      does its work and JUMPS TO THE OLD HANDLER rather than executing RTI:
;      we are a link in a chain, not a replacement. Replace it and the keypad
;      dies, ESC dies with it, and the un-cleared PIA re-triggers the moment
;      RTI lets go — an interrupt storm with the machine's only escape hatch
;      switched off.
;
;      The chain also has to be handed over CLEAN. KeyIrq works out whether it
;      was called by IRQ or by BRK by reading the flags byte the CPU pushed,
;      which it finds by counting back from the stack pointer. Leave anything
;      of ours on the stack and it counts back to the wrong byte, and can take
;      the BRK path.
;
;   AND ON THE WAY OUT: put the old vector back. This program does it before
;   its RTS. If instead you stop it with ESC — which is the KC Monitor's abort
;   and does not know or care what your program hooked — IRQ_PTR is still
;   pointing at Step, $082E, and whatever is loaded there next is an interrupt
;   handler. Press RESET before loading anything else. That is not a bug in
;   the monitor; it is what owning the vector means.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF. Shared between the main
; loop and the handler, which is what "shared state" means here: the handler
; writes Pattern, the main loop reads it, and the main loop never gets to say
; when.

Pattern := $3A           ; The lit lamp — our shadow of the write-only latch
OldVec  := $3B           ; 2 bytes — whatever was in IRQ_PTR before us

; =============================================================================
;   Start — take the vector
; =============================================================================
;   SEI first. Installing ours is two one-byte stores, and an interrupt landing
;   between them would jump through a half-written address into nowhere. This
;   is the whole reason SEI exists.
; =============================================================================

Start:
  sei                    ; no interrupts while the vector is in pieces

  lda IRQ_PTR            ; keep what was there — it is the KC Monitor's KeyIrq,
  sta OldVec             ; and its address is not ours to hardcode: it moves
  lda IRQ_PTR+1          ; with every firmware build
  sta OldVec+1

  lda #<Step             ; and point the vector at us
  sta IRQ_PTR
  lda #>Step
  sta IRQ_PTR+1

  lda #%00000001         ; one lamp, at the right-hand end
  sta Pattern
  sta LEDS

  cli                    ; NEVER leave I set. ESC is your safety net
                         ; and it is delivered by an interrupt

; =============================================================================
;   Idle — the part of the program that does the blinking, allegedly
; =============================================================================
;   It reads a byte it never writes and branches on it. Everything else in
;   this program happens somewhere else, at a time this loop does not choose.
; =============================================================================

@Idle:
  lda Pattern
  bne @Idle              ; the bit walked off the top: eight presses, done

; =============================================================================
;   Give the vector back
; =============================================================================

  sei
  lda OldVec
  sta IRQ_PTR
  lda OldVec+1
  sta IRQ_PTR+1
  cli

  rts                    ; UP called us as a subroutine, so this lands back
                         ; in the KC Monitor — with the keypad working, because
                         ; KeyIrq has been running underneath us the whole time

; =============================================================================
;   Step — the interrupt handler
; =============================================================================
;   Entered with nothing saved, and left in the same state we found it. The
;   body is four instructions; the rest is bookkeeping the hardware does not
;   do for us.
;
;   ASL rather than ROL: a rotate goes through the carry, and in here the
;   carry is the interrupted code's. ASL brings in a zero, so the bit falls off
;   the top on the eighth press, leaving $00, which is what stops the main loop.
; =============================================================================

Step:
  pha                    ; the interrupted code was using this

  lda Pattern
  asl                    ; one lamp to the left...
  sta Pattern
  sta LEDS               ; ...and out to the hardware, from inside an interrupt

  pla                    ; A back exactly as it was

  jmp (OldVec)           ; on to KeyIrq, which clears the PIA, watches for ESC,
                         ; fills the mailbox, and does the RTI that ends this.
                         ; The stack is untouched, so its BRK test still works

; =============================================================================
;   Data
; =============================================================================
;   None. Pattern and OldVec are zero-page variables, not a table.
