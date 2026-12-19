`ifndef UART_IF_SV
`define UART_IF_SV

interface uart_if;
  logic tx;
  logic rx;

  initial begin
    tx = 1'b1;
    rx = 1'b1;
  end
endinterface : uart_if

`endif
