// test.sv
program test(mem_if.tb mif);

  import transaction_pkg::*;

  Transaction write_q[$];
  Transaction read_q[$];
  Transaction check_q[$];

  localparam int NUM_TRANS = 20;

  // Task 1: Generate
  task generate_transactions();
    Transaction t;
    int idx;
    for (int i = 0; i < NUM_TRANS; i++) begin
      idx = i;                // <-- save to separate variable first
      t = new(idx);
      write_q.push_back(t);
      $display("[%0t] GEN [%0d]: addr=0x%0h  data_in=0x%0h", $time, idx, t.address, t.data_in);
    end
  endtask

  // Task 2: Drive writes
  task drive_writes();
    Transaction t;
    while (write_q.size() > 0) begin
      t = write_q.pop_front();
      @(mif.cb);
      mif.cb.write   <= 1;
      mif.cb.read    <= 0;
      mif.cb.address <= t.address;
      mif.cb.data_in <= t.data_in;
      @(mif.cb);
      mif.cb.write   <= 0;
      @(mif.cb);
      read_q.push_back(t.deep_copy());
      $display("[%0t] WRITE: addr=0x%0h  data_in=0x%0h", $time, t.address, t.data_in);
    end
  endtask

  // Task 3: Drive reads
  task drive_reads();
    Transaction t;
    while (read_q.size() > 0) begin
      t = read_q.pop_front();
      @(mif.cb);
      mif.cb.read    <= 1;
      mif.cb.write   <= 0;
      mif.cb.address <= t.address;
      mif.cb.data_in <= 8'h00;
      @(mif.cb);
      mif.cb.read    <= 0;
      @(mif.cb);
      t.data_out = mif.cb.data_out;
      t.print_data_out();
      check_q.push_back(t);
    end
  endtask

  // Task 4: Check
  task check_results();
    Transaction t;
    while (check_q.size() > 0) begin
      t = check_q.pop_front();
      t.check();
    end
    Transaction::print_errors();
  endtask

  initial begin
    mif.cb.write   <= 0;
    mif.cb.read    <= 0;
    mif.cb.data_in <= 0;
    mif.cb.address <= 0;
    repeat(3) @(mif.cb);

    generate_transactions();
    drive_writes();
    drive_reads();
    check_results();

    repeat(2) @(mif.cb);
    $display("\n===== Simulation Complete =====");
    $finish;
  end

endprogram
