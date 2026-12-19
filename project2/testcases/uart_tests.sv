`ifndef UART_TESTS_SV
`define UART_TESTS_SV

class uart_base_test extends uvm_test;
  `uvm_component_utils(uart_base_test)

  uart_env           env;
  uart_configuration uart_lhs_config;
  uart_configuration uart_rhs_config;

  virtual uart_if    lhs_vif;
  virtual uart_if    rhs_vif;

  function new(string name = "uart_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db #(virtual uart_if)::get(this, "", "lhs_vif", lhs_vif)) begin
      `uvm_fatal(get_type_name(), "Failed to get lhs_vif from uvm_config_db")
    end
    if (!uvm_config_db #(virtual uart_if)::get(this, "", "rhs_vif", rhs_vif)) begin
      `uvm_fatal(get_type_name(), "Failed to get rhs_vif from uvm_config_db")
    end

    uart_lhs_config = uart_configuration::type_id::create("uart_lhs_config");
    uart_rhs_config = uart_configuration::type_id::create("uart_rhs_config");

    configure_vip();

    uvm_config_db #(virtual uart_if)::set(this, "env.uart_lhs_agent*", "vif", lhs_vif);
    uvm_config_db #(virtual uart_if)::set(this, "env.uart_rhs_agent*", "vif", rhs_vif);
    uvm_config_db #(uart_configuration)::set(this, "env.uart_lhs_agent*", "cfg", uart_lhs_config);
    uvm_config_db #(uart_configuration)::set(this, "env.uart_rhs_agent*", "cfg", uart_rhs_config);

    env = uart_env::type_id::create("env", this);
  endfunction

  virtual function void configure_vip();
    uart_lhs_config.baud_rate       = 115200;
    uart_lhs_config.data_width      = 8;
    uart_lhs_config.num_of_stop_bit = 1;
    uart_lhs_config.parity_mode     = uart_configuration::NO_PARITY;
    uart_lhs_config.is_active       = UVM_ACTIVE;

    uart_rhs_config.copy(uart_lhs_config);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

endclass : uart_base_test

class uart_full_duplex_test extends uart_base_test;
  `uvm_component_utils(uart_full_duplex_test)

  function new(string name = "uart_full_duplex_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vip();
    super.configure_vip();
    uart_lhs_config.parity_mode     = uart_configuration::EVEN_PARITY;
    uart_lhs_config.num_of_stop_bit = 2;
    uart_rhs_config.copy(uart_lhs_config);
  endfunction

  task run_phase(uvm_phase phase);
    uart_base_sequence lhs_seq;
    uart_base_sequence rhs_seq;

    phase.raise_objection(this);

    lhs_seq = uart_base_sequence::type_id::create("lhs_seq");
    rhs_seq = uart_base_sequence::type_id::create("rhs_seq");
    lhs_seq.num_items = 10;
    rhs_seq.num_items = 10;

    // Run LHS->RHS and RHS->LHS simultaneously to test full-duplex
    fork
      lhs_seq.start(env.uart_lhs_agent.sequencer);
      rhs_seq.start(env.uart_rhs_agent.sequencer);
    join

    // Wait for last frame to finish on the wire
    #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);

    phase.drop_objection(this);
  endtask

endclass : uart_full_duplex_test

`endif
