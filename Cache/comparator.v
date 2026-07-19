module comparator(
    input [20:0] cpu_tag,
    input [20:0] tag [0:3],
    input        valid [0:3],

    output hit,
    output reg [1:0] hit_way
);

wire hit0, hit1, hit2, hit3;

assign hit0 = valid[0] && (tag[0] == cpu_tag);
assign hit1 = valid[1] && (tag[1] == cpu_tag);
assign hit2 = valid[2] && (tag[2] == cpu_tag);
assign hit3 = valid[3] && (tag[3] == cpu_tag);

assign hit = hit0 | hit1 | hit2 | hit3;

always @(*) begin
    if(hit0)
        hit_way = 2'd0;
    else if(hit1)
        hit_way = 2'd1;
    else if(hit2)
        hit_way = 2'd2;
    else if(hit3)
        hit_way = 2'd3;
    else
        hit_way = 2'd0;
end

endmodule
