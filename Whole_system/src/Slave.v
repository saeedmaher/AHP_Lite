module AHB_Slave(
input HSELX,
input HCLK,
input HRESETn,
input [31:0] HADDR,
input [31:0] HWDATA,
input HWRITE,
input [2:0] HSIZE,
input [2:0] HBURST,
input [1:0] HTRANS,
input HMASTLOCK,
input [3:0] HPROT,
output [31:0] HRDATA,
output HREADYOUT,
output HRESP,
output reg RD_en,
output reg WR_en
);

reg [31:0] addr_reg;
reg [31:0] wdata_reg;
reg [2:0] size_reg;
reg write_reg;
wire transfer;

assign transfer = HTRANS[1];

always @(posedge HCLK or negedge HRESETn)
begin
    if(!HRESETn)
    begin
        addr_reg  <= 0;
        wdata_reg <= 0;
        size_reg  <= 0;
        write_reg <= 0;
    end
    else if(transfer & HSELX)
    begin
        addr_reg  <= HADDR;
        wdata_reg <= HWDATA;
        size_reg  <= HSIZE;
        write_reg <= HWRITE;
    end

end

//---------------------------------------------------
// Byte Enable Generation
//---------------------------------------------------

reg [3:0] byte_en;

always @(*)
begin
    byte_en = 4'b0000;
    case(size_reg)
    //-------------------------------------
    // Byte
    //-------------------------------------
    3'b000:
    begin
        case(addr_reg[1:0])
        2'b00: byte_en = 4'b0001;
        2'b01: byte_en = 4'b0010;
        2'b10: byte_en = 4'b0100;
        2'b11: byte_en = 4'b1000;
        endcase

    end

    //-------------------------------------
    // Halfword
    //-------------------------------------

    3'b001:
    begin

        if(addr_reg[1])
            byte_en = 4'b1100;
        else
            byte_en = 4'b0011;

    end

    //-------------------------------------
    // Word
    //-------------------------------------

    3'b010:
    begin

        byte_en = 4'b1111;

    end

    default:
        byte_en = 4'b1111;

    endcase

end

always @(posedge HCLK or negedge HRESETn) begin
    if(!HRESETn) begin
        RD_en <= 0;
        WR_en <= 0;
    end 
    else begin
        RD_en <= transfer & !HWRITE & HSELX;
        WR_en <= transfer & HWRITE & HSELX;
    end
end
 

wire [31:0] ram_rdata; // store data read from memory

Memory MEM(
    .clk(HCLK),
    .WR_en(WR_en),
    .RD_en(RD_en),
    .byte_en(byte_en),
    .addr(addr_reg),
    .wdata(wdata_reg),
    .rdata(ram_rdata)
);

reg hreadyout_reg;
reg write_pending;


always @(posedge HCLK or negedge HRESETn) begin
    if(!HRESETn) begin
        hreadyout_reg <= 1'b1;
        write_pending <= 1'b0;
    end
    else begin

        //------------------------------------------
        // Start of a WRITE transfer
        //------------------------------------------
        if(transfer & HWRITE & !write_pending) begin
            hreadyout_reg <= 1'b0;   // insert wait state
            write_pending <= 1'b1;
        end

        //------------------------------------------
        // WRITE completes after one cycle
        //------------------------------------------
        else if(write_pending) begin
            hreadyout_reg <= 1'b1;
            write_pending <= 1'b0;
        end

        //------------------------------------------
        // READ or IDLE -> always ready
        //------------------------------------------
        else begin
            hreadyout_reg <= 1'b1;
        end
    end
end

assign HREADYOUT = hreadyout_reg;

assign HRDATA = ram_rdata;
assign HRESP = 0;

endmodule