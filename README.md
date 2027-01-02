# Pong on FPGA with a Pmod OLEDrgb

Two-player Pong written in VHDL for the Digilent Nexys A7 (Artix-7) board. The
game is shown on a Digilent Pmod OLEDrgb (96x64 pixels, 16-bit colour, SSD1331
controller) that is driven over SPI. Project for *Structure of Computer Systems*
(SCS).

## Features

- Complete game implemented in programmable logic: title screen, serve pause,
  play, scoring and end screen. The first player to reach 3 points wins.
- Custom graphics pipeline: a renderer draws the game into a frame buffer in
  block RAM, and a pixel streamer sends it to the display.
- Display power-up and shutdown sequence, including the SSD1331 initialization
  commands, handled in hardware.
- Synchronized and debounced inputs.

## How to play

1. Turn the power switch on. The display is powered up and configured, which
   takes a moment, and then the title screen appears.
2. Press the centre button (BTNC) to start. After a short serve pause the ball
   starts moving.
3. Move the paddles and keep the ball in play. A player scores when the ball
   passes the opponent's paddle.
4. At 3 points the end screen is shown (green if the left player won, blue if
   the right player won). Press BTNC to return to the title screen.

| Input | Action |
|---|---|
| Power switch | On: power up and configure the display. Off: safe power-down |
| CPU RESET | Reset the whole design (active low button) |
| BTNC | Start the game, and restart after the end screen |
| BTNU / BTNL | Left paddle up / down |
| BTNR / BTND | Right paddle up / down |

Scores are shown as small yellow squares at the top of the screen, one per
point (up to 3 per player).

## Hardware

- Digilent Nexys A7 (AMD Artix-7 FPGA), 100 MHz system clock
- Digilent Pmod OLEDrgb (96x64, SSD1331)
- Vivado for synthesis, implementation and programming

## Design overview

```text
Buttons / switch --> InputCond (synchronizer + debouncer)
                          |
                          v
                      GameTop (GameLogic + Mode)
                          |   render_start, scene, ball / paddle / score values
                          v
                       Renderer --> FrameBuffer (96x64 x 16 bit, block RAM)
                                         |
                                         v
                                   PixelStreamer --+
                                                   +--> MUX --> SPIController --> Pmod OLEDrgb
         PowerSequenceInitializer (+ Timer) -------+
         (also drives PMODEN, RES, VCCEN)
```

| Module | Role |
|---|---|
| `TopModule` | Connects all blocks, inverts the active-low reset, and contains the MUX that gives the SPI controller to the initializer first and to the pixel streamer once `init_done = 1` |
| `InputCond` | Two-flip-flop synchronizer and debouncer for every button and the power switch |
| `GameTop` | Groups `GameLogic` and `Mode` |
| `GameLogic` | Frame loop FSM: `INIT`, `DRAW`, `WAIT_RENDER`, `WAIT_FRAME`, `UPDATES` |
| `Mode` | Game modes and rules: `TITLE`, `SERVE`, `PLAY`, `MISS`, `GAME_END`. Holds the ball, paddle and score registers |
| `Renderer` | Visits every pixel once per frame and writes its colour into the frame buffer |
| `FrameBuffer` | 6144 x 16-bit RAM (RGB565) with one write port and one read port |
| `PixelStreamer` | Sends the window commands and then all pixels of the frame to the display |
| `PowerSequenceInitializer` | Display power-up and power-down sequence, including the initialization command table (ROM) |
| `Timer` | Delay counter used by the initializer |
| `SPIController` | Sends one byte per request, MSB first, SPI mode 3 (write only) |

### The frame loop

The speed of the game is tied to the speed of the display:

1. The pixel streamer finishes sending a frame and pulses `frame_done`.
2. The game advances one step (`UPDATES`): paddles and ball move, collisions and
   scoring are evaluated.
3. `GameLogic` pulses `render_start`, and the renderer redraws the frame buffer.
4. The renderer pulses `render_done`, and the streamer sends the new frame.

Because the streamer only starts a frame after `render_done`, it never reads the
frame buffer while it is being written.

### Display interface

- SPI mode 3 (CPOL = 1, CPHA = 1), write only: the Pmod has no data line back to
  the FPGA.
- Lines: CS, SCK, COPI (labelled MOSI in the Digilent manual), plus a Data/Command
  (D/C) pin that tells the SSD1331 whether a byte is a command or pixel data.
- Power control pins: `PMODEN`, `VCCEN` and the display reset `RES`, driven by the
  initializer in the order required by the manual.
- Each pixel is 16 bits (RGB565) and is sent as two bytes, high byte first.
- The SCK frequency is set by the constant `half_div` in `SPIController.vhd`:
  `SCK = 100 MHz / (2 * half_div)`. The default of 50 gives 1 MHz, which is
  convenient for bring-up. Check the SSD1331 datasheet for the maximum frequency
  before increasing it. The SPI speed limits the frame rate.

### Game geometry

| Object | Size |
|---|---|
| Screen | 96 x 64 pixels |
| Paddle | 2 x 12 pixels |
| Ball | 2 x 2 pixels |

(0, 0) is the top-left pixel of the game screen, x grows to the right and y grows
downward.

## Repository structure

```text
src/      VHDL design files
docs/     report (LaTeX), block diagrams and state diagrams
sim/      testbenches (when added)
constrs/  Nexys A7 pin constraints (when added)
```

## Building

1. Create a new Vivado project and select the FPGA part that matches your board
   (Nexys A7-50T or A7-100T).
2. Add all files from `src/` as design sources, with "Copy sources into project"
   unticked, so that Vivado uses the files in this repository.
3. Add the constraints file from `constrs/` as a constraints source.
4. Set `TopModule` as the top module.
5. Run synthesis, implementation and generate the bitstream, then program the
   board.

## References

- [Nexys A7 Reference Manual](https://digilent.com/reference/_media/reference/programmable-logic/nexys-a7/nexys-a7_rm.pdf)
- [Pmod OLEDrgb Reference Manual](https://digilent.com/reference/pmod/pmodoledrgb/reference-manual)
- [SSD1331 datasheet](https://cdn-shop.adafruit.com/datasheets/SSD1331_1.2.pdf)
- [Digilent Pmod interface specification](https://digilent.com/reference/pmod/specification)

## Authors

Claudia Teodora Chira and Paul Stan
