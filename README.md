# MMX Arithmetic Unit (VHDL)

A purely structural, combinational implementation of a subset of the Intel MMX packed-integer
instructions on 64-bit operands, built for Vivado. No `+`, `-` or `*` operators are used: everything
is made of full adders, ripple-carry adders and a Baugh-Wooley signed multiplier.

| OP | Instruction | Operation |
|---|---|---|
| 000 | PADDB | 8 x 8-bit addition, wrap-around |
| 001 | PADDUSB | 8 x 8-bit addition, unsigned saturation |
| 010 | PSUBB | 8 x 8-bit subtraction, wrap-around |
| 011 | PSUBUSB | 8 x 8-bit subtraction, unsigned saturation |
| 100 | PMULLW | 4 x 16-bit signed multiplication, low 16 bits of each product |
| 101 | PMADDWD | 4 signed 16 x 16 products, adjacent pairs summed into 2 x 32 bits |
| 110, 111 | - | result is 0 |

## Architecture
![Top-level block diagram](docs/images/block-diagram.png)

| One byte lane (add / subtract with saturation) | Packed word multiplier unit |
|---|---|
| ![Byte lane](docs/images/byte-lane.png) | ![Word unit](docs/images/word-unit.png) |

Diagrams from the [design documentation](docs/MMX_Documentation.pdf).

## Structure
`MMX_UNIT.srcs/sources_1/new/`
- `full_adder.vhd`, `ripple_adder.vhd` (generic width N)
- `byte_lane.vhd`: one 8-bit lane with add/subtract and saturation logic
- `packed_byte_unit.vhd`: 8 byte lanes (PADDB, PADDUSB, PSUBB, PSUBUSB)
- `signed_mult16.vhd`: Baugh-Wooley 16 x 16 signed multiplier
- `packed_word_unit.vhd`: 4 multipliers shared by PMULLW and PMADDWD
- `mmx_unit.vhd`: top level, selects the byte or word result

## Testing
`MMX_UNIT.srcs/sim_1/new/`
- `tb_mmx_unit.vhd`: the 14 directed test vectors from the documentation (all pass)
- `tb_random.vhd`: 400 random vectors checked against a behavioural reference model (all pass)

![Simulation results](docs/images/simulation.png)

Open `MMX_UNIT.xpr` in Vivado and run a behavioural simulation with either testbench as top.

The full design documentation is in [`docs/MMX_Documentation.pdf`](docs/MMX_Documentation.pdf).
