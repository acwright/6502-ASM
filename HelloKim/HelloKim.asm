.setcpu "65C02"

.include "../6502-KIM.inc"

.segment "CODE"

; =============================================================================
;   Hello, KIM
; =============================================================================
;   Target:  AC6502 KIM  (Serial Card fitted, terminal at 19200 8-N-1)
;   Loads:   $0800
;   Run:     key $0800 on the keypad, press UP (which is a JSR — so RTS returns
;            you to the monitor). Or `make run`. Watch the terminal, not the
;            LEDs.
;   Size:    91 bytes (`make view`) — loaded with `make run` or over serial
;
;   HelloWorld, the ACE's version of this program, opens with a tokenized
;   BASIC stub, so that typing RUN starts it. A KIM has no BASIC to type RUN
;   into, so there is no stub here: the first byte of the file is the
;   first instruction, and the monitor's UP key is the whole launcher.
;
;   THE ONE TEXT PROGRAM AMONG THESE, and four Kernal routines do its work (a
;   fifth, KernalVersion, only answers a question):
;
;       PrintStr   $A090   a whole NUL-terminated string
;       Chrout     $A000   one character
;       PrintCRLF  $A093   the two bytes everybody forgets
;       SysDelay   $A075   the delay loop, retired
;
;   None of them is our code, and none of them is at an address we chose or
;   have to maintain. They are entries in the jump table at $A000, which is
;   three-byte JMPs and nothing else — that indirection is why a BIOS update
;   can move every routine in the ROM and this program still runs.
;
;   THE DELAY IS THE ONE TO LOOK AT. KittScanner to Shadow all carry a
;   hand-written nested loop — from BinaryCounter on, an eleven-byte subroutine —
;   of counting to nothing. Here it is three instructions and it is
;   calibrated: A and X are a 16-bit count in centiseconds, so the dots below
;   arrive four a second whether or not you understand what is underneath.
;   On the KIM what is underneath happens to be a software loop much like
;   ours — there is no VIA T1 to use — but the contract is what matters, not
;   the implementation.
;
;   SYSDELAY CLOBBERS X AND Y. That is why the dot counter lives in zero page
;   rather than in a register: X is the delay's high byte, and Y comes back
;   zeroed. It costs you the first time you call a Kernal routine from inside
;   a loop, so it is better to meet it here, in ten lines, than in a game.
;   Chrout, by contrast, preserves all three registers — which the version
;   print below leans on, keeping the minor version in X across a call. The
;   jump table's notes in 6502-KIM.inc say which is which for every entry,
;   and reading them is the skill this program is really about.
;
;   AND THE CAVEAT: there is no Chrin here, on purpose. On a fitted KIM it
;   cannot work — the Keypad Card repoints IRQ_PTR at its own KeyIrq, which
;   never feeds the Kernal's ring buffer at $0200, so Chrin polls a buffer
;   the interrupt never writes to and returns C=0, bar a byte that happens
;   to land while Chrout is sending, which Chrout files there itself. Output
;   is a solved problem on this machine; input is a later story, and it
;   does not come from here.
; =============================================================================

; --- Zero page ---------------------------------------------------------------
; Free here is $3A-$3F and $52-$FF.

Count := $3A             ; Dots left to print. In memory because SysDelay
                         ; clobbers X and Y and would eat a register counter

DOTS = 8                 ; Eight dots...
TICK = 25                ; ...a quarter-second apart. Centiseconds, so 25 is
                         ; 250 ms and the eight of them take two seconds

; =============================================================================
;   Start — is there anything to talk to?
; =============================================================================
;   HW_PRESENT is filled in by the boot probe, one bit per I/O slot. On a
;   fitted KIM it reads $10 exactly: the Serial Card, and nothing else in the
;   machine. Ask before you print, because a keypad-only KIM has no character
;   output at all — the LCD belongs to the monitor, and Chrout on a machine
;   with no console goes nowhere quietly.
; =============================================================================

Start:
  lda HW_PRESENT
  and #HW_SC
  beq NoCard             ; no Serial Card: nothing here can be said

; --- The greeting ------------------------------------------------------------
; PrintStr takes the address in A and Y — low byte in A, high byte in Y — and
; walks the string until it hits the NUL that .asciiz put there for us.

  lda #<Hello
  ldy #>Hello
  jsr PrintStr

; --- Eight dots, a quarter of a second apart ---------------------------------
; The delay is doing real work here: on a terminal you can watch the dots
; arrive one at a time. That is the whole difference between a routine that
; counts to a number and one that counts in seconds.

  lda #DOTS
  sta Count
@Dot:
  lda #'.'
  jsr Chrout             ; one character, the routine PrintStr sits on top of
  lda #TICK
  ldx #$00               ; A = low byte, X = high byte of the count
  jsr SysDelay           ; ...and X and Y do not survive this
  dec Count              ; which is why the counter is a byte of RAM
  bne @Dot

  jsr PrintCRLF

; --- Ask the ROM what it is --------------------------------------------------
; KernalVersion hands back the BIOS version in A and X. Printing it is two
; digits and a dot, and it leans on Chrout preserving X across a call — the
; minor version sits in X untouched while the major version is printed.

  lda #<Vers
  ldy #>Vers
  jsr PrintStr
  jsr KernalVersion      ; A = major, X = minor
  ora #'0'               ; a digit 0-9 is its value plus $30
  jsr Chrout
  lda #'.'
  jsr Chrout
  txa                    ; X survived both of those
  ora #'0'
  jsr Chrout
  jsr PrintCRLF

  rts                    ; UP called us as a subroutine, so this lands back
                         ; in the KC Monitor

; =============================================================================
;   NoCard — a machine with nothing to print to
; =============================================================================
;   Not an error, and not a crash: the Kernal degrades gracefully and would
;   have thrown the text away without complaint. Saying so in the one output
;   device this machine definitely has is more use than saying nothing.
; =============================================================================

NoCard:
  lda #$FF
  sta LEDS               ; all eight lit: "fitted, but mute"
  rts

; =============================================================================
;   Data
; =============================================================================

Hello:
  .asciiz "HELLO, KIM"
Vers:
  .asciiz "BIOS v"
