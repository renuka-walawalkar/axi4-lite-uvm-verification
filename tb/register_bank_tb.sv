// Basic tests for the four-register bank.
// Checking writes, reads, and reset before adding the AXI4-Lite interface.

module tb;

    logic clk = 0;
    logic reset_n = 0;
    logic write_en = 0;
    logic [1:0] reg_addr = 0;
    logic [31:0] write_data = 0;
    logic [31:0] read_data;

    // Generate a clock with a 10 ns period.
    always #5 clk = ~clk;

    // Connect the register bank we are testing.
    register_bank dut (
        .clk(clk),
        .reset_n(reset_n),
        .write_en(write_en),
        .reg_addr(reg_addr),
        .write_data(write_data),
        .read_data(read_data)
    );

    initial begin

        // Start with reset active, then release it.
        #12;
        reset_n = 1;

        // Write a different value to each register.
        for (int i = 0; i < 4; i++) begin
            @(negedge clk);

            reg_addr = i;
            write_data = (i + 1) * 10;
            write_en = 1;
        end

        // All writes are done, so turn off write enable.
        @(negedge clk);
        write_en = 0;

        // Read each register and check that we get back what we wrote.
        for (int i = 0; i < 4; i++) begin
            reg_addr = i;
            #1;

            if (read_data === (i + 1) * 10)
                $display("REG%0d PASS: Expected=%0d, Actual=%0d",
                         i, (i + 1) * 10, read_data);
            else
                $fatal(1, "REG%0d FAIL: Expected=%0d, Actual=%0d",
                       i, (i + 1) * 10, read_data);
        end

        $display("ALL 4 REGISTER TESTS PASSED");

        // Now reset the registers after writing data to them.
        // This checks that reset actually clears stored values.
        $display("Testing reset...");
        reset_n = 0;

        #1;

        // Every register should contain zero after reset.
        for (int i = 0; i < 4; i++) begin
            reg_addr = i;
            #1;

            if (read_data === 32'b0)
                $display("REG%0d RESET PASS", i);
            else
                $fatal(1, "REG%0d RESET FAIL: Actual=%0d",
                       i, read_data);
        end

        $display("ALL RESET TESTS PASSED");

        $finish;

    end

endmodule
