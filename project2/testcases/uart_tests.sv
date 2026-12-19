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
    uart_lhs_config.has_error_check = 1'b1;

    uart_rhs_config.copy(uart_lhs_config);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

  task run_phase(uvm_phase phase);
    uart_directed_sequence seq;
    phase.raise_objection(this);
    seq = uart_directed_sequence::type_id::create("seq");
    seq.data_val = 9'h0A5;
    seq.start(env.uart_lhs_agent.sequencer);
    #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);
    phase.drop_objection(this);
  endtask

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

    #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);
    phase.drop_objection(this);
  endtask

endclass : uart_full_duplex_test

class uart_data_width_test extends uart_base_test;
  `uvm_component_utils(uart_data_width_test)

  function new(string name = "uart_data_width_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    int widths[5] = '{5, 6, 7, 8, 9};
    uart_base_sequence lhs_seq, rhs_seq;

    phase.raise_objection(this);

    foreach (widths[i]) begin
      uart_lhs_config.data_width = widths[i];
      uart_rhs_config.data_width = widths[i];

      lhs_seq = uart_base_sequence::type_id::create("lhs_seq");
      rhs_seq = uart_base_sequence::type_id::create("rhs_seq");
      lhs_seq.num_items = 3;
      rhs_seq.num_items = 3;

      fork
        lhs_seq.start(env.uart_lhs_agent.sequencer);
        rhs_seq.start(env.uart_rhs_agent.sequencer);
      join
      #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);
    end

    phase.drop_objection(this);
  endtask

endclass : uart_data_width_test

class uart_parity_mode_test extends uart_base_test;
  `uvm_component_utils(uart_parity_mode_test)

  function new(string name = "uart_parity_mode_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    uart_configuration::parity_mode_e modes[3] = '{
      uart_configuration::NO_PARITY,
      uart_configuration::EVEN_PARITY,
      uart_configuration::ODD_PARITY
    };
    uart_base_sequence lhs_seq, rhs_seq;

    phase.raise_objection(this);

    foreach (modes[i]) begin
      uart_lhs_config.parity_mode = modes[i];
      uart_rhs_config.parity_mode = modes[i];

      lhs_seq = uart_base_sequence::type_id::create("lhs_seq");
      rhs_seq = uart_base_sequence::type_id::create("rhs_seq");
      lhs_seq.num_items = 4;
      rhs_seq.num_items = 4;

      fork
        lhs_seq.start(env.uart_lhs_agent.sequencer);
        rhs_seq.start(env.uart_rhs_agent.sequencer);
      join
      #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);
    end

    phase.drop_objection(this);
  endtask

endclass : uart_parity_mode_test

class uart_stop_bit_test extends uart_base_test;
  `uvm_component_utils(uart_stop_bit_test)

  function new(string name = "uart_stop_bit_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    int stops[2] = '{1, 2};
    uart_base_sequence lhs_seq, rhs_seq;

    phase.raise_objection(this);

    foreach (stops[i]) begin
      uart_lhs_config.num_of_stop_bit = stops[i];
      uart_rhs_config.num_of_stop_bit = stops[i];

      lhs_seq = uart_base_sequence::type_id::create("lhs_seq");
      rhs_seq = uart_base_sequence::type_id::create("rhs_seq");
      lhs_seq.num_items = 4;
      rhs_seq.num_items = 4;

      fork
        lhs_seq.start(env.uart_lhs_agent.sequencer);
        rhs_seq.start(env.uart_rhs_agent.sequencer);
      join
      #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);
    end

    phase.drop_objection(this);
  endtask

endclass : uart_stop_bit_test

class uart_baud_rate_test extends uart_base_test;
  `uvm_component_utils(uart_baud_rate_test)

  function new(string name = "uart_baud_rate_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    int bauds[5] = '{9600, 19200, 38400, 57600, 115200};
    uart_base_sequence lhs_seq, rhs_seq;

    phase.raise_objection(this);

    foreach (bauds[i]) begin
      uart_lhs_config.baud_rate = bauds[i];
      uart_rhs_config.baud_rate = bauds[i];

      lhs_seq = uart_base_sequence::type_id::create("lhs_seq");
      rhs_seq = uart_base_sequence::type_id::create("rhs_seq");
      lhs_seq.num_items = 2;
      rhs_seq.num_items = 2;

      fork
        lhs_seq.start(env.uart_lhs_agent.sequencer);
        rhs_seq.start(env.uart_rhs_agent.sequencer);
      join
      #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);
    end

    phase.drop_objection(this);
  endtask

endclass : uart_baud_rate_test

class uart_error_inject_test extends uart_base_test;
  `uvm_component_utils(uart_error_inject_test)

  function new(string name = "uart_error_inject_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vip();
    super.configure_vip();
    uart_lhs_config.parity_mode     = uart_configuration::EVEN_PARITY;
    uart_lhs_config.has_error_check = 1'b0;
    uart_rhs_config.copy(uart_lhs_config);
  endfunction

  task run_phase(uvm_phase phase);
    uart_error_inject_sequence err_seq;

    phase.raise_objection(this);

    // 1. Inject parity error on TX (LHS -> monitor)
    err_seq = uart_error_inject_sequence::type_id::create("perr_tx_seq");
    err_seq.parity_err = 1'b1;
    err_seq.stop_err   = 1'b0;
    err_seq.start(env.uart_lhs_agent.sequencer);
    #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);

    // 2. Inject stop/framing error on RX (RHS -> LHS monitor)
    err_seq = uart_error_inject_sequence::type_id::create("serr_rx_seq");
    err_seq.parity_err = 1'b0;
    err_seq.stop_err   = 1'b1;
    err_seq.start(env.uart_rhs_agent.sequencer);
    #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);

    phase.drop_objection(this);
  endtask

endclass : uart_error_inject_test

class uart_passive_mode_test extends uart_base_test;
  `uvm_component_utils(uart_passive_mode_test)

  function new(string name = "uart_passive_mode_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vip();
    super.configure_vip();
    uart_rhs_config.is_active = UVM_PASSIVE;
  endfunction

  task run_phase(uvm_phase phase);
    uart_base_sequence lhs_seq;
    phase.raise_objection(this);

    if (env.uart_rhs_agent.driver != null || env.uart_rhs_agent.sequencer != null) begin
      `uvm_error(get_type_name(), "PASSIVE agent should not instantiate driver or sequencer")
    end

    lhs_seq = uart_base_sequence::type_id::create("lhs_seq");
    lhs_seq.num_items = 5;
    lhs_seq.start(env.uart_lhs_agent.sequencer);

    #(uart_lhs_config.get_bit_period_ns() * 15 * 1ns);
    phase.drop_objection(this);
  endtask

endclass : uart_passive_mode_test

`endif
