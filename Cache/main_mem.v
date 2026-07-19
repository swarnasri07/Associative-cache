module memory(
    input clk,
    input rst,

    input mem_read,
    input mem_write,
    input [31:0] mem_address,
    input [127:0] mem_write_data,

    output reg mem_done,
    output reg [127:0] mem_data
);

(* ram_style = "block" *)
reg [127:0] mem [0:4095];

integer i;

wire [11:0] block_addr;

assign block_addr = mem_address[13:2];

always @(posedge clk or posedge rst) begin
    if(rst) begin
        mem_done <= 1'b0;
        mem_data <= 128'd0;

        for(i=0;i<4096;i=i+1)
            mem[i] <= 128'd0;
    end

    else begin
        mem_done <= 1'b0;


        if(mem_read) begin
            mem_data <= mem[block_addr];
            mem_done <= 1'b1;
        end

        else if(mem_write) begin
            mem[block_addr] <= mem_write_data;
            mem_done <= 1'b1;
        end
    end

end

endmodule
