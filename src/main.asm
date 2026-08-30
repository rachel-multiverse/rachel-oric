; =============================================================================
; RACHEL - ORIC ATMOS MAIN MODULE
; 6502 Assembly - Entry point and main loop
; =============================================================================

        * = $0500

start
        sei
        jsr     init_system
        bcc     init_ok
        jmp     conn_failed
init_ok
        jsr     display_init
        jsr     display_title

        ; Get server address
        jsr     input_ip_address

        ; Connect to server
        jsr     do_connect
        bcc     conn_ok
        jmp     conn_failed
conn_ok

        ; Initialize RUBP
        jsr     rubp_init

        ; Negotiate RachelSpec v1 and claim a player slot.
        jsr     send_hello

        ; Wait for game to start
        jsr     wait_for_game

        ; Main game loop
main_loop
        jsr     net_recv
        bcs     ml_no_msg

        jsr     rubp_validate
        bcs     ml_no_msg

        lda     rx_buffer+5
        cmp     #MSG_GAME_STATE
        bne     ml_check_hand

        jsr     process_game_state
        jsr     render_game
        lda     GAME_OVER_FLAG
        beq     ml_input
        jmp     game_over

ml_check_hand
        cmp     #MSG_HAND_SYNC
        bne     ml_check_drawn
        jsr     process_hand_sync
        jsr     render_hand
        jmp     ml_input
ml_check_drawn
        cmp     #MSG_CARD_DRAWN
        bne     ml_check_turn
        jsr     process_card_drawn
        jsr     render_hand
        jmp     ml_input
ml_check_turn
        cmp     #MSG_TURN_START
        bne     ml_check_error
        jsr     process_turn_start
        jsr     render_game
        jmp     ml_input
ml_check_error
        cmp     #MSG_ERROR
        bne     ml_check_end
        jsr     send_sync_request
        jmp     main_loop
ml_check_end
        cmp     #MSG_PLAYER_WON
        bne     ml_no_msg
        jmp     game_over

ml_no_msg
ml_input
        ; Check if it's our turn
        lda     CURRENT_TURN
        cmp     MY_INDEX
        beq     ml_read_input
        jmp     main_loop

        ; Handle input
ml_read_input
        jsr     get_input
        cmp     #KEY_QUIT
        bne     ml_not_quit
        jmp     quit_game
ml_not_quit
        cmp     #KEY_LEFT
        beq     ml_left
        cmp     #KEY_RIGHT
        beq     ml_right
        cmp     #KEY_SELECT
        beq     ml_select
        cmp     #KEY_UP
        beq     ml_suit_next
        cmp     #KEY_DOWN
        beq     ml_suit_prev
        cmp     #KEY_PLAY
        bne     ml_chk_draw
        jmp     ml_play
ml_chk_draw
        cmp     #KEY_DRAW
        beq     ml_draw
        jmp     main_loop

ml_left
        jsr     cursor_left
        jsr     render_hand
        jmp     main_loop

ml_right
        jsr     cursor_right
        jsr     render_hand
        jmp     main_loop

ml_select
        jsr     toggle_select
        jsr     render_hand
        jmp     main_loop

ml_suit_next
        lda     chosen_suit
        clc
        adc     #1
        and     #3
        sta     chosen_suit
        jmp     main_loop

ml_suit_prev
        lda     chosen_suit
        sec
        sbc     #1
        and     #3
        sta     chosen_suit
        jmp     main_loop

ml_play
        jsr     count_selected
        beq     ml_play_done    ; Nothing selected
        jsr     build_play_msg
ml_play_done
        jmp     main_loop

ml_draw
        jsr     send_draw
        jmp     main_loop

conn_failed
        jsr     display_clear
        lda     #<msg_conn_fail
        sta     zp_ptr
        lda     #>msg_conn_fail
        sta     zp_ptr+1
        jsr     print_string
        jmp     wait_key

game_over
        jsr     display_clear
        lda     #<msg_game_over
        sta     zp_ptr
        lda     #>msg_game_over
        sta     zp_ptr+1
        jsr     print_string
        jsr     wait_key

quit_game
        jsr     net_close
        cli
        rts

; -----------------------------------------------------------------------------
; Helper routines
; -----------------------------------------------------------------------------
init_system
        jsr     net_init
        rts

input_ip_address
        jsr     display_clear
        lda     #<msg_enter_ip
        sta     zp_ptr
        lda     #>msg_enter_ip
        sta     zp_ptr+1
        jsr     print_string
        lda     #<input_buffer
        sta     zp_ptr
        lda     #>input_buffer
        sta     zp_ptr+1
        ldx     #21
        jsr     input_line
        rts

do_connect
        jsr     display_clear
        lda     #<msg_connecting
        sta     zp_ptr
        lda     #>msg_connecting
        sta     zp_ptr+1
        jsr     print_string
        jsr     net_connect
        rts

wait_for_game
        jsr     display_clear
        lda     #<msg_waiting
        sta     zp_ptr
        lda     #>msg_waiting
        sta     zp_ptr+1
        jsr     print_string
wfg_loop
        jsr     net_recv
        bcs     wfg_loop
        jsr     rubp_validate
        bcs     wfg_loop
        lda     rx_buffer+5
        cmp     #MSG_WELCOME
        bne     wfg_check_start
        jsr     process_welcome
        jmp     wfg_loop
wfg_check_start
        cmp     #MSG_GAME_START
        bne     wfg_check_state
        jsr     process_game_start
        jmp     wfg_loop
wfg_check_state
        cmp     #MSG_GAME_STATE
        bne     wfg_loop
        jsr     process_game_state
        rts

count_selected
        ldx     #0
        ldy     #0
        lda     HAND_COUNT
        beq     cs_done
cs_loop
        txa
        jsr     check_selected
        beq     cs_next
        iny
cs_next
        inx
        cpx     HAND_COUNT
        bne     cs_loop
cs_done
        tya
        rts

build_play_msg
        ldx     #0
        ldy     #0
        lda     #$FF
        sta     nominated_suit
bpm_loop
        txa
        jsr     check_selected
        beq     bpm_next
        lda     MY_HAND,x
        sta     card_play_buf,y
        and     #$3F
        cmp     #14
        bne     bpm_not_ace
        lda     chosen_suit
        sta     nominated_suit
bpm_not_ace
        iny
        cpy     #4
        bcs     bpm_send
bpm_next
        inx
        cpx     HAND_COUNT
        bne     bpm_loop
bpm_send
        tya
        tax
        jsr     send_play_cards
        ldx     #0
        lda     #0
bpm_clr
        sta     SELECTED_FLAGS,x
        inx
        cpx     #4
        bne     bpm_clr
        rts

; -----------------------------------------------------------------------------
; Data
; -----------------------------------------------------------------------------
msg_enter_ip    .byte   "ENTER SERVER IP:", 13, 0
msg_connecting  .byte   "CONNECTING...", 13, 0
msg_waiting     .byte   "WAITING FOR GAME...", 13, 0
msg_conn_fail   .byte   "CONNECTION FAILED", 13, 0
msg_game_over   .byte   "GAME OVER!", 13, 0

; -----------------------------------------------------------------------------
; Includes
; -----------------------------------------------------------------------------
        .include "equates.asm"
        .include "display.asm"
        .include "input.asm"
        .include "game.asm"
        .include "connect.asm"
        .include "rubp_v1.asm"
        .include "net/acia.asm"
