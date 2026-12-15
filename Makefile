
# ==========================================
# Game Boy Color - Build System
# ==========================================

ASM  := ./rgbasm.exe
LINK := ./rgblink.exe
FIX  := ./rgbfix.exe
GFX  := ./rgbgfx.exe

ROM := Game.gb

ASM_SOURCES := Game.asm \
               scripts/ShadowOam.asm \
               scripts/Object.asm \
               scripts/Update.asm \
               scripts/Map.asm \
               scripts/Mem.asm \
			   scripts/Player.asm \
			   scripts/GameObject.asm \
			   scripts/Sprite.asm \
			   scripts/Renderer.asm \
			   scripts/Enemies/Slime.asm

OBJECTS := $(ASM_SOURCES:.asm=.o)

RESOURCE_DIR := resources
BUILD_DIR    := build/resources

# ==========================================
# Find resources recursively
# ==========================================

PNG_FILES     := $(shell find $(RESOURCE_DIR) -type f -iname '*.png')
TILEMAP_FILES := $(shell find $(RESOURCE_DIR) -type f -iname '*.tilemap')
ATTRMAP_FILES := $(shell find $(RESOURCE_DIR) -type f -iname '*.attrmap')

# ==========================================
# Generate resource paths
# ==========================================

TILE_FILES := $(patsubst $(RESOURCE_DIR)/%.png,$(BUILD_DIR)/%.2bpp,$(PNG_FILES))

COPIED_TILEMAPS := $(patsubst $(RESOURCE_DIR)/%,$(BUILD_DIR)/%,$(TILEMAP_FILES))

COPIED_ATTRMAPS := $(patsubst $(RESOURCE_DIR)/%,$(BUILD_DIR)/%,$(ATTRMAP_FILES))

RESOURCE_FILES := $(TILE_FILES) $(COPIED_TILEMAPS) $(COPIED_ATTRMAPS)

# ==========================================
# Default target
# ==========================================

.PHONY: all clean resources FORCE

all: $(ROM)

# ==========================================
# Resources
# ==========================================

resources: $(RESOURCE_FILES)

# ==========================================
# Player graphics
# ==========================================

$(BUILD_DIR)/Objects/Player/%.2bpp: $(RESOURCE_DIR)/Objects/Player/%.png
	mkdir -p "$(dir $@)"
	$(GFX) -u -A -T -P -O -Z -o "$@" "$<"

# ==========================================
# Enemy graphics
# ==========================================

$(BUILD_DIR)/Objects/Enemies/%.2bpp: $(RESOURCE_DIR)/Objects/Enemies/%.png
	mkdir -p "$(dir $@)"
	$(GFX) -u -A -T -P -O -Z -o "$@" "$<"

# ==========================================
# Map graphics
# ==========================================

$(BUILD_DIR)/Map/%.2bpp: $(RESOURCE_DIR)/Map/%.png
	mkdir -p "$(dir $@)"
	$(GFX) -u -A -T -P -O -o "$@" "$<"
	
$(BUILD_DIR)/Map/%.tilemap: $(RESOURCE_DIR)/Map/%.tilemap
	mkdir -p "$(dir $@)"
	cp "$<" "$@"

$(BUILD_DIR)/Map/%.attrmap: $(RESOURCE_DIR)/Map/%.attrmap
	mkdir -p "$(dir $@)"
	cp "$<" "$@"

# ==========================================
# Assemble
# ==========================================

# Ensure resources exist before assembling.
$(OBJECTS): | resources

%.o: %.asm hardware.inc
	$(ASM) -o "$@" "$<"

# ==========================================
# Link and fix ROM
# ==========================================

$(ROM): $(OBJECTS)
	$(LINK) -p 0xFF -n Game.sym -m Game.map -o "$@" $(OBJECTS)
	$(FIX) -v -p 0xFF -c "$@"

# ==========================================
# Clean
# ==========================================

clean:
	rm -f $(OBJECTS) $(ROM)
	rm -rf build
