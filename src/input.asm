; =============================================================================
; ORIC ATMOS INPUT MODULE
; =============================================================================

get_input
        jsr     wait_key
        rts

wait_key
        jsr     ROM_GETKEY
        rts

check_key
        lda     VIA_ORB
        and     #$08
        beq     ck_none

        lda     VIA_ORA
        rts

ck_none
        lda     #0
        rts

input_line
        stx     zp_temp1
        ldy     #0

il_loop
        jsr     wait_key

        cmp     #KEY_RETURN
        beq     il_done

        cmp     #KEY_LEFT
        beq     il_delete

        cpy     zp_temp1
        bcs     il_loop

        cmp     #32
        bcc     il_loop
        cmp     #127
        bcs     il_loop

        sta     (zp_ptr),y
        iny
        jsr     ROM_PRINT
        jmp     il_loop

il_delete
        cpy     #0
        beq     il_loop

        dey
        lda     #KEY_LEFT
        jsr     ROM_PRINT
        lda     #32
        jsr     ROM_PRINT
        lda     #KEY_LEFT
        jsr     ROM_PRINT
        jmp     il_loop

il_done
        lda     #0
        sta     (zp_ptr),y
        tya
        rts

cursor_left
        lda     CURSOR_POS
        beq     cl_done
        dec     CURSOR_POS
cl_done
        rts

cursor_right
        lda     CURSOR_POS
        clc
        adc     #1
        cmp     HAND_COUNT
        bcs     cr_done
        inc     CURSOR_POS
cr_done
        rts

toggle_select
        lda     CURSOR_POS
        cmp     #8
        bcs     ts_high
        tax
        lda     #1
ts_shift
        cpx     #0
        beq     ts_toggle_lo
        asl
        dex
        bne     ts_shift
ts_toggle_lo
        eor     SELECTED_LO
        sta     SELECTED_LO
        rts
ts_high
        sec
        sbc     #8
        tax
        lda     #1
ts_shift2
        cpx     #0
        beq     ts_toggle_hi
        asl
        dex
        bne     ts_shift2
ts_toggle_hi
        eor     SELECTED_HI
        sta     SELECTED_HI
        rts
