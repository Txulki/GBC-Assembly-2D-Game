# Small forest GBC Assembly Prototype 

A small 2D prototype for the Game Boy Color, written in assembly using [RGBDS](https://rgbds.gbdev.io/). 
I wanted to code something for the GBC, and this is my attempt at it.

## Showcase

![SampleScreenshot](showcase/preview.png)

## About

Right now the prototype has no gameplay, but features movement of the player and basic collision with the tiles.
There is a render loop and a reusable GameObject and Sprite structure. Therefore, creating new objects is pretty easy.

## Project Structure

- `game.asm` – Main game source code
- `hardware.inc` – Constants for the hardware from RGBDS. They are the standard to use.  
- `Makefile` – Build configuration
- `resources/` – Graphics and other game assets. Divided in map and object folders so rgbgfx can turn
  them into 2bpp format by rows in the case of the tileset and in columns in the case of objects.
- `scripts/` – All scripts apart from the main. 

## Requirements

- [RGBDS](https://rgbds.gbdev.io/install) (assembler/linker toolchain)
- `make`
- A Game Boy Color emulator. I am using [Emulicious](https://emulicious.net/), but it should work in other emulators too.
  Disclaimer: This was not tested on real hardware, so be responsible if you run it on a GBC.

## Build

Clone the repository and run `make` in the project folder
This produces a ROM file you can open in your emulator.

## Controls

| Button | Action |
| ------ | ------ |
| [D-Pad] | [Move] |

## Feedback appreciated

Since I am still learning how to make this work I appreciate any feedback or tips. Especially regarding coding efficiently in Assembly.

## Credits

- [RGBDS](https://rgbds.gbdev.io/)
- [Earth GB Palette](https://lospec.com/palette-list/earth-gb)
- [hardware.inc](https://github.com/gbdev/hardware.inc)
