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
KEY_D           = 'D'
KEY_d           = 'd'

; Oric attribute codes
ATTR_INK_BLACK  = 0
ATTR_INK_RED    = 1
ATTR_INK_GREEN  = 2
ATTR_INK_YELLOW = 3
ATTR_INK_BLUE   = 4
ATTR_INK_MAGENTA = 5
ATTR_INK_CYAN   = 6
ATTR_INK_WHITE  = 7
ATTR_PAPER      = 16            ; Add to color for paper

; RUBP Protocol Constants
MAGIC_0         = 'R'
MAGIC_1         = 'A'
MAGIC_2         = 'C'
MAGIC_3         = 'H'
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
