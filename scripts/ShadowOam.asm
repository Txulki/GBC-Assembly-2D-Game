; ShadowOam.asm

INCLUDE "hardware.inc" 

SECTION "OAM Vars",WRAM0[$C100]

player:: DS 4*1

SECTION "OAM DMA routine", ROM0

ClearShadowOAM::
    ld hl, wShadowOAM
    ld b, 40 * 4
    xor a

.loop
    ld [hli], a
    dec b
    jr nz, .loop
    ret
	
CopyDMARoutine::
	ld  hl, DMARoutine
	ld  b, DMARoutineEnd - DMARoutine ; Number of bytes to copy
	ld  c, LOW(hOAMDMA) ; Low byte of the destination address
  
.copy
	ld  a, [hli]
	ldh [c], a
	inc c
	dec b
	jr  nz, .copy
	ret

DMARoutine:
	ldh [rDMA], a
  
	ld  a, 40
.wait
	dec a
	jr  nz, .wait
	ret
DMARoutineEnd:

SECTION "Shadow OAM", WRAM0, ALIGN[8]
wShadowOAM::
	DS 40 * 4 ;160 bytes por 40 sprites
	
SECTION "OAM DMA", HRAM

hOAMDMA::
	ds DMARoutineEnd - DMARoutine ; Reserve space to copy the routine to