# Synchronous-FIFO

# Synchronous FIFO (Verilog RTL)

A synthesizable single-clock (synchronous) FIFO (`fifo`) written in Verilog. It buffers 8-bit data words in a 16-deep memory array using separate write/read pointers, with `full` and `empty` status flags generated from pointer comparison. Includes a testbench that fills the FIFO, then drains it, and a simulation waveform confirming correct write/read behavior.

## Features

- Single clock domain (write and read share the same `clk`)
- 16-word deep, 8-bit wide memory (`mem[15:0]`)
- Independent write-enable / read-enable control (`wr_en`, `rd_en`)
- Pointer-based `full` / `empty` flag generation (MSB-extended pointers, no explicit counter)
- Synchronous active-high reset
- Write and read protected against overflow/underflow (`wr_en && !full`, `rd_en && !empty`)

## Module Interface

```verilog
module fifo (
    input             clk,
    input             rst,
    input             wr_en,
    input             rd_en,
    input      [7:0]  data_in,
    output reg [7:0]  data_out,
    output            full,
    output            empty
);
```

| Port       | Direction | Width | Description                              |
|------------|-----------|-------|-------------------------------------------|
| `clk`      | input     | 1     | System clock (shared by write and read)   |
| `rst`      | input     | 1     | Synchronous, active-high reset            |
| `wr_en`    | input     | 1     | Write enable                              |
| `rd_en`    | input     | 1     | Read enable                               |
| `data_in`  | input     | 8     | Data to write into the FIFO               |
| `data_out` | output    | 8     | Data read from the FIFO, registered       |
| `full`     | output    | 1     | High when the FIFO cannot accept a write  |
| `empty`    | output    | 1     | High when the FIFO has no data to read    |

## Internal Structure

- `mem[15:0]` — 16-entry × 8-bit register array used as the FIFO storage
- `w_ptr`, `r_ptr` — 5-bit write and read pointers (one extra bit beyond the 4 bits needed to index 16 locations)

### Write Logic
On each clock edge, if `wr_en` is asserted and the FIFO is not `full`, `data_in` is written to `mem[w_ptr[3:0]]` and `w_ptr` is incremented.

### Read Logic
On each clock edge, if `rd_en` is asserted and the FIFO is not `empty`, `mem[r_ptr[3:0]]` is registered onto `data_out` and `r_ptr` is incremented.

### Full / Empty Detection
The extra (5th) pointer bit is used to distinguish a completely full FIFO from a completely empty one, even though both cases have the same lower 4 address bits:

```verilog
assign full  = (w_ptr == {~r_ptr[4], r_ptr[3:0]});
assign empty = (w_ptr == r_ptr);
```

- `empty` is true when the write and read pointers are exactly equal (no unread data).
- `full` is true when the pointers' lower 4 bits match but the MSBs differ — meaning the write pointer has wrapped exactly one full lap ahead of the read pointer.

## Project Structure

```
syn-fifo-project/
├── syn_fifo.v          # Synchronous FIFO RTL module
├── syn_fifo_tb.v       # Testbench (fill then drain)
└── README.md
```

## Simulation

The testbench (`fifo_tb`) instantiates `fifo` as `uut`, generates a 10 ns half-period clock (100 MHz), and exercises the FIFO in two phases:

```verilog
// after reset is released...
wr_en = 1;
repeat (10) begin
    #10 data_in = data_in + 1;   // write 10 incrementing bytes
end
wr_en = 0;

#20;
rd_en = 1;                       // read the data back out
#100;
rd_en = 0;
```

### Running the Simulation

Using Icarus Verilog and GTKWave (or an equivalent simulator such as Vivado/ModelSim):

```bash
iverilog -o FIFO syn_fifo.v syn_fifo_tb.v
vvp FIFO
gtkwave dump.vcd
```

### Waveform Verification

The simulation waveform confirms:
- `empty` starts high and drops as soon as the first write occurs
- With `wr_en` asserted, `data_in` increments `00 → 0A` and each value is captured into the FIFO on successive clocks
- After writes stop, `rd_en` is asserted and `data_out` correctly streams the previously written sequence back out (`01, 02, 03, 04, 05, ...`) in the same order it was written (FIFO ordering), one word per clock

## Notes / Possible Extensions

- This is a **synchronous** FIFO: both read and write use the same clock. For crossing clock domains, a dual-clock (asynchronous) FIFO with Gray-coded pointers and synchronizers would be required instead.
- No simultaneous read+write edge-case arbitration beyond the independent `full`/`empty` gating already shown — simultaneous read and write when neither full nor empty simply performs both operations in the same cycle.
- Could be extended with:
  - A programmable almost-full / almost-empty threshold
  - A parameterizable depth/width (`DEPTH`, `WIDTH` parameters instead of hardcoded 16×8)
  - Conversion to an asynchronous/dual-clock FIFO for CDC use cases

## License

This project is licensed under the MIT License.
