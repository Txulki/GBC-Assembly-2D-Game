; Renderer.asm

INCLUDE "hardware.inc"

SECTION "Renderer", ROM0
;Renders every active GameObject
RenderGameObjects::

;First we will clear the Shadow OAM
call ClearShadowOAM

