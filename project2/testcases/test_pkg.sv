`ifndef GUARD_TEST_PKG__SV
`define GUARD_TEST_PKG__SV

package test_pkg;
  import uvm_pkg::*;
  import uart_pkg::*;
  import env_pkg::*;
  import seq_pkg::*;
  `include "uvm_macros.svh"

  `include "uart_tests.sv"

endpackage : test_pkg

`endif
