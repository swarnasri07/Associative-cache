module way_selector(
    input [127:0] read_data [0:3],
    input [1:0] hit_way,

    output reg [127:0] cache_line
);

always @(*) begin
    case(hit_way)
        2'd0: cache_line = read_data[0];
        2'd1: cache_line = read_data[1];
        2'd2: cache_line = read_data[2];
        2'd3: cache_line = read_data[3];
        default: cache_line = 128'd0;
    endcase
end

endmodule
