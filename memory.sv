module memory #(
    parameter DATA_WIDTH = 32,
    parameter ADDRESS_WIDTH = 3
)(
    input logic clk,
    input logic reset,
    input logic [DATA_WIDTH-1:0] data_in,
    input logic [ADDRESS_WIDTH-1:0] address_in,
    input logic write_enable,
    input logic read_enable,
    output logic [DATA_WIDTH-1:0] data_out,
    output logic valid_out
    );

logic [DATA_WIDTH-1:0] mem[2**ADDRESS_WIDTH-1:0];

always @(posedge clk) begin
    if (reset) begin
            data_out <= 0;
            valid_out <= 0;
        end
    else if (write_enable) begin
        mem[address_in] <= data_in;
        valid_out <= 1;
    end
    else if (read_enable) begin
        data_out <= mem[address_in];
        valid_out <= 1;
    end
end

endmodule