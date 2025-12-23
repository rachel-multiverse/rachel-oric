; =============================================================================
; ORIC ATMOS DISPLAY MODULE
; =============================================================================

; -----------------------------------------------------------------------------
; Initialize display
; -----------------------------------------------------------------------------
display_init
        jsr     clear_screen
        rts

; -----------------------------------------------------------------------------
; Clear screen (use ROM)
; -----------------------------------------------------------------------------
clear_screen
        jsr     ROM_CLS
        rts

; -----------------------------------------------------------------------------
; Set cursor position
; Input: X = column (0-39), Y = row (0-27)
; -----------------------------------------------------------------------------
set_cursor
        stx     zp_temp1        ; Save column

        ; Calculate address: SCREEN_BASE + row * 40 + column
        tya
        ldx     #0
        stx     zp_temp2        ; High byte

        ; Multiply by 40 (32 + 8)
        asl     a               ; *2
        rol     zp_temp2
        asl     a               ; *4
        rol     zp_temp2
        asl     a               ; *8
        rol     zp_temp2
        sta     zp_temp3
        ldx     zp_temp2
        stx     zp_temp4

        asl     a               ; *16
        rol     zp_temp2
        asl     a               ; *32
        rol     zp_temp2

        clc
        adc     zp_temp3        ; 32 + 8 = 40
        sta     zp_temp3
        lda     zp_temp2
        adc     zp_temp4
        sta     zp_temp4

        ; Add column
        lda     zp_temp3
        clc
        adc     zp_temp1
        sta     zp_temp3
        lda     zp_temp4
        adc     #0
        sta     zp_temp4

        ; Add base address
        lda     zp_temp3
        clc
        adc     #<SCREEN_BASE
        sta     cursor_addr
        lda     zp_temp4
        adc     #>SCREEN_BASE
        sta     cursor_addr+1

        rts

cursor_addr
        .word   SCREEN_BASE

; -----------------------------------------------------------------------------
; Print character
; Input: A = character
; -----------------------------------------------------------------------------
print_char
        pha
        ldy     #0
        pla
        sta     (cursor_addr),y
        inc     cursor_addr
        bne     pc_done
        inc     cursor_addr+1
pc_done
        rts

; -----------------------------------------------------------------------------
; Print null-terminated string
; Input: zp_ptr = string address
; -----------------------------------------------------------------------------
print_string
        ldy     #0
ps_loop
        lda     (zp_ptr),y
        beq     ps_done
        jsr     print_char
        iny
        bne     ps_loop
ps_done
        rts

; -----------------------------------------------------------------------------
; Clear a row
; Input: Y = row number
; -----------------------------------------------------------------------------
clear_row
        ldx     #0
        jsr     set_cursor
        ldx     #SCREEN_WIDTH
        lda     #32
cr_loop
        jsr     print_char
        dex
        bne     cr_loop
        rts

; -----------------------------------------------------------------------------
; Draw horizontal border
; Input: Y = row number
; -----------------------------------------------------------------------------
draw_border
        ldx     #0
        jsr     set_cursor
        ldx     #SCREEN_WIDTH
        lda     #'-'
db_loop
        jsr     print_char
        dex
        bne     db_loop
        rts

; -----------------------------------------------------------------------------
; Print a card
; Input: A = card byte
; -----------------------------------------------------------------------------
print_card
        pha

        and     #$0F            ; Rank
        tax
        lda     rank_chars,x
        jsr     print_char

        pla
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$03            ; Suit
        tax
        lda     suit_chars,x
        jsr     print_char

        rts

rank_chars
        .byte   "?A23456789TJQK"

suit_chars
        .byte   "HDCS"

; -----------------------------------------------------------------------------
; Print 2-digit number
; Input: A = number (0-99)
; -----------------------------------------------------------------------------
print_number_2d
        sta     zp_temp3
        ldx     #0
pn2d_tens
        cmp     #10
        bcc     pn2d_print
        sec
        sbc     #10
        inx
        bne     pn2d_tens
pn2d_print
        sta     zp_temp3
        txa
        ora     #'0'
        jsr     print_char
        lda     zp_temp3
        ora     #'0'
        jsr     print_char
        rts
