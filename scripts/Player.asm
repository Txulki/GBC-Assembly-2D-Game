; Player.asm

INCLUDE "hardware.inc"

SECTION "PlayerVariables", WRAM0
	wPlayerObjectId:: db
	
SECTION "PlayerGraphics", ROM0
	
PlayerAssets::
	incbin "build/resources/Objects/Player/CharacterSamples.2bpp"
PlayerAssetsEnd::
