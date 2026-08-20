module Decoder_Slave(
    input [31:0] addr,
    output out1,out2,
    output sel_MUX
);

    assign out1 = (addr[31:10] == 0)? 1:0;
    assign out2 = (addr[31:10] == 0)? 0:1;
    assign sel_MUX = (out1 == 1)? 0:
                     (out2 == 1)? 1: 0;
endmodule