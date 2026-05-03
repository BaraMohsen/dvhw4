interface mem_if(input logic clk);

  logic        write;
  logic        read;
  logic [7:0]  data_in;
  logic [15:0] address;
  logic [8:0]  data_out;

  // Clocking block for testbench (posedge clk)
  clocking cb @(posedge clk);
    output write, read, data_in, address;
    input  data_out;
  endclocking

  // Modport for DUT - does NOT include clocking block
  modport dut(
    input  clk,
    input  write,
    input  read,
    input  data_in,
    input  address,
    output data_out
  );

  // Modport for testbench - uses clocking block
  modport tb(clocking cb);

  // Checker: prevent simultaneous read and write
  always @(posedge clk) begin
    if (read && write)
      $error("[CHECKER] Time=%0t: Illegal simultaneous read and write!", $time);
  end

endinterface
