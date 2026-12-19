`ifndef UART_TB_PKG_SV
`define UART_TB_PKG_SV

package uart_tb_pkg;
  import uvm_pkg::*;
  import uart_vip_pkg::*;
  `include "uvm_macros.svh"

  `include "uart_scoreboard.sv"
  `include "uart_env.sv"
  `include "uart_sequences.sv"
  `include "uart_tests.sv"

endpackage : uart_tb_pkg

`endif
