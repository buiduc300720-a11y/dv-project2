`ifndef UART_ENV_SV
`define UART_ENV_SV

class uart_env extends uvm_env;
  `uvm_component_utils(uart_env)

  uart_agent      uart_lhs_agent;
  uart_agent      uart_rhs_agent;
  uart_scoreboard scoreboard;

  function new(string name = "uart_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uart_lhs_agent = uart_agent::type_id::create("uart_lhs_agent", this);
    uart_rhs_agent = uart_agent::type_id::create("uart_rhs_agent", this);
    scoreboard     = uart_scoreboard::type_id::create("scoreboard", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (uart_lhs_agent.is_active == UVM_ACTIVE) begin
      uart_lhs_agent.driver.drv_ap.connect(scoreboard.lhs_drv_imp);
    end
    uart_lhs_agent.monitor.mon_ap.connect(scoreboard.lhs_mon_imp);

    if (uart_rhs_agent.is_active == UVM_ACTIVE) begin
      uart_rhs_agent.driver.drv_ap.connect(scoreboard.rhs_drv_imp);
    end
  endfunction

endclass : uart_env

`endif
