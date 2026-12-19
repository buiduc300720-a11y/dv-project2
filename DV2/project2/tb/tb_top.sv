`timescale 1ns/1ps

module tb_top;
  import uvm_pkg::*;
  import uart_vip_pkg::*;
  import uart_tb_pkg::*;

  uart_if lhs_if();
  uart_if rhs_if();

  uart_dut dut (
    .rx_lhs (lhs_if.tx),
    .tx_lhs (lhs_if.rx),
    .rx_rhs (rhs_if.tx),
    .tx_rhs (rhs_if.rx)
  );

  initial begin
    uvm_config_db #(virtual uart_if)::set(null, "uvm_test_top.env.uart_lhs_agent*", "vif", lhs_if);
    uvm_config_db #(virtual uart_if)::set(null, "uvm_test_top.env.uart_rhs_agent*", "vif", rhs_if);
    run_test("uart_full_duplex_test");
  end

endmodule : tb_top
