; Map.asm

INCLUDE "hardware.inc"

SECTION "MapLoading", ROM0

LoadTilemap::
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
	ret

SetScroll::
    ld a, 0             ; Load zero into the register A
    ldh [rSCX], a       ; Set the background scroll registers to show the top-left
    ldh [rSCY], a       ;  corner of the background in the top-left corner of the screen
	ret
	
;Obtains the tile index of the tile on the desired position.
; @param b: X point in pixels
; @param c: Y point in pixels
; @returns hl: Tilemap memory address
; @destroys a, hl, de 
Map_GetTileAddrFromPos::
	;Get Y tile: /8 and multiply * 32
	ld a, c 
	and %11111000
	ld l, a 
	ld h, 0
	add hl, hl 
	add hl, hl
	
	;Get X tile: /8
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
	
SECTION "ColorPalettes", ROM0
SetupBgPalettes::
    ;Select background palette 0
    ld a, $80
    ldh [rBCPS], a

    ;Color 3: Rosa pastel (#FF9587)
    ld a, $5F
    ldh [rBCPD], a
    ld a, $44
    ldh [rBCPD], a
	
    ;Color 0: Miel dorada (#FFC247)
    ld a, $1F
    ldh [rBCPD], a
    ld a, $23
    ldh [rBCPD], a

	;Color 1: Ámbar tostado (#C98235)
    ld a, $19
    ldh [rBCPD], a
    ld a, $1A
    ldh [rBCPD], a
	
    ;Color 2: Marfil mallorn (#FFF4D6)
    ld a, $DF
    ldh [rBCPD], a
    ld a, $6B
    ldh [rBCPD], a
	ret
	
SetupObjPalettes::
    ;Select object palette 0
    ld a, $80
    ldh [rOCPS], a

    ;Color 0: Transparent (palette index 0)
    ld a, $00
    ldh [rOCPD], a
    ld a, $00
    ldh [rOCPD], a

    ;Color 1: Ámbar tostado (#C98235)
    ld a, $19
    ldh [rOCPD], a
    ld a, $1A
    ldh [rOCPD], a

    ;Color 2: Marfil mallorn (#FFF4D6)
    ld a, $DF
    ldh [rOCPD], a
    ld a, $6B
    ldh [rOCPD], a

    ;Color 3: Rosa pastel (#FF9587)
    ld a, $5F
    ldh [rOCPD], a
    ld a, $44
    ldh [rOCPD], a
    ret
	
ClearBGAttributes::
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
	
SECTION "MapGraphics", ROM0

;Definition of the tile
TileData::
	incbin "build/resources/ForestGBC.2bpp"
.end::

TilemapData::
	incbin "build/resources/Forest01.tilemap"
TilemapDataEnd::



