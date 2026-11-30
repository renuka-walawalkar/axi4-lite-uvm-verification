module register_bank (
    input  logic        clk,
    input  logic        reset_n,
    input  logic        write_en,
    input  logic [1:0]  reg_addr,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);

    logic [31:0] registers [0:3];

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            for (int i = 0; i < 4; i++)
                registers[i] <= 32'b0;
        end
        else if (write_en) begin
            registers[reg_addr] <= write_data;
        end
    end

    assign read_data = registers[reg_addr];

endmodule
