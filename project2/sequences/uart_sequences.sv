`ifndef UART_SEQUENCES_SV
`define UART_SEQUENCES_SV

class uart_base_sequence extends uvm_sequence #(uart_transaction);
  `uvm_object_utils(uart_base_sequence)

  rand int unsigned num_items = 5;

  function new(string name = "uart_base_sequence");
    super.new(name);
  endfunction

  task body();
    uart_transaction req;
    repeat (num_items) begin
      req = uart_transaction::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { direction == uart_transaction::SEND; }) begin
        `uvm_fatal(get_type_name(), "Randomization failed")
      end
      finish_item(req);
    end
  endtask

endclass : uart_base_sequence

class uart_directed_sequence extends uvm_sequence #(uart_transaction);
  `uvm_object_utils(uart_directed_sequence)

  bit [8:0] data_val = 9'h055;

  function new(string name = "uart_directed_sequence");
    super.new(name);
  endfunction

  task body();
    uart_transaction req;
    req = uart_transaction::type_id::create("req");
    start_item(req);
    req.direction         = uart_transaction::SEND;
    req.data              = data_val;
    req.inject_parity_err = 1'b0;
    req.inject_stop_err   = 1'b0;
    finish_item(req);
  endtask

endclass : uart_directed_sequence

class uart_error_inject_sequence extends uvm_sequence #(uart_transaction);
  `uvm_object_utils(uart_error_inject_sequence)

  bit parity_err = 1'b0;
  bit stop_err   = 1'b0;

  function new(string name = "uart_error_inject_sequence");
    super.new(name);
  endfunction

  task body();
    uart_transaction req;
    req = uart_transaction::type_id::create("req");
    start_item(req);
    if (!req.randomize() with {
      direction         == uart_transaction::SEND;
      inject_parity_err == local::parity_err;
      inject_stop_err   == local::stop_err;
    }) begin
      `uvm_fatal(get_type_name(), "Randomization failed")
    end
    finish_item(req);
  endtask

endclass : uart_error_inject_sequence

`endif
