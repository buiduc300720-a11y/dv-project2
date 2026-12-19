`ifndef UART_TRANSACTION_SV
`define UART_TRANSACTION_SV

class uart_transaction extends uvm_sequence_item;
  typedef enum bit {
    SEND    = 1'b0,
    RECEIVE = 1'b1
  } direction_e;

  rand bit [8:0]   data;
  rand direction_e direction;

  // Error injection knobs (disabled by default)
  rand bit inject_parity_err;
  rand bit inject_stop_err;

  // Status flags set by monitor
  bit parity_err_detected;
  bit stop_err_detected;

  constraint c_no_err_default {
    soft inject_parity_err == 1'b0;
    soft inject_stop_err   == 1'b0;
  }

  `uvm_object_utils_begin(uart_transaction)
    `uvm_field_int(data, UVM_ALL_ON | UVM_HEX)
    `uvm_field_enum(direction_e, direction, UVM_ALL_ON)
    `uvm_field_int(inject_parity_err, UVM_ALL_ON)
    `uvm_field_int(inject_stop_err, UVM_ALL_ON)
    `uvm_field_int(parity_err_detected, UVM_ALL_ON)
    `uvm_field_int(stop_err_detected, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "uart_transaction");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("dir=%s data=0x%0h (parity_err=%0b stop_err=%0b)",
                     direction.name(), data, parity_err_detected, stop_err_detected);
  endfunction

endclass : uart_transaction

`endif
