// Copyright 2026 Maktab-e-Digital Systems Lahore.
// SPDX-License-Identifier: Apache-2.0

module tb_meds_s1_sync;

  logic clk_i = 1'b0;
  logic rst_ni = 1'b0;
  logic async_bit;
  logic sync_bit;
  logic [7:0] async_byte;
  logic [7:0] sync_byte;

  int unsigned checks = 0;

  always #5 clk_i <= ~clk_i;

  meds_s1_sync #(
    .WIDTH(1)
  ) u_bit_sync (
    .clk_i,
    .rst_ni,
    .async_i(async_bit),
    .sync_o(sync_bit)
  );

  meds_s1_sync #(
    .WIDTH(8)
  ) u_byte_sync (
    .clk_i,
    .rst_ni,
    .async_i(async_byte),
    .sync_o(sync_byte)
  );

  task automatic check(
    input string name,
    input logic [8:0] got,
    input logic [8:0] expected
  );
    checks++;
    if (got !== expected)
      $fatal(1, "%s: got=%h expected=%h", name, got, expected);
  endtask

  initial begin
    async_bit = 1'b0;
    async_byte = '0;

    #1;
    check("reset asserted", {sync_bit, sync_byte}, '0);

    @(negedge clk_i);
    rst_ni = 1'b1;
    async_bit = 1'b1;
    async_byte = 8'ha5;

    @(posedge clk_i);
    #1;
    check("first stage only", {sync_bit, sync_byte}, '0);

    @(posedge clk_i);
    #1;
    check("second stage output", {sync_bit, sync_byte}, 9'h1a5);

    @(negedge clk_i);
    rst_ni = 1'b0;
    #1;
    check("asynchronous reset", {sync_bit, sync_byte}, '0);

    checks++;
    $display("=== PASS : %0d checks ===", checks);
    $finish;
  end

  initial begin
    repeat (100) @(posedge clk_i);
    $fatal(1, "synchronizer test timeout");
  end

endmodule
