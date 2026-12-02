# meds_s1_gpio_core

## Status
WIP — M-03. Direct-core verification passed 21 checks. AXI integration
and M-03 requirement confirmation remain outstanding.

## Purpose
Implements eight GPIO pins, per-pin direction and output storage,
synchronized input sampling, both-edge detection and sticky per-pin
interrupt status. It contains no AXI handshake implementation.

## GPIO pin interface
`gpio_i[7:0]` carries the sampled pad values into the core. `gpio_o[7:0]`
is the output latch, and `gpio_oe_o[7:0]` is the output enable derived from
the direction register (one means output). The core contains no tri-state
drivers; board-level logic connects these signals to the physical pads.

## Input synchronization
`gpio_i[7:0]` passes through the shared `meds_s1_sync` primitive with
`WIDTH=8` before it is read or used for edge detection. The synchronizer
reduces metastability propagation risk for independent input bits; it
does not debounce them or guarantee coherent capture of the whole byte.

## Register interface
reg_addr_i is an aligned byte offset. reg_we_i enables a write.
reg_wdata_i contains 32-bit register data and reg_wstrb_i selects bytes.
reg_rdata_o and reg_err_o are combinational.

| Offset | Read | Write |
|---|---|---|
| 0x00 | Direction | Direction bits 7:0 |
| 0x04 | Synchronized inputs | Output bits 7:0 |
| 0x08 | Pending interrupts | Write-one-to-clear bits 7:0 |

Only byte strobe zero affects these eight-bit fields; upper write data
bits and byte strobes are reserved and ignored. Unmapped offsets return
zero data and assert reg_err_o. Address decoding uses the full
reg_addr_i byte offset.

## Interrupts
Both synchronized edge polarities set pending bits. A new event wins
over simultaneous clearing. Output-pin transitions can also generate
events, preserving the existing implementation. There is no interrupt
enable register, polarity selection or debounce.

Writing a one to a bit of the 0x08 register clears that pending bit;
writing zero leaves it unchanged unless a new edge event occurs.

## Verification
Testbench: verif/unit/tb_meds_s1_gpio_core.sv.

The testbench covers reset,
direction and output register writes, byte strobes, synchronized
input sampling, rising and falling edge detection, selective
write-one-to-clear interrupt handling, simultaneous edge/clear
priority, and invalid register addresses.

Verification covers the core register interface and GPIO behavior.
It does not verify AXI, PLIC or software integration.
The testbench models the external pad and checks the separate input, output
and output-enable signals; it does not instantiate a board I/O buffer.