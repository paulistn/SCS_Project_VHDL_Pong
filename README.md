# Pong on FPGA with Pmod OLEDrgb

Two-player Pong written in VHDL for the Nexys A7 (Artix-7) board, displayed on a
Digilent Pmod OLEDrgb (96x64, SSD1331 controller, SPI). Project for Structure of
Computer Systems (SCS).

## How it works

Game logic -> Renderer -> Frame buffer (BRAM) -> Pixel streamer -> SPI controller -> SSD1331

- **Game logic / Mode**: frame loop and game rules (title, serve, play, end).
- **Renderer**: turns ball, paddle and score numbers into pixels in the frame buffer.
- **Frame buffer**: 96x64 pixels, RGB565, in block RAM.
- **Pixel streamer**: sends the frame buffer to the display (in progress).
- **Power sequence initializer**: powers up and configures the display.
- **SPI controller**: sends one byte at a time (SPI mode 3, write only).

## Repository structure

    src/    VHDL design files
    docs/   report (LaTeX) and diagrams
    sim/    testbenches (when added)
    constrs/ Nexys A7 pin constraints (when added)

## Requirements

- Nexys A7 board
- Digilent Pmod OLEDrgb
- Vivado

## Build

1. Create a new Vivado project for the Nexys A7 (Artix-7 FPGA).
2. Add all files from `src/` as design sources, with "Copy sources into project"
   unticked, so Vivado uses the files in this repository.
3. Add the constraints file from `constrs/`, if present.
4. Set the top module, then run synthesis, implementation and generate the bitstream.

## Status

Game logic, renderer, frame buffer, SPI controller and initializer written.
Pixel streamer and board test in progress.

## Authors

Claudia Teodora Chira and Paul Stan
