
module sync_fifo #(
    parameter DATA_WIDTH  = 8,
    parameter FIFO_DEPTH = 16,
    parameter ADDR_WIDTH = 4,
    parameter COUNT_WIDTH = 5
)(
    input wire clk,
    input wire reset_n,

    input wire wr_en,
    input wire rd_en,

    input wire [DATA_WIDTH-1:0] data_in,
    output reg [DATA_WIDTH-1:0] data_out,

    output wire full,
    output wire empty,

    output reg [COUNT_WIDTH-1:0] count
);

    // FIFO Memory
    reg [DATA_WIDTH-1:0] memory [0:FIFO_DEPTH-1];

    // Read and Write Pointers
    reg [ADDR_WIDTH-1:0] wr_ptr;
    reg [ADDR_WIDTH-1:0] rd_ptr;

    // Accepted Write and Read Operations
    wire write_accept;
    wire read_accept;

    // FIFO Status Flags
    assign full  = (count == FIFO_DEPTH);
    assign empty = (count == 0);

    // Control Logic
    assign write_accept = wr_en && !full;
    assign read_accept  = rd_en && !empty;

    // Sequential Logic
    always @(posedge clk or negedge reset_n)
    begin
        if (!reset_n)
        begin
            wr_ptr   <= 0;
            rd_ptr   <= 0;
            count    <= 0;
            data_out <= 0;
        end
        else
        begin
            // Write Operation
            if (write_accept)
            begin
                memory[wr_ptr] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;
            end

            // Read Operation
            if (read_accept)
            begin
                data_out <= memory[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end

            // Occupancy Counter
            case ({write_accept, read_accept})
                2'b10: count <= count + 1'b1; // Write only
                2'b01: count <= count - 1'b1; // Read only
                2'b11: count <= count;         // Both
                2'b00: count <= count;         // Neither
            endcase
        end
    end

endmodule
