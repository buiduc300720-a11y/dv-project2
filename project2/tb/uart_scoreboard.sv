`ifndef UART_SCOREBOARD_SV
`define UART_SCOREBOARD_SV

`uvm_analysis_imp_decl(_lhs_drv)
`uvm_analysis_imp_decl(_lhs_mon)
`uvm_analysis_imp_decl(_rhs_drv)

class uart_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(uart_scoreboard)

  uvm_analysis_imp_lhs_drv #(uart_transaction, uart_scoreboard) lhs_drv_imp;
  uvm_analysis_imp_lhs_mon #(uart_transaction, uart_scoreboard) lhs_mon_imp;
  uvm_analysis_imp_rhs_drv #(uart_transaction, uart_scoreboard) rhs_drv_imp;

  uart_transaction lhs_tx_exp_q[$];
  uart_transaction lhs_rx_exp_q[$];

  int unsigned tx_pass_cnt;
  int unsigned tx_fail_cnt;
  int unsigned rx_pass_cnt;
  int unsigned rx_fail_cnt;

  function new(string name = "uart_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    lhs_drv_imp = new("lhs_drv_imp", this);
    lhs_mon_imp = new("lhs_mon_imp", this);
    rhs_drv_imp = new("rhs_drv_imp", this);
  endfunction

  // Expected TX from LHS user request (LHS driver)
  function void write_lhs_drv(uart_transaction tr);
    if (tr.direction == uart_transaction::SEND) begin
      lhs_tx_exp_q.push_back(tr);
      `uvm_info(get_type_name(), $sformatf("[LHS_DRV] Queued expected TX: 0x%0h", tr.data), UVM_HIGH)
    end
  endfunction

  // Expected RX at LHS from RHS user request (RHS driver)
  function void write_rhs_drv(uart_transaction tr);
    if (tr.direction == uart_transaction::SEND) begin
      lhs_rx_exp_q.push_back(tr);
      `uvm_info(get_type_name(), $sformatf("[RHS_DRV] Queued expected RX: 0x%0h", tr.data), UVM_HIGH)
    end
  endfunction

  // Observed transactions from LHS monitor (both TX and RX lines)
  function void write_lhs_mon(uart_transaction tr);
    uart_transaction exp;
    bit match;

    if (tr.direction == uart_transaction::SEND) begin
      if (lhs_tx_exp_q.size() == 0) begin
        tx_fail_cnt++;
        `uvm_error(get_type_name(), $sformatf("[TX_CHK] Unexpected TX observed on line: 0x%0h", tr.data))
        return;
      end
      exp = lhs_tx_exp_q.pop_front();
      match = (exp.data === tr.data) &&
              (tr.parity_err_detected === exp.inject_parity_err) &&
              (tr.stop_err_detected   === exp.inject_stop_err);
      if (match) begin
        tx_pass_cnt++;
        `uvm_info(get_type_name(), $sformatf("[TX_CHK] PASS: data=0x%0h perr=%0b serr=%0b",
                  tr.data, tr.parity_err_detected, tr.stop_err_detected), UVM_MEDIUM)
      end else begin
        tx_fail_cnt++;
        `uvm_error(get_type_name(), $sformatf("[TX_CHK] FAIL: exp=0x%0h got=0x%0h exp_perr=%0b got_perr=%0b exp_serr=%0b got_serr=%0b",
                   exp.data, tr.data, exp.inject_parity_err, tr.parity_err_detected, exp.inject_stop_err, tr.stop_err_detected))
      end
    end else begin
      if (lhs_rx_exp_q.size() == 0) begin
        rx_fail_cnt++;
        `uvm_error(get_type_name(), $sformatf("[RX_CHK] Unexpected RX observed on line: 0x%0h", tr.data))
        return;
      end
      exp = lhs_rx_exp_q.pop_front();
      match = (exp.data === tr.data) &&
              (tr.parity_err_detected === exp.inject_parity_err) &&
              (tr.stop_err_detected   === exp.inject_stop_err);
      if (match) begin
        rx_pass_cnt++;
        `uvm_info(get_type_name(), $sformatf("[RX_CHK] PASS: data=0x%0h perr=%0b serr=%0b",
                  tr.data, tr.parity_err_detected, tr.stop_err_detected), UVM_MEDIUM)
      end else begin
        rx_fail_cnt++;
        `uvm_error(get_type_name(), $sformatf("[RX_CHK] FAIL: exp=0x%0h got=0x%0h exp_perr=%0b got_perr=%0b exp_serr=%0b got_serr=%0b",
                   exp.data, tr.data, exp.inject_parity_err, tr.parity_err_detected, exp.inject_stop_err, tr.stop_err_detected))
      end
    end
  endfunction

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (lhs_tx_exp_q.size() != 0) begin
      `uvm_error(get_type_name(), $sformatf("Unmatched TX items remaining in queue: %0d", lhs_tx_exp_q.size()))
    end
    if (lhs_rx_exp_q.size() != 0) begin
      `uvm_error(get_type_name(), $sformatf("Unmatched RX items remaining in queue: %0d", lhs_rx_exp_q.size()))
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info(get_type_name(),
              $sformatf("SUMMARY: TX PASS=%0d FAIL=%0d | RX PASS=%0d FAIL=%0d",
                        tx_pass_cnt, tx_fail_cnt, rx_pass_cnt, rx_fail_cnt),
              UVM_NONE)
  endfunction

endclass : uart_scoreboard

`endif
