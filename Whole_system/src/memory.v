module Memory(
    input clk,
    input WR_en,
    input RD_en,
    input [31:0] addr,
    input [31:0] wdata,
    input [3:0] byte_en,
    output reg [31:0] rdata
);

reg WR_done,RD_done; // internal signals shows the operation is done

reg [31:0] mem [1023:0];

wire [9:0] word_addr;

assign word_addr = addr[11:2];

always @(*)
begin
    if(RD_en) begin
        rdata = mem[word_addr];
    end
    else begin
        rdata = 32'd0;
    end
end

always @(posedge clk)
begin
    if(WR_en)
    begin
        if(byte_en[0])
            mem[word_addr][7:0] <= wdata[7:0];

        if(byte_en[1])
            mem[word_addr][15:8] <= wdata[15:8];

        if(byte_en[2])
            mem[word_addr][23:16] <= wdata[23:16];

        if(byte_en[3])
            mem[word_addr][31:24] <= wdata[31:24];
    end
end
    

endmodule