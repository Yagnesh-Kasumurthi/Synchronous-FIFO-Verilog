
`timescale 1ns/1ps

module tb_sync_fifo;

    // Input signals
    reg clk;
    reg reset_n;
    reg wr_en;
    reg rd_en;
    reg [7:0] data_in;

    // Output signals
    wire [7:0] data_out;
    wire full;
    wire empty;
    wire [4:0] count;

    integer i;

    // Instantiate FIFO
    sync_fifo uut (
        .clk(clk),
        .reset_n(reset_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty),
        .count(count)
    );

    // Generate waveform
    initial begin
        $dumpfile("simulation/fifo_wave.vcd");
        $dumpvars(0, tb_sync_fifo);
    end

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Main test sequence
    initial begin

        // Initialize inputs
        reset_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 8'h00;

        // Apply reset
        #12;
        reset_n = 1;

        $display("\n--- FIFO RESET COMPLETED ---");

        // TEST 1: Write three values
        @(negedge clk);
        wr_en = 1;
        data_in = 8'hA1;

        @(negedge clk);
        data_in = 8'hB2;

        @(negedge clk);
        data_in = 8'hC3;

        @(negedge clk);
        wr_en = 0;

        $display("\n--- TEST 1: WRITE COMPLETED ---");
        $display("Count = %0d", count);

        // TEST 2: Read three values
        @(negedge clk);
        rd_en = 1;

        repeat (3) begin
            @(posedge clk);
            #1;
            $display("Read Data = %h | Count = %0d",
                     data_out, count);
        end

        @(negedge clk);
        rd_en = 0;

        $display("\n--- TEST 2: READ COMPLETED ---");
        $display("Empty = %b", empty);

        // TEST 3: Underflow protection
        @(negedge clk);
        rd_en = 1;

        @(posedge clk);
        #1;
        $display("\n--- TEST 3: UNDERFLOW CHECK ---");
        $display("Count = %0d | Empty = %b", count, empty);

        @(negedge clk);
        rd_en = 0;

        // TEST 4: Fill all 16 locations
        @(negedge clk);
        wr_en = 1;
        data_in = 8'h10;

        for (i = 0; i < 16; i = i + 1) begin
            @(posedge clk);
            #1;
            @(negedge clk);
            data_in = data_in + 1'b1;
        end

        wr_en = 0;

        $display("\n--- TEST 4: FIFO FULL CHECK ---");
        $display("Count = %0d | Full = %b", count, full);

        // TEST 5: Overflow protection
        @(negedge clk);
        wr_en = 1;
        data_in = 8'hFF;

        @(posedge clk);
        #1;
        $display("\n--- TEST 5: OVERFLOW CHECK ---");
        $display("Count = %0d | Full = %b", count, full);

        @(negedge clk);
        wr_en = 0;

        // TEST 6: Simultaneous read and write at full
        @(negedge clk);
        rd_en = 1;
        wr_en = 1;
        data_in = 8'h55;

        @(posedge clk);
        #1;
        $display("\n--- TEST 6: SIMULTANEOUS READ/WRITE ---");
        $display("Read Data = %h | Count = %0d",
                 data_out, count);

        @(negedge clk);
        rd_en = 0;
        wr_en = 0;

        // TEST 7: Read remaining 15 values
        @(negedge clk);
        rd_en = 1;

        repeat (15) begin
            @(posedge clk);
            #1;
            $display("Read Data = %h | Count = %0d",
                     data_out, count);
        end

        @(negedge clk);
        rd_en = 0;

        $display("\n--- TEST 7: FIFO EMPTY CHECK ---");
        $display("Count = %0d | Empty = %b", count, empty);

        // Finish simulation
        #10;
        $display("\n--- FIFO SIMULATION COMPLETED ---");
        $finish;

    end

    // Monitor important signals
    initial begin
        $monitor("Time=%0t | CLK=%b | RESET=%b | WR=%b | RD=%b | DIN=%h | DOUT=%h | COUNT=%0d | FULL=%b | EMPTY=%b",
                 $time, clk, reset_n, wr_en, rd_en,
                 data_in, data_out, count, full, empty);
    end

endmodule
