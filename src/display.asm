; =============================================================================
; ORIC ATMOS DISPLAY MODULE
; =============================================================================

display_init
        jsr     clear_screen
        rts

display_clear
        jsr     clear_screen
        rts

display_title
        jsr     clear_screen
        ldx     #10
        ldy     #10
        jsr     set_cursor
        lda     #<dt_title
        sta     zp_ptr
        lda     #>dt_title
        sta     zp_ptr+1
        jsr     print_string
        rts

dt_title
        .byte   "===== RACHEL =====", 0

render_game
        jsr     draw_game_screen
        jsr     redraw_game
        rts

render_hand
        jsr     draw_hand
        rts

clear_screen
        jsr     ROM_CLS
        rts

set_cursor
        stx     zp_temp1

        tya
        ldx     #0
        stx     zp_temp2

        asl
        rol     zp_temp2
        asl
        rol     zp_temp2
        asl
        rol     zp_temp2
        sta     zp_temp3
        ldx     zp_temp2
        stx     zp_temp4

        asl
        rol     zp_temp2
        asl
        rol     zp_temp2

        clc
        adc     zp_temp3
        sta     zp_temp3
        lda     zp_temp2
        adc     zp_temp4
        sta     zp_temp4

        lda     zp_temp3
        clc
        adc     zp_temp1
        sta     zp_temp3
        lda     zp_temp4
        adc     #0
        sta     zp_temp4

        lda     zp_temp3
        clc
        adc     #<SCREEN_BASE
        sta     cursor_addr
        lda     zp_temp4
        adc     #>SCREEN_BASE
        sta     cursor_addr+1

        rts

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

draw_border
        ldx     #0
        jsr     set_cursor
        ldx     #SCREEN_WIDTH
        lda     #45
db_loop
        jsr     print_char
        dex
        bne     db_loop
        rts

print_card
        pha

        and     #$0F
        tax
        lda     rank_chars,x
        jsr     print_char

        pla
        lsr
        lsr
        lsr
        lsr
        and     #$03
        tax
        lda     suit_chars,x
        jsr     print_char

        rts

rank_chars
        .byte   "?A23456789TJQK"

suit_chars
        .byte   "HDCS"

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
        ora     #48
        jsr     print_char
        lda     zp_temp3
        ora     #48
        jsr     print_char
        rts
