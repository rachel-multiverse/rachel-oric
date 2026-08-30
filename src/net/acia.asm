; =============================================================================
; ORIC ATMOS 6551 ACIA / HAYES WIFI MODEM DRIVER
; =============================================================================
; Real hardware uses a 6551-compatible ACIA decoded at 031C through 031F.
; matching the established Euphoric Oric serial extension. The ACIA connects
; through 3.3V/5V level translation to a Hayes-compatible WiFi modem.

ACIA_DATA       = $031C
ACIA_STATUS     = $031D
ACIA_COMMAND    = $031E
ACIA_CONTROL    = $031F

ACIA_RX_FULL    = %00001000
ACIA_TX_EMPTY   = %00010000
ACIA_CMD_8N1    = $0B
ACIA_CTL_9600   = $1E

net_state       .byte   0

net_init
        lda     #0                      ; Programmed reset
        sta     ACIA_STATUS
        lda     #ACIA_CMD_8N1
        sta     ACIA_COMMAND
        lda     #ACIA_CTL_9600
        sta     ACIA_CONTROL
        lda     ACIA_STATUS
        and     #ACIA_TX_EMPTY
        beq     ni_fail
        lda     #0
        sta     net_state
        clc
        rts
ni_fail
        sec
        rts

net_connect
        lda     #1
        sta     net_state
        ldy     #0
nc_prefix
        lda     at_dial,y
        beq     nc_address
        jsr     send_byte
        iny
        bne     nc_prefix
nc_address
        ldy     #0
        lda     #0
        sta     zp_temp4
nc_address_byte
        lda     input_buffer,y
        beq     nc_port
        cmp     #':'
        bne     nc_address_send
        inc     zp_temp4
nc_address_send
        jsr     send_byte
        iny
        bne     nc_address_byte
nc_port
        lda     zp_temp4
        bne     nc_return
        ldy     #0
nc_default_port
        lda     default_port,y
        beq     nc_return
        jsr     send_byte
        iny
        bne     nc_default_port
nc_return
        lda     #13
        jsr     send_byte
        jsr     wait_connect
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

at_dial         .byte   "ATDT", 0
default_port    .byte   ":6502", 0

net_close
        ; Drop DTR rather than risk treating a Hayes escape as RUBP data.
        lda     #0
        sta     ACIA_COMMAND
        lda     #0
        sta     net_state
        rts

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
        bcs     nr_fail
        sta     rx_buffer,x
        inx
        cpx     #64
        bne     nr_loop
        clc
        rts
nr_fail
        sec
        rts

send_byte
        pha
sb_wait
        lda     ACIA_STATUS
        and     #ACIA_TX_EMPTY
        beq     sb_wait
        pla
        sta     ACIA_DATA
        rts

recv_byte_timeout
        ldx     #0
        ldy     #0
rbt_wait
        lda     ACIA_STATUS
        and     #ACIA_RX_FULL
        bne     rbt_ready
        dex
        bne     rbt_wait
        dey
        bne     rbt_wait
        sec
        rts
rbt_ready
        lda     ACIA_DATA
        clc
        rts

wait_connect
        ldy     #0
wc_next
        jsr     recv_byte_timeout
        bcs     wc_fail
        cmp     connect_token,y
        beq     wc_match
        ldy     #0
        cmp     connect_token
        bne     wc_next
wc_match
        iny
        lda     connect_token,y
        bne     wc_next
        clc
        rts
wc_fail
        sec
        rts

connect_token   .byte   "CONNECT", 0
