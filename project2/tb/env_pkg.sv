`ifndef GUARD_ENV_PKG__SV
`define GUARD_ENV_PKG__SV

package env_pkg;
  import uvm_pkg::*;
  import uart_pkg::*;
  `include "uvm_macros.svh"

  `include "uart_scoreboard.sv"
  `include "uart_env.sv"

endpackage : env_pkg

`endif
