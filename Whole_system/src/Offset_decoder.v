module offset_decoder(
    input [2:0]Data_size,
    output reg [8:0] offset
);

    always @(*) begin
        case (Data_size)
                3'b000: offset = 1;    // Byte
                3'b001: offset = 2;    // Halfword (16-bit)
                3'b010: offset = 4;    // Word (32-bit)
                3'b011: offset = 8;    // Doubleword (64-bit)
                3'b100: offset = 16;   // 128-bit
                3'b101: offset = 32;   // 256-bit
                3'b110: offset = 64;   // 512-bit
                3'b111: offset = 128;  // 1024-bit
                default: offset = 0;   
        endcase
    end


endmodule