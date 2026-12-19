`ifndef UART_DUT_SV
`define UART_DUT_SV

// Simple cross-connect UART DUT for VIP validation (as shown in Slide 296)
module uart_dut (
  input  logic rx_lhs,
  output logic tx_lhs,
  input  logic rx_rhs,
  output logic tx_rhs
);
  assign tx_lhs = rx_rhs;
  assign tx_rhs = rx_lhs;
endmodule : uart_dut

`endif
