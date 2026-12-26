# Sync FIFO (Verilog)

Depth-8, 8-bit synchronous FIFO using the **wrap-bit pointer trick** to
distinguish full from empty. Simulated & waveform-verified on EDA Playground.

## The full-vs-empty trick
| Condition | Logic |
|-----------|-------|
| `empty` | `wr_ptr == rd_ptr` (all bits incl. wrap flag) |
| `full`  | `wr_ptr[3] != rd_ptr[3]` AND `wr_ptr[2:0] == rd_ptr[2:0]` |

## Waveform Verification
TB writes 0..7, asserts `full`, then reads back 0..7.
![FIFO waveform](fifo_waveform.png)

## How to run
```bash
iverilog -o sim sync_fifo.v && vvp sim && gtkwave fifo.vcd
