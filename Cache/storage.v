module cache_str(input clk,
                input rst ,
                input write_en,
                // Read/Write Address
                input [8:0] set_index,
                // Used only during write
                input [1:0] write_way,
                // Data to write
                input [127:0] write_data,
                input [20:0] write_tag,
                input write_valid,
                input write_dirty,
                input [1:0] victim_way,

                output reg [127:0] victim_data,
                output reg [20:0] victim_tag,
                output reg victim_dirty,
                output reg [127:0] read_data [0:3],
                output reg [20:0] read_tag [0:3],
                output reg read_valid [0:3]);

(* ram_style = "block" *)
reg [127:0] data_mem [0:511][0:3];
reg [20:0] tag_mem [0:511][0:3];
reg valid [0:511][0:3];
reg dirty [0:511][0:3];

integer i,j;

always @(*) begin
    for (i = 0; i < 4; i = i + 1) begin
        read_data[i]  = data_mem[set_index][i];
        read_tag[i]   = tag_mem[set_index][i];
        read_valid[i] = valid[set_index][i];
    end
    victim_data  = data_mem[set_index][victim_way];
    victim_tag   = tag_mem[set_index][victim_way];
    victim_dirty =
        valid[set_index][victim_way] &&
        dirty[set_index][victim_way];
end

always@(posedge clk or posedge rst )begin
    if (rst) begin
        for(i=0;i<512;i=i+1)
            for(j=0;j<4;j=j+1) begin
                valid[i][j] <= 0;
                dirty[i][j] <= 0;
            end
        end
    else begin
        if(write_en)begin
            data_mem[set_index][write_way] <= write_data;
            tag_mem[set_index][write_way]  <= write_tag;
            valid[set_index][write_way]    <= write_valid;
            dirty[set_index][write_way]    <= write_dirty;
        end
    end
end

endmodule