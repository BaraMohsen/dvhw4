// transaction_pkg.sv
package transaction_pkg;

  class Transaction;

    logic [15:0] address;
    logic [7:0]  data_in;
    logic [8:0]  data_out;
    logic [8:0]  expected_data;

    static int error = 0;

    // a. Constructor: pass index to guarantee unique values
    function new(int idx = 0);
      // XOR-mix the index with fixed constants to get distinct values
      address = 16'($urandom(idx * 3 + 7));
      data_in =  8'($urandom(idx * 5 + 13));
    endfunction

    // b. Print data_out
    function void print_data_out();
      $display("[%0t] data_out = 9'b%0b (0x%0h)", $time, data_out, data_out);
    endfunction

    // d. Static: print error count
    static function void print_errors();
      $display("[%0t] ===== Total errors = %0d =====", $time, error);
    endfunction

    // e. Check parity
    function void check();
      logic exp_parity;
      exp_parity    = ^data_in;
      expected_data = {exp_parity, data_in};
      if (data_out !== expected_data) begin
        $error("[%0t] MISMATCH: addr=0x%0h  expected=9'b%0b  got=9'b%0b",
               $time, address, expected_data, data_out);
        error++;
      end else begin
        $display("[%0t] PASS: addr=0x%0h  data_out=9'b%0b", $time, address, data_out);
      end
    endfunction

    // f. Deep copy
    function Transaction deep_copy();
      Transaction t;
      t               = new();
      t.address       = this.address;
      t.data_in       = this.data_in;
      t.data_out      = this.data_out;
      t.expected_data = this.expected_data;
      return t;
    endfunction

  endclass

endpackage
