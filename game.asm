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
	
	; Load the color palettes
	call SetupBgPalettes
	call SetupObjPalettes
	
	call ClearBGAttributes
	
	;Clear the OAM
	call ClearOam
	call ClearObjectUsageArray
	call ClearShadowOAM
	
	;Create player
	call BookOamSlot ;a = index, hl = mem
	ld b, 60 
	ld c, 100
	ld d, 0
	call NewObject 
	
	; Copy tiles to VRAM
	ld de, TileData		
	ld hl, STARTOF(VRAM) + $1000	;Load the destination address in VRAM 
	ld bc, TileData.end - TileData 	;Load number of bytes to copy (2*16)
	
	call MemCopy ;@params de: Source, hl: Destination, bc: Length

	call SetScroll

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
	
	;Move DMA subroutine to HRAM
	call CopyDMARoutine

LoopForever:
	halt
	jr LoopForever