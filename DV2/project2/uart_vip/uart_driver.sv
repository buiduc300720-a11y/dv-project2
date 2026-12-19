`ifndef UART_DRIVER_SV
`define UART_DRIVER_SV

class uart_driver extends uvm_driver #(uart_transaction);
  `uvm_component_utils(uart_driver)

  virtual uart_if vif;
  uart_configuration cfg;

  // Analysis port placed after receiving uart_transaction from sequencer (for VIP validation)
  uvm_analysis_port #(uart_transaction) drv_ap;

  function new(string name = "uart_driver", uvm_component parent = null);
    super.new(name, parent);
    drv_ap = new("drv_ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual uart_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal(get_type_name(), "Failed to get virtual uart_if from uvm_config_db")
    end
    if (!uvm_config_db #(uart_configuration)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal(get_type_name(), "Failed to get uart_configuration from uvm_config_db")
    end
  endfunction

  task run_phase(uvm_phase phase);
    uart_transaction req;
    uart_transaction exp_tr;

    vif.tx = 1'b1;

    forever begin
      seq_item_port.get_next_item(req);

      // Mask unused upper bits according to configured data_width before broadcasting
      $cast(exp_tr, req.clone());
      exp_tr.data = req.data & ((9'h1 << cfg.data_width) - 9'h1);
      drv_ap.write(exp_tr);

      if (req.direction == uart_transaction::SEND) begin
        drive_frame(req);
      end

      seq_item_port.item_done();
    end
  endtask

  task automatic drive_frame(uart_transaction tr);
    real bit_period_ns;
    bit  parity_bit;
    bit [8:0] tx_data;

    bit_period_ns = cfg.get_bit_period_ns();
    tx_data = tr.data & ((9'h1 << cfg.data_width) - 9'h1);

    // 1. Start bit (logic 0)
    vif.tx = 1'b0;
    #(bit_period_ns * 1ns);

    // 2. Data bits (LSB first)
    for (int i = 0; i < cfg.data_width; i++) begin
      vif.tx = tx_data[i];
      #(bit_period_ns * 1ns);
    end

    // 3. Optional parity bit
    if (cfg.parity_mode != uart_configuration::NO_PARITY) begin
      parity_bit = calc_parity(tx_data, cfg.data_width, cfg.parity_mode);
      if (tr.inject_parity_err) begin
        parity_bit = ~parity_bit;
      end
      vif.tx = parity_bit;
      #(bit_period_ns * 1ns);
    end

    // 4. Stop bit(s) (logic 1)
    for (int s = 0; s < cfg.num_of_stop_bit; s++) begin
      vif.tx = tr.inject_stop_err ? 1'b0 : 1'b1;
      #(bit_period_ns * 1ns);
    end

    // Return line to idle high
    vif.tx = 1'b1;
  endtask

  function bit calc_parity(bit [8:0] data, int unsigned width, uart_configuration::parity_mode_e mode);
    bit even_p = 1'b0;
    for (int i = 0; i < width; i++) begin
      even_p ^= data[i];
    end
    return (mode == uart_configuration::EVEN_PARITY) ? even_p : ~even_p;
  endfunction

endclass : uart_driver

`endif
