`ifndef UART_CONFIGURATION_SV
`define UART_CONFIGURATION_SV

class uart_configuration extends uvm_object;
  typedef enum bit [1:0] {
    NO_PARITY   = 2'b00,
    EVEN_PARITY = 2'b01,
    ODD_PARITY  = 2'b10
  } parity_mode_e;

  rand parity_mode_e parity_mode;
  rand int unsigned  data_width;
  rand int unsigned  num_of_stop_bit;
  rand int unsigned  baud_rate;

  uvm_active_passive_enum is_active = UVM_ACTIVE;
  bit has_error_check = 1'b1;

  constraint c_default_cfg {
    soft data_width inside {[5:9]};
    soft num_of_stop_bit inside {1, 2};
    soft baud_rate inside {9600, 19200, 38400, 57600, 115200};
    soft parity_mode inside {NO_PARITY, EVEN_PARITY, ODD_PARITY};
  }

  `uvm_object_utils_begin(uart_configuration)
    `uvm_field_enum(parity_mode_e, parity_mode, UVM_ALL_ON)
    `uvm_field_int(data_width, UVM_ALL_ON | UVM_DEC)
    `uvm_field_int(num_of_stop_bit, UVM_ALL_ON | UVM_DEC)
    `uvm_field_int(baud_rate, UVM_ALL_ON | UVM_DEC)
    `uvm_field_enum(uvm_active_passive_enum, is_active, UVM_ALL_ON)
    `uvm_field_int(has_error_check, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "uart_configuration");
    super.new(name);
    parity_mode     = NO_PARITY;
    data_width      = 8;
    num_of_stop_bit = 1;
    baud_rate       = 115200;
    has_error_check = 1'b1;
  endfunction

  // Returns bit period in nanoseconds
  function real get_bit_period_ns();
    if (baud_rate == 0) return 8680.55;
    return (1_000_000_000.0 / real'(baud_rate));
  endfunction

endclass : uart_configuration

`endif
