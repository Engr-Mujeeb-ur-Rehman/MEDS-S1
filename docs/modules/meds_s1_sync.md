# meds_s1_sync

## Status
WIP — M-03. The synchronizer is unit-tested for single-bit and
eight-bit widths. Dedicated CDC review and physical implementation
checks remain outstanding.

## Purpose
Provides a two-stage synchronizer for independent asynchronous input
signals. It is a protocol- and peripheral-independent primitive in
`rtl/common/`, intended for reuse by modules that need to bring
independent signals into a local clock domain.

## Interface
`clk_i` is the destination clock, `rst_ni` is an active-low asynchronous
reset, `async_i[WIDTH-1:0]` carries the asynchronous inputs, and
`sync_o[WIDTH-1:0]` is the synchronized output. `WIDTH` is a positive
integer and defaults to one. Reset assertion clears both stages to zero;
reset deassertion must be synchronized by the system reset controller.

## Behaviour
Each bit passes through two registers clocked by `clk_i`. The output is
the second stage and reflects a stable input after two active clock
edges. Both stages carry the `ASYNC_REG` implementation attribute.

## Limitations
This module does not debounce signals and does not guarantee coherent
capture of a related multi-bit value. Use it for independent bits, not
for an encoded bus, pulse transfer, or handshake crossing. Correct
metastability reliability also depends on implementation constraints
and CDC review; simulation cannot prove it.

## Verification
The standalone testbench `verif/unit/tb_meds_s1_sync.sv` checks reset
and two-stage sampling for one-bit and eight-bit instances. The GPIO
core also exercises the eight-bit instance as part of its integration
test. Dedicated CDC review and implementation checks remain pending.
