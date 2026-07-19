module word_selector(
    input [127:0] cache_line,
    input [1:0] offset,

    output reg [31:0] cpu_read_data
);

always @(*) begin
    case(offset)
        2'd0: cpu_read_data = cache_line[31:0];
        2'd1: cpu_read_data = cache_line[63:32];
        2'd2: cpu_read_data = cache_line[95:64];
        2'd3: cpu_read_data = cache_line[127:96];
        default: cpu_read_data = 32'd0;
    endcase
end

endmodule
