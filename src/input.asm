; =============================================================================
; ORIC ATMOS INPUT MODULE
; =============================================================================

; -----------------------------------------------------------------------------
; Wait for key (blocking)
; Returns: A = key code
; -----------------------------------------------------------------------------
wait_key
        jsr     ROM_GETKEY
        rts

; -----------------------------------------------------------------------------
; Check for key (non-blocking)
; Returns: A = key if pressed, 0 if no key
; -----------------------------------------------------------------------------
check_key
        ; Check keyboard via VIA
        lda     VIA_ORB
        and     #$08            ; Key pressed bit
        beq     ck_none

        ; Get the key
        lda     VIA_ORA
        rts

ck_none
        lda     #0
        rts

; -----------------------------------------------------------------------------
; Input line
; Input: zp_ptr = buffer, X = max length
; Returns: A = length entered
; -----------------------------------------------------------------------------
input_line
        stx     zp_temp1        ; Max length
        ldy     #0              ; Current position

il_loop
        jsr     wait_key

        cmp     #KEY_RETURN
        beq     il_done

        cmp     #KEY_LEFT
        beq     il_delete

        cpy     zp_temp1
        bcs     il_loop         ; At max

        cmp     #32
        bcc     il_loop         ; Non-printable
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
