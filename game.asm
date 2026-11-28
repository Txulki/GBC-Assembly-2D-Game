; Game.asm

INCLUDE "hardware.inc"

SECTION "Header", ROM0[$100]

	jp EntryPoint

	ds $150 - @, 0 ; Make room for the header

EntryPoint:
	
	;Enables the VBLANK interruption.
	ld a, IE_VBLANK
	ldh [rIE], a ;rIE is the Interrupt Enable register
	
	;rIF is the register CPU uses to begin an interruption.
	;Initialize it to 0.
	ld a, 0 
	ldh [rIF], a 
	
	ld a, 0
	ld [rNR52], a			;Disable the audio circuit
	
	ei
	
	ld sp, $e000
	
	;Initialize the global variables (RAM is filled with garbage values)
	ld a, 0
	ld [wFrameCounter], a
	ld [wCurKeys], a
	ld [wNewKeys], a

	; Do not turn the LCD off outside of VBlank
.waitVBlank:
	ld a, [rLY] 			;Check current scanline
	cp SCREEN_HEIGHT_PX		;Compare scanline to first scanline of VBLANK
	jr c, .waitVBlank		;Loop while carry is set

	;VBlank
	ld a, 0
	ld [rLCDC], a			;Disable the LCD screen
	
	; Load the color palette
	call ColorPalette
	call ClearBGAttributes
	

;===============
;OBJECTS (160/4bytes = 40 objects of 4 bytes)
;===============
;---------------
;CLEAR THE OAM (Object memory)
;---------------
	ld a, 0 
	ld b, 160 ;OAM is 160 bytes long
	ld hl, STARTOF(OAM)
.clearOam:
	ld [hli], a
	dec b 
	jr nz, .clearOam
	
;---------------
;CREATE OBJECT
;---------------
	ld hl, STARTOF(OAM)
	ld a, 128 + 16 ;Y position from top + offset
	ld [hli], a 
	ld a, 64 + 8 ;X position from left + offset
	ld[hli], a
	ld a, 0
	ld [hli], a ;TileID = 0
	ld[hli], a ;Obj attributes = 0
	
	; Copy tiles to VRAM
	ld de, TileData		
	ld hl, STARTOF(VRAM) + $1000	;Load the destination address in VRAM 
	ld bc, TileData.end - TileData 	;Load number of bytes to copy (2*16)
	
	call MemCopy ;@params de: Source, hl: Destination, bc: Length

	ld de, TilemapData	;Load source of tilemap into DE
    ld hl, TILEMAP0     ; Point HL to the first byte of the tilemap ($9800)
    ld b, SCREEN_HEIGHT ; Load height of the screen in tiles into B 

.tilemapLoop
	ld c, SCREEN_WIDTH	;20 Tiles (Width of screen)
.rowLoop
	ld a, [de]			;Byte from address
	ld [hli], a			;Point to current tilemap byte
	inc de
	dec c
	jr nz, .rowLoop
	
	push de
	ld de, TILEMAP_WIDTH - SCREEN_WIDTH 
	add hl, de
	pop de
	dec b
	jr nz, .tilemapLoop

    ld a, 0             ; Load zero into the register A
    ldh [rSCX], a       ; Set the background scroll registers to show the top-left
    ldh [rSCY], a       ;  corner of the background in the top-left corner of the screen
	
;---------------
;LOAD OBJ IMAGE
;---------------
    ; Copy the paddle tile
    ld de, Paddle
    ld hl, $8000
    ld bc, PaddleEnd - Paddle
	call MemCopy ;@params de: Source, hl: Destination, bc: Length

    ; Combine flag constants defined in hardware.inc into a single value with logical ORs and load it into A
    ; Note that some of these constants (LCDC_OBJ_OFF, LCDC_WIN_OFF) are zero, but are included for clarity
    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF
    ldh [rLCDC], a      ; Enable and configure the LCD to show the background
	
	;Initialize display registers
	ld a, %11100100
    ld [rBGP], a
    ld a, %11100100
    ld [rOBP0], a

LoopForever:
	halt
	jr LoopForever

SECTION "VBlank Interruption", ROM0[INT_HANDLER_VBLANK]
VBlankInterrupt:
	push af
	push bc
	push de
	push hl
	jp VBlankHandler
	
SECTIOn "VBlank Handler", ROM0
VBlankHandler:
	
	;Update the FrameCounter
	ld a, [wFrameCounter]
	inc a 
	ld [wFrameCounter], a
	cp a, 1
	jp nz, EndVBlankHandler
	
	call GetKeys ;Update input during VBlank
	
	ld a, 0
	ld [wFrameCounter], a
	
	ld b, 0 ;Horizontal speed
	ld c, 0 ;Vertical speed
	
