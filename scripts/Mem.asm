; Mem.asm

SECTION "MemoryManagement", ROM0

INCLUDE "hardware.inc"
;Copy bytes from one area to another.
; @param de: Source
; @param hl: Destination
; @param bc: Length
MemCopy::
	ld a, [de] 	;Load de into a 
	ld [hli], a	;Load a into hl and increase the destination position
	inc de		;We will also write the next source position
	dec bc		;bc is the length => we compare the length
	ld a, b
	or a, c 
	jp nz, MemCopy ;If we didnt finish redo
	ret	;Go back



