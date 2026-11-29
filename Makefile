# ==========================================
# Game Boy Color - Build System
# ==========================================

ASM  := ./rgbasm.exe
LINK := ./rgblink.exe
FIX  := ./rgbfix.exe
GFX  := ./rgbgfx.exe

ROM    := Game.gb

ASM_SOURCES := Game.asm \
               scripts/ShadowOam.asm \
			   scripts/Object.asm \
			   scripts/Update.asm \
			   scripts/Map.asm \
			   scripts/Mem.asm
			   
OBJECTS := $(ASM_SOURCES:.asm=.o)

RESOURCE_DIR := resources
BUILD_DIR    := build/resources

# Find resources recursively
PNG_FILES     := $(shell find $(RESOURCE_DIR) -type f -iname '*.png')
TILEMAP_FILES := $(shell find $(RESOURCE_DIR) -type f -iname '*.tilemap')
ATTRMAP_FILES := $(shell find $(RESOURCE_DIR) -type f -iname '*.attrmap')

# Generate corresponding .2bpp files
TILE_FILES := $(patsubst $(RESOURCE_DIR)/%.png,$(BUILD_DIR)/%.2bpp,$(PNG_FILES))

# Copy existing tilemap and attrmap files
COPIED_TILEMAPS := $(patsubst $(RESOURCE_DIR)/%,$(BUILD_DIR)/%,$(TILEMAP_FILES))
COPIED_ATTRMAPS := $(patsubst $(RESOURCE_DIR)/%,$(BUILD_DIR)/%,$(ATTRMAP_FILES))

RESOURCE_FILES := $(TILE_FILES) $(COPIED_TILEMAPS) $(COPIED_ATTRMAPS)

# ==========================================
# Default target
# ==========================================

.PHONY: all clean resources

all: $(ROM)

# ==========================================
# Convert PNG resources using RGBGFX
# ==========================================

resources: $(RESOURCE_FILES)

$(BUILD_DIR)/%.2bpp: $(RESOURCE_DIR)/%.png
	mkdir -p "$(dir $@)"
	$(GFX) -u -A -T -P -O -o "$@" "$<"

# ==========================================
# Copy existing resources
# ==========================================

$(BUILD_DIR)/%.tilemap: $(RESOURCE_DIR)/%.tilemap
	mkdir -p "$(dir $@)"
	cp "$<" "$@"

$(BUILD_DIR)/%.attrmap: $(RESOURCE_DIR)/%.attrmap
	mkdir -p "$(dir $@)"
	cp "$<" "$@"

# ==========================================
# Assemble
# ==========================================

%.o: %.asm hardware.inc
	$(ASM) -o $@ $<

# ==========================================
# Link and fix ROM
# ==========================================

$(ROM): $(OBJECTS)
	$(LINK) -o $@ $(OBJECTS)
	$(FIX) -v -p 0xFF -c $@

# ==========================================
# Clean
# ==========================================

clean:
	rm -rf $(OBJECT) $(ROM) build