CheckLeft:
	ld a, [wCurKeys]
	and a, PAD_LEFT
	jr z, CheckRight
Left:
	dec b

CheckRight:
	ld a, [wCurKeys]
	and a, PAD_RIGHT
	jr z, CheckUp
Right:
	inc b
		
	;cp a, 161
	;jr z, CheckUp
	;ld [STARTOF(OAM) + 1], a
	
CheckUp:
	ld a, [wCurKeys]
	and a, PAD_DOWN
	jr z, CheckDown
Up:
	inc c 
	;ld a, [STARTOF(OAM)]
	;dec a 
	
	;cp a, 15
	;jr z, EndVBlankHandler
	;ld [STARTOF(OAM)], a

CheckDown: 
	ld a, [wCurKeys]
	and a, PAD_UP
	jr z, CollisionCheck
Down:
	dec c 
	;ld a, [STARTOF(OAM)]
	;inc a
	 
	;cp a, 158
	;jr z, EndVBlankHandler
	;ld [STARTOF(OAM)], a

CollisionCheck:

.horizontal:
	;Check if horizontal speed is not 0
	ld a, b 
	cp 1
	jr c, .vertical
	jr z, .movingRight
	
.movingLeft:
	ld d, 8
	jr .checkHorizontal

.movingRight:
	ld d, 1

.checkHorizontal:

	push bc 
	ld hl, STARTOF(OAM) 

	;En a cargamos la posición actual 
	ld a, [hli]
	sub 16
	ld c, a 
	
	ld a, [hl]
	sub d 
	add a, b ;Here we add the horizontal speed
	ld b, a 
	
	;Obtain the tile we would move to with the horizontal speed
	call GetTileAddrFromPos 
	pop bc
	ld a, [hl]
	cp 0 
	
	jr nz, .vertical ;If the tile is not 0 for now it is a collision
	;Move
	
	ld a, [STARTOF(OAM) + 1]
	add a, b 
	
	cp 7 
	jr z, .vertical
	cp 161
	jr z, .vertical 
	ld [STARTOF(OAM) + 1], a
	
	

.vertical:
	;Check if vertical speed is not 0
	ld a , c
	or a
	jr z, EndVBlankHandler
	
	;CHECK PRIMERA ESQUINA ABAJO INFERIOR
	push bc 
	ld hl, STARTOF(OAM)
	
	ld a, [hli]
	sub 16
	add a, c 
	ld c, a 
	
	ld a, [hl]
	sub 8
	ld b, a
	
	call GetTileAddrFromPos 
	pop bc
	ld a, [hl]
	cp 0
	jr nz, EndVBlankHandler 
	
	ld a, [STARTOF(OAM)]
	add a, c 
	
	cp 15
	jr z, EndVBlankHandler 
	cp 158
	jr z, EndVBlankHandler
	
	;CHECK SEGUNDA ESQUINA ABAJO IZQUIERDA
	push bc 
	ld hl, STARTOF(OAM)
	
	ld a, [hli]
	sub 16
	add a, c 
	ld c, a 
	
	ld a, [hl]
	sub 1
	ld b, a
	
	call GetTileAddrFromPos 
	pop bc
	ld a, [hl]
	cp 0
	jr nz, EndVBlankHandler 
	
	ld a, [STARTOF(OAM)]
	add a, c 
	
	cp 15
	jr z, EndVBlankHandler 
	cp 158
	jr z, EndVBlankHandler
	ld [STARTOF(OAM)], a
		
EndVBlankHandler:

	;Get current player tile
	ld hl, STARTOF(OAM)
	ld c, [hl]
	inc hl
	ld b, [hl]
	call GetTileAddrFromPos ;@returns hl
	
	ld d, h
	ld e, l
	ld a, [hl] 

	pop hl
	pop de
	pop bc
	pop af
	reti
	
SECTION "InputController", ROM0

;Reads the keys
GetKeys: 
	;Poll half the controller
	ld a, JOYP_GET_BUTTONS
	call .onenibble
	ld b, a ;B7-4 = 1; B3-0 = unpressed buttons
	
	;Poll other half of the controller 
	ld a, JOYP_GET_CTRL_PAD
	call .onenibble
	swap a ;A7-4 = unpressed directions; A3-0 = 1
	xor a, b ; A = pressed buttons + directions
	ld b, a ; B = pressed buttons + directions
	
	ld a, JOYP_GET_NONE
	ldh [rJOYP], a 
	
	;Combine with previous current keys to make new keys
	ld a, [wCurKeys]
	xor a, b 
	and a, b
	ld [wNewKeys], a
	ld a, b
	ld [wCurKeys], a
	ret 

