// Copyright 2026 Maktab-e-Digital Systems Lahore.
// SPDX-License-Identifier: Apache-2.0
// [WIP -- M-03]
// GPIO integration wrapper using the shared T-05 register adapter.
// Contract: docs/modules/meds_s1_gpio.md

module meds_s1_gpio
  import meds_s1_lite_pkg::*;
#(
  parameter int unsigned ADDR_W = 12
) (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  lite_req_t  lite_req_i,
  output lite_rsp_t  lite_rsp_o,
  input  logic [7:0] gpio_i,
  output logic [7:0] gpio_o,
  output logic [7:0] gpio_oe_o,
  output logic [7:0] gpio_irq_o
);

  lite_reg_req_t reg_req;
  lite_reg_rsp_t reg_rsp;
  logic [31:0] reg_rdata;
  logic reg_err;

  meds_s1_lite_regif #(
    .ADDR_W(ADDR_W),
    .REG_DW(32)
  ) u_regif (
    .clk_i,
    .rst_ni,
    .lite_req_i,
    .lite_rsp_o,

    .reg_req_o(reg_req),
    .reg_rsp_i(reg_rsp)
  );

  assign reg_rsp.rdata = {{(LITE_DW - 32){1'b0}}, reg_rdata};
  assign reg_rsp.err   = reg_err;

  meds_s1_gpio_core #(
    .ADDR_W(ADDR_W)
  ) u_core (
    .clk_i,
    .rst_ni,

    .reg_addr_i(reg_req.addr[ADDR_W-1:0]),
    .reg_we_i(reg_req.we),
    .reg_wdata_i(reg_req.wdata[31:0]),
    .reg_wstrb_i(reg_req.wstrb[3:0]),
    .reg_rdata_o(reg_rdata),
    .reg_err_o(reg_err),

    .gpio_i,
    .gpio_o,
    .gpio_oe_o,
    .gpio_irq_o
  );

  // GPIO reads have no side effects.
  logic unused_ok;
  assign unused_ok = reg_req.re;

endmodule
