module address_decoder(
    input  [31:0] addr,

    output [20:0] tag,
    output [8:0] index,
    output [1:0] offset
);

assign tag    = addr[31:11];
assign index  = addr[10:2];
assign offset = addr[1:0];

endmodule