.onenibble 
	ldh [rJOYP], a ;Switch the key matrix
	call .knownret ;Burn 10 cycles calling a known ret
	ldh a, [rJOYP] ; ignore value while waiting for the key matrix to settle
	  ldh a, [rJOYP]
	  ldh a, [rJOYP] ; this read counts
	  or a, $F0 ; A7-4 = 1; A3-0 = unpressed keys
.knownret
	ret
	
;Obtains the tile index of the tile on the desired position.
; @param b: X point in pixels
; @param c: Y point in pixels
; @returns hl: Tilemap memory address
GetTileAddrFromPos:
	;Get Y tile: Divide / 8 and Multiply * 32
	ld a, c 
	and %11111000
	ld l, a 
	ld h, 0
	add hl, hl 
	add hl, hl
	
	;Get X tile: Divide / 8
	ld a, b
	rrca ;/2
	rrca ;/2
	rrca ;/2
	and %00011111 

	ld e, a
	ld d, 0
	add hl, de 
	
	ld de, TILEMAP0
	add hl, de
	ret


SECTION "Graphics", ROM0

;Definition of the tile
TileData:
	incbin "build/resources/ForestGBC.2bpp"
.end

TilemapData:
	incbin "build/resources/Forest01.tilemap"
TilemapDataEnd:
.end

Paddle:
    dw `13333331
    dw `30000003
    dw `13333331
    dw `00000000
    dw `00000000
    dw `00000000
    dw `00000000
    dw `00000000
PaddleEnd:

SECTION "MemoryManagement", ROM0

;Copy bytes from one area to another.
; @param de: Source
; @param hl: Destination
; @param bc: Length
MemCopy: 
	ld a, [de] 	;Load de into a 
	ld [hli], a	;Load a into hl and increase the destination position
	inc de		;We will also write the next source position
	dec bc		;bc is the length => we compare the length
	ld a, b
	or a, c 
	jp nz, MemCopy ;If we didnt finish redo
	ret	;Go back


SECTION "ColorPalette", ROM0
ColorPalette:
    ; Select background palette 0, auto-increment enabled
    ld a, $80
    ldh [rBCPS], a

    ; Color 3: Rosa pastel (#FF9587)
    ld a, $5F
    ldh [rBCPD], a
    ld a, $44
    ldh [rBCPD], a
	
    ; Color 0: Miel dorada (#FFC247)
    ld a, $1F
    ldh [rBCPD], a
    ld a, $23
    ldh [rBCPD], a

	; Color 1: Ámbar tostado (#C98235)
    ld a, $19
    ldh [rBCPD], a
    ld a, $1A
    ldh [rBCPD], a
	
    ; Color 2: Marfil mallorn (#FFF4D6)
    ld a, $DF
    ldh [rBCPD], a
    ld a, $6B
    ldh [rBCPD], a
	

	
ObjectPalette:
    ; Select object palette 0, auto-increment enabled
    ld a, $80
    ldh [rOCPS], a

    ; Color 0: Transparent (palette index 0)
    ld a, $00
    ldh [rOCPD], a
    ld a, $00
    ldh [rOCPD], a

    ; Color 1: Ámbar tostado (#C98235)
    ld a, $19
    ldh [rOCPD], a
    ld a, $1A
    ldh [rOCPD], a

    ; Color 2: Marfil mallorn (#FFF4D6)
    ld a, $DF
    ldh [rOCPD], a
    ld a, $6B
    ldh [rOCPD], a

    ; Color 3: Rosa pastel (#FF9587)
    ld a, $5F
    ldh [rOCPD], a
    ld a, $44
    ldh [rOCPD], a

    ret
	
ClearBGAttributes:
    ; Select VRAM bank 1
    ld a, 1
    ldh [rVBK], a

    ; Clear the complete 32x32 attribute map
    ld hl, TILEMAP0
    ld bc, 1024
    xor a

.loop
    ld [hli], a
    dec bc

    ld a, b
    or c
    jr z, .done

    xor a
    jr .loop
	
.done
    ; Restore VRAM bank 0
    xor a
    ldh [rVBK], a
    ret
	
SECTION "Counter", WRAM0
wFrameCounter: db

SECTION "InputVariables", WRAM0
wCurKeys: db
wNewKeys: db