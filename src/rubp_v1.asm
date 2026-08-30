; =============================================================================
; RUBP V1 PROTOCOL MODULE
; =============================================================================

rubp_seq_hi     .byte   0
rubp_seq_lo     .byte   0
player_id_hi    .byte   $FF
player_id_lo    .byte   $FF
game_id_hi      .byte   0
game_id_lo      .byte   0
msg_type_temp   .byte   0
card_count_temp .byte   0
nominated_suit  .byte   $FF
chosen_suit     .byte   0
card_play_buf   .dsb    4, 0

rubp_init
        lda     #0
        sta     rubp_seq_hi
        sta     rubp_seq_lo
        sta     game_id_hi
        sta     game_id_lo
        sta     GAME_OVER_FLAG
        sta     CURSOR_POS
        sta     chosen_suit
        ldx     #0
ri_selected
        sta     SELECTED_FLAGS,x
        inx
        cpx     #4
        bne     ri_selected
        lda     #$FF
        sta     player_id_hi
        sta     player_id_lo
        rts

; A = message type. Build the canonical 16-byte header and clear payload.
build_header
        sta     msg_type_temp
        ldx     #0
        lda     #0
bh_clear
        sta     tx_buffer,x
        inx
        cpx     #64
        bne     bh_clear
        lda     #'R'
        sta     tx_buffer+0
        lda     #'A'
        sta     tx_buffer+1
        lda     #'C'
        sta     tx_buffer+2
        lda     #'H'
        sta     tx_buffer+3
        lda     #PROTOCOL_VER
        sta     tx_buffer+4
        lda     msg_type_temp
        sta     tx_buffer+5
        lda     rubp_seq_hi
        sta     tx_buffer+6
        lda     rubp_seq_lo
        sta     tx_buffer+7
        inc     rubp_seq_lo
        bne     bh_no_carry
        inc     rubp_seq_hi
bh_no_carry
        lda     player_id_hi
        sta     tx_buffer+8
        lda     player_id_lo
        sta     tx_buffer+9
        lda     game_id_hi
        sta     tx_buffer+10
        lda     game_id_lo
        sta     tx_buffer+11
        rts

send_hello
        lda     #MSG_HELLO
        jsr     build_header
        ldx     #0
sh_name
        lda     player_name,x
        sta     tx_buffer+16,x
        inx
        cpx     #16
        bne     sh_name
        lda     #$00
        sta     tx_buffer+32             ; Platform $009F, Oric
        lda     #$9F
        sta     tx_buffer+33
        lda     #$00
        sta     tx_buffer+34             ; RachelSpec v1
        lda     #$01
        sta     tx_buffer+35
        jsr     net_send
        rts

player_name
        .byte   "ORIC", 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; X = card count (1-4), card_play_buf contains encoded cards.
send_play_cards
        stx     card_count_temp
        lda     #MSG_PLAY_CARD
        jsr     build_header
        lda     card_count_temp
        sta     tx_buffer+16
        ldx     #0
spc_cards
        cpx     card_count_temp
        bcs     spc_meta
        lda     card_play_buf,x
        sta     tx_buffer+17,x
        inx
        bne     spc_cards
spc_meta
        lda     nominated_suit
        sta     tx_buffer+49
        lda     #0
        sta     tx_buffer+50
        lda     #1
        sta     tx_buffer+51
        lda     #1                      ; Observed StateHash present
        sta     tx_buffer+52
        ldx     #0
spc_hash
        lda     STATE_HASH,x
        sta     tx_buffer+53,x
        inx
        cpx     #8
        bne     spc_hash
        jsr     net_send
        rts

send_draw
        lda     #MSG_DRAW_CARD
        jsr     build_header
        lda     #0                      ; Cannot play
        sta     tx_buffer+16
        lda     #1
        sta     tx_buffer+17
        lda     #0
        sta     tx_buffer+18
        lda     #1
        sta     tx_buffer+19
        sta     tx_buffer+20             ; Observed StateHash present
        ldx     #0
sd_hash
        lda     STATE_HASH,x
        sta     tx_buffer+21,x
        inx
        cpx     #8
        bne     sd_hash
        jsr     net_send
        rts

