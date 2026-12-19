`ifndef UART_AGENT_SV
`define UART_AGENT_SV

class uart_agent extends uvm_agent;
  `uvm_component_utils(uart_agent)

  uart_sequencer     sequencer;
  uart_driver        driver;
  uart_monitor       monitor;
  uart_configuration cfg;

  function new(string name = "uart_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db #(uart_configuration)::get(this, "", "cfg", cfg)) begin
      `uvm_info(get_type_name(), "No cfg in uvm_config_db, creating default uart_configuration", UVM_MEDIUM)
      cfg = uart_configuration::type_id::create("cfg");
    end

    is_active = cfg.is_active;

    // Pass cfg down to monitor (and driver if active)
    uvm_config_db #(uart_configuration)::set(this, "monitor", "cfg", cfg);
    monitor = uart_monitor::type_id::create("monitor", this);

    if (is_active == UVM_ACTIVE) begin
      uvm_config_db #(uart_configuration)::set(this, "driver", "cfg", cfg);
      driver    = uart_driver::type_id::create("driver", this);
      sequencer = uart_sequencer::type_id::create("sequencer", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (is_active == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction

endclass : uart_agent

`endif
