; OBSOLETE DESIGN NOTE ONLY. This experiment incorrectly treats the internal
; VIA as a free serial port and is deliberately not included by main.asm.
; Production builds use net/acia.asm and the documented $031C 6551 contract.
; =============================================================================
; ORIC ATMOS WIFI NETWORK DRIVER
; Serial via 6522 VIA
; =============================================================================

net_state       .byte   0

; VIA bit-banged serial timing
SERIAL_DELAY    = 208           ; ~9600 baud timing

net_init
        ; Configure VIA for serial I/O
        lda     #%11111111
        sta     VIA_DDRA        ; Port A output
        lda     #%00000000
        sta     VIA_DDRB        ; Port B input
        clc
        rts

net_connect
        lda     #1
        sta     net_state
        ldy     #0
nc_send
        lda     at_connect,y
        beq     nc_wait
        jsr     send_byte
        iny
        bne     nc_send
nc_wait
        jsr     wait_response
        bcs     nc_fail
        lda     #2
        sta     net_state
        clc
        rts
nc_fail
        lda     #0
        sta     net_state
        sec
        rts

at_connect  .byte   "AT+CIPSTART", 13, 0

net_close
        ldy     #0
ncl_send
        lda     at_close,y
        beq     ncl_done
        jsr     send_byte
        iny
        bne     ncl_send
ncl_done
        lda     #0
        sta     net_state
        rts

at_close    .byte   "AT+CIPCLOSE", 13, 0

net_send
        lda     net_state
        cmp     #2
        bne     ns_fail
        ldx     #0
ns_loop
        lda     tx_buffer,x
        jsr     send_byte
        inx
        cpx     #64
        bne     ns_loop
        clc
        rts
ns_fail
        sec
        rts

net_recv
        lda     net_state
        cmp     #2
        bne     nr_fail
        ldx     #0
nr_loop
        jsr     recv_byte_timeout
        bcs     nr_partial
        sta     rx_buffer,x
        inx
        cpx     #64
        bne     nr_loop
        clc
        rts
nr_partial
        lda     #0
nr_fill
        sta     rx_buffer,x
        inx
        cpx     #64
        bne     nr_fill
nr_fail
        sec
        rts

; Bit-banged serial send
send_byte
        pha
        ; Start bit (low)
        lda     #0
        sta     VIA_ORA
        jsr     bit_delay
        ; Data bits
        pla
        ldx     #8
sb_bits
        pha
        and     #1
        sta     VIA_ORA
        jsr     bit_delay
        pla
        lsr
        dex
        bne     sb_bits
        ; Stop bit (high)
        lda     #1
        sta     VIA_ORA
        jsr     bit_delay
        rts

; Bit-banged serial receive with timeout
recv_byte_timeout
        ldx     #0
        ldy     #0
rbt_wait_start
        lda     VIA_ORB
        and     #1
        beq     rbt_got_start
        dex
        bne     rbt_wait_start
        dey
        bne     rbt_wait_start
        sec
        rts
rbt_got_start
        jsr     half_bit_delay
        lda     #0
        sta     zp_temp4
        ldx     #8
rbt_bits
        jsr     bit_delay
        lda     VIA_ORB
        and     #1
        lsr     zp_temp4
        ora     zp_temp4
        ror
        sta     zp_temp4
        dex
        bne     rbt_bits
        jsr     bit_delay
        lda     zp_temp4
        clc
        rts

bit_delay
        pha
        lda     #SERIAL_DELAY
bd_loop
        sec
        sbc     #1
        bne     bd_loop
        pla
        rts

half_bit_delay
        pha
        lda     #(SERIAL_DELAY / 2)
hbd_loop
        sec
        sbc     #1
        bne     hbd_loop
        pla
        rts

wait_response
        ldx     #0
wr_loop
        jsr     recv_byte_timeout
        bcs     wr_timeout
        cmp     #'O'
        bne     wr_loop
        jsr     recv_byte_timeout
        bcs     wr_timeout
        cmp     #'K'
        bne     wr_loop
        clc
        rts
wr_timeout
        sec
        rts
