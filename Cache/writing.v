module write_update(
    input [127:0] block,
    input [31:0] cpu_data,
    input [1:0] offset,

    output reg [127:0] new_cache_line
);

always @(*) begin
        new_cache_line = block;

        case(offset)
            2'd0: new_cache_line[31:0]    = cpu_data;
            2'd1: new_cache_line[63:32]   = cpu_data;
            2'd2: new_cache_line[95:64]   = cpu_data;
            2'd3: new_cache_line[127:96]  = cpu_data;
            default: new_cache_line[31:0]    = cpu_data;
        endcase
end

endmodule