send_sync_request
        lda     #MSG_SYNC_REQUEST
        jsr     build_header
        ldx     #0
ssr_turn
        lda     TURN_NUMBER,x
        sta     tx_buffer+16,x
        inx
        cpx     #4
        bne     ssr_turn
        lda     #0
        sta     tx_buffer+20
        lda     #1
        sta     tx_buffer+21
        sta     tx_buffer+22
        ldx     #0
ssr_hash
        lda     STATE_HASH,x
        sta     tx_buffer+23,x
        inx
        cpx     #8
        bne     ssr_hash
        jsr     net_send
        rts

rubp_validate
        lda     rx_buffer+0
        cmp     #'R'
        bne     rv_fail
        lda     rx_buffer+1
        cmp     #'A'
        bne     rv_fail
        lda     rx_buffer+2
        cmp     #'C'
        bne     rv_fail
        lda     rx_buffer+3
        cmp     #'H'
        bne     rv_fail
        lda     rx_buffer+4
        cmp     #PROTOCOL_VER
        bne     rv_fail
        clc
        rts
rv_fail
        sec
        rts

process_welcome
        lda     rx_buffer+16
        sta     player_id_hi
        lda     rx_buffer+17
        sta     player_id_lo
        sta     MY_INDEX
        lda     rx_buffer+18
        sta     game_id_hi
        lda     rx_buffer+19
        sta     game_id_lo
        rts

process_game_start
        lda     rx_buffer+16
        jsr     replace_hand
        rts

process_hand_sync
        lda     rx_buffer+16
        jsr     replace_hand
        ldx     #0
phs_turn
        lda     rx_buffer+49,x
        sta     TURN_NUMBER,x
        inx
        cpx     #4
        bne     phs_turn
        ldx     #0
phs_hash
        lda     rx_buffer+56,x
        sta     STATE_HASH,x
        inx
        cpx     #8
        bne     phs_hash
        rts

; A = count, cards begin at payload offset 1.
replace_hand
        cmp     #33
        bcc     rh_count_ok
        lda     #32
rh_count_ok
        sta     HAND_COUNT
        tax
        ldy     #0
rh_copy
        cpy     HAND_COUNT
        bcs     rh_clear_selection
        lda     rx_buffer+17,y
        sta     MY_HAND,y
        iny
        bne     rh_copy
rh_clear_selection
        lda     #0
        sta     CURSOR_POS
        ldx     #0
rh_clear_loop
        sta     SELECTED_FLAGS,x
        inx
        cpx     #4
        bne     rh_clear_loop
        rts

process_card_drawn
        lda     rx_buffer+16
        sta     card_count_temp
        ldy     #0
pcd_loop
        cpy     card_count_temp
        bcs     pcd_done
        ldx     HAND_COUNT
        cpx     #32
        bcs     pcd_done
        lda     rx_buffer+17,y
        sta     MY_HAND,x
        inc     HAND_COUNT
        iny
        bne     pcd_loop
pcd_done
        rts

process_game_state
        lda     rx_buffer+16
        sta     CURRENT_TURN
        lda     rx_buffer+17
        sta     DIRECTION
        lda     rx_buffer+18
        sta     DISCARD_TOP
        lda     rx_buffer+19
        sta     NOMINATED_SUIT
        lda     rx_buffer+20
        sta     PENDING_DRAWS
        lda     rx_buffer+21
        sta     PENDING_SKIPS
        ldx     #0
pgs_counts
        lda     rx_buffer+23,x
        sta     PLAYER_COUNTS,x
        inx
        cpx     #8
        bne     pgs_counts
        lda     rx_buffer+31
        sta     GAME_OVER_FLAG
        ldx     #0
pgs_turn
        lda     rx_buffer+33,x
        sta     TURN_NUMBER,x
        inx
        cpx     #4
        bne     pgs_turn
        ldx     #0
pgs_hash
        lda     rx_buffer+40,x
        sta     STATE_HASH,x
        inx
        cpx     #8
        bne     pgs_hash
        rts

process_turn_start
        lda     rx_buffer+16
        sta     CURRENT_TURN
        rts

tx_buffer       .dsb    64, 0
rx_buffer       .dsb    64, 0
