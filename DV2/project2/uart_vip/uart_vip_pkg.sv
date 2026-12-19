`ifndef UART_VIP_PKG_SV
`define UART_VIP_PKG_SV

package uart_vip_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "uart_configuration.sv"
  `include "uart_transaction.sv"
  `include "uart_sequencer.sv"
  `include "uart_driver.sv"
  `include "uart_monitor.sv"
  `include "uart_agent.sv"

endpackage : uart_vip_pkg

`endif
