module fifo(input clk, input rst,
            input update,
            input [8:0]set_index,
            output [1:0] block_replace
            );
reg [1:0] status[0:511];
assign block_replace = status[set_index];
integer i ;
always@(posedge clk or posedge rst ) begin
    if(rst) begin
        for(i=0;i<512;i=i+1)
            status[i] <= 0;
    end
    else begin
        if(update) begin
            status[set_index] <= status[set_index] + 1;
        end
    end
end
endmodule
