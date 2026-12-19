`ifndef GUARD_SEQ_PKG__SV
`define GUARD_SEQ_PKG__SV

package seq_pkg;
  import uvm_pkg::*;
  import uart_pkg::*;
  `include "uvm_macros.svh"

  `include "uart_sequences.sv"

endpackage : seq_pkg

`endif
