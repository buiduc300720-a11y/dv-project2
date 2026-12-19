`ifndef UART_MONITOR_SV
`define UART_MONITOR_SV

class uart_monitor extends uvm_monitor;
  `uvm_component_utils(uart_monitor)

  virtual uart_if vif;
  uart_configuration cfg;

  uvm_analysis_port #(uart_transaction) mon_ap;

  function new(string name = "uart_monitor", uvm_component parent = null);
    super.new(name, parent);
    mon_ap = new("mon_ap", this);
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
    // UART is full-duplex: monitor TX and RX in parallel
    fork
      monitor_tx();
      monitor_rx();
    join
  endtask

  task automatic monitor_tx();
    forever begin
      @(negedge vif.tx);
      sample_frame(1'b1);
    end
  endtask

  task automatic monitor_rx();
    forever begin
      @(negedge vif.rx);
      sample_frame(1'b0);
    end
  endtask

  task automatic sample_frame(bit is_tx);
    real bit_period_ns;
    uart_transaction tr;
    bit [8:0] sampled_data;
    bit       sampled_parity;
    bit       expected_parity;
    bit       start_bit;
    bit       stop_bit;

    bit_period_ns = cfg.get_bit_period_ns();
    sampled_data  = 9'h0;

    // Sample at center of start bit
    #(bit_period_ns * 0.5 * 1ns);
    start_bit = is_tx ? vif.tx : vif.rx;
    if (start_bit !== 1'b0) begin
      // Glitch on start bit, ignore
      return;
    end

    tr = uart_transaction::type_id::create("tr");
    tr.direction = is_tx ? uart_transaction::SEND : uart_transaction::RECEIVE;

    // Sample data bits (LSB first)
    for (int i = 0; i < cfg.data_width; i++) begin
      #(bit_period_ns * 1ns);
      sampled_data[i] = is_tx ? vif.tx : vif.rx;
    end
    tr.data = sampled_data;

    // Sample optional parity bit
    if (cfg.parity_mode != uart_configuration::NO_PARITY) begin
      #(bit_period_ns * 1ns);
      sampled_parity  = is_tx ? vif.tx : vif.rx;
      expected_parity = calc_parity(sampled_data, cfg.data_width, cfg.parity_mode);
      if (sampled_parity !== expected_parity) begin
        tr.parity_err_detected = 1'b1;
        if (cfg.has_error_check) begin
          `uvm_error(get_type_name(), $sformatf("[%s] Parity error! exp=%0b got=%0b data=0x%0h",
                     tr.direction.name(), expected_parity, sampled_parity, tr.data))
        end else begin
          `uvm_info(get_type_name(), $sformatf("[%s] Expected parity error detected: exp=%0b got=%0b data=0x%0h",
                    tr.direction.name(), expected_parity, sampled_parity, tr.data), UVM_MEDIUM)
        end
      end
    end

    // Sample stop bit(s)
    for (int s = 0; s < cfg.num_of_stop_bit; s++) begin
      #(bit_period_ns * 1ns);
      stop_bit = is_tx ? vif.tx : vif.rx;
      if (stop_bit !== 1'b1) begin
        tr.stop_err_detected = 1'b1;
        if (cfg.has_error_check) begin
          `uvm_error(get_type_name(), $sformatf("[%s] Stop bit %0d framing error! got=%0b data=0x%0h",
                     tr.direction.name(), s, stop_bit, tr.data))
        end else begin
          `uvm_info(get_type_name(), $sformatf("[%s] Expected stop bit %0d framing error detected: got=%0b data=0x%0h",
                    tr.direction.name(), s, stop_bit, tr.data), UVM_MEDIUM)
        end
      end
    end

    mon_ap.write(tr);
  endtask

  function bit calc_parity(bit [8:0] data, int unsigned width, uart_configuration::parity_mode_e mode);
    bit even_p = 1'b0;
    for (int i = 0; i < width; i++) begin
      even_p ^= data[i];
    end
    return (mode == uart_configuration::EVEN_PARITY) ? even_p : ~even_p;
  endfunction

endclass : uart_monitor

`endif
