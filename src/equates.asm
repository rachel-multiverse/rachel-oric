; =============================================================================
; ORIC ATMOS EQUATES
; =============================================================================

; Screen memory
SCREEN_BASE     = $BB80         ; TEXT screen start
SCREEN_WIDTH    = 40
SCREEN_HEIGHT   = 28

; Zero page
zp_ptr          = $00
zp_ptr2         = $02
zp_temp1        = $04
zp_temp2        = $05
zp_temp3        = $06
zp_temp4        = $07
cursor_addr     = $08           ; 2 bytes for indirect addressing

; 6522 VIA
VIA_ORB         = $0300         ; Output Register B
VIA_ORA         = $0301         ; Output Register A
VIA_DDRB        = $0302         ; Data Direction B
VIA_DDRA        = $0303         ; Data Direction A
VIA_T1CL        = $0304         ; Timer 1 Counter Low
VIA_T1CH        = $0305         ; Timer 1 Counter High
VIA_ACR         = $030B         ; Auxiliary Control
VIA_PCR         = $030C         ; Peripheral Control
VIA_IFR         = $030D         ; Interrupt Flag
VIA_IER         = $030E         ; Interrupt Enable

; ROM Routines
ROM_PRINT       = $E905         ; Print char in A
ROM_GETKEY      = $EB78         ; Get key (blocking)
ROM_CLS         = $F8B3         ; Clear screen

; Key codes
KEY_LEFT        = 8             ; Cursor left
KEY_RIGHT       = 9             ; Cursor right
KEY_UP          = 11            ; Cursor up
KEY_DOWN        = 10            ; Cursor down
KEY_RETURN      = 13
KEY_SPACE       = 32
KEY_ESCAPE      = 27
KEY_D           = 68
KEY_d           = 100
KEY_Q           = 81
KEY_q           = 113

; Key aliases
KEY_QUIT        = KEY_Q
KEY_SELECT      = KEY_SPACE
KEY_PLAY        = KEY_RETURN
KEY_DRAW        = KEY_D

; RUBP Protocol Constants
MAGIC_0         = 82            ; 'R'
MAGIC_1         = 65            ; 'A'
MAGIC_2         = 67            ; 'C'
MAGIC_3         = 72            ; 'H'
PROTOCOL_VER    = 1

; Header offsets
HDR_MAGIC       = 0
HDR_VERSION     = 4
HDR_TYPE        = 5
HDR_FLAGS       = 6
HDR_RESERVED    = 7
HDR_SEQ         = 8
HDR_PLAYER_ID   = 10
HDR_GAME_ID     = 12
HDR_CHECKSUM    = 14
PAYLOAD_START   = 16
PAYLOAD_SIZE    = 48

; Message types
MSG_JOIN        = $01
MSG_LEAVE       = $02
MSG_READY       = $03
MSG_GAME_START  = $10
MSG_GAME_STATE  = $11
MSG_GAME_END    = $12
MSG_PLAY_CARDS  = $20
MSG_DRAW_CARD   = $21
MSG_NOMINATE    = $22
MSG_ACK         = $F0
MSG_NAK         = $F1

; Connection states
CONN_DISCONNECTED = 0
CONN_HANDSHAKE    = 1
CONN_WAITING      = 2
CONN_PLAYING      = 3

; Card constants
SUIT_HEARTS     = 0
SUIT_DIAMONDS   = 1
SUIT_CLUBS      = 2
SUIT_SPADES     = 3

RANK_ACE        = 1
RANK_JACK       = 11
RANK_QUEEN      = 12
RANK_KING       = 13

; Game state variables
CURRENT_TURN    = $0400
DIRECTION       = $0401
DISCARD_TOP     = $0402
NOMINATED_SUIT  = $0403
PENDING_DRAWS   = $0404
PENDING_SKIPS   = $0405
MY_INDEX        = $0406
HAND_COUNT      = $0407
PLAYER_COUNTS   = $0408         ; 8 bytes
MY_HAND         = $0410         ; 16 bytes
CURSOR_POS      = $0420
SELECTED_LO     = $0421
SELECTED_HI     = $0422
