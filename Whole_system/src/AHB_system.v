module AHB_System(
    input clk,
    input rst_n,
    input start_program,
    input interrupt_need_res,
    input stop_streaming
);

    //--------------------------------------------------
    // CU <-> Master
    //--------------------------------------------------
    wire req_data;
    wire send_data;
    wire Burst_en;
    wire Burst_length_known;
    wire inc_Nwrap;
    wire [1:0] Burst_length;
    wire [2:0] Data_size;
    wire [31:0] Addr;
    wire [31:0] WData;
    wire available_res;
    wire stop_burst;
    wire read_ready;
    wire [31:0] RD_data;

    //--------------------------------------------------
    // Master <-> Slave
    //--------------------------------------------------
    wire [31:0] HADDR;
    wire [31:0] HWDATA;
    wire HWRITE;
    wire [2:0] HSIZE;
    wire [2:0] HBURST;
    wire [1:0] HTRANS;
    wire HMASTLOCK;
    wire [3:0] HPROT;

    //--------------------------------------------------
    // MUX -> Master
    //--------------------------------------------------
    wire [31:0] HRDATA;
    wire HREADY;
    wire HRESP;
    
    //--------------------------------------------------
    // Slave -> MUX
    //--------------------------------------------------
    wire [31:0] HRDATA_Slave;
    wire HREADY_slave;
    wire HRESP_slave;

    //--------------------------------------------------
    // Master -> CU
    //--------------------------------------------------
    wire next_op_available;

    //--------------------------------------------------
    // Decoder -> Slave
    //--------------------------------------------------
    wire HSELX;
    wire HSELX2; //selction of slave 2 if in=mplemented

    //--------------------------------------------------
    // Slave Internal
    //--------------------------------------------------
    wire RD_en;
    wire WR_en;

    //--------------------------------------------------
    // Decoder of Slave
    //--------------------------------------------------
    Decoder_Slave DEC0 (
        .addr(HADDR),
        .out1(HSELX),
        .out2(HSELX2),
        .sel_MUX(sel)
    );

    //--------------------------------------------------
    // MUX of HRDATA
    //--------------------------------------------------
    MUX MUX0 (
        .Data_S1(HRDATA_Slave),
        .Data_S2(0), //not implemented
        .Data_M(HRDATA),
        .sel(sel)
    );

    //--------------------------------------------------
    // MUX of HRESP
    //--------------------------------------------------
    MUX #(.WIDTH(1)) MUX1  (
        .Data_S1(HRESP_slave),
        .Data_S2(0), //not implemented
        .Data_M(HRESP),
        .sel(sel)
    );    

    //--------------------------------------------------
    // MUX of HREADY
    //--------------------------------------------------
    MUX #(.WIDTH(1)) MUX2  (
        .Data_S1(HREADY_slave),
        .Data_S2(0), //not implemented
        .Data_M(HREADY),
        .sel(sel)
    );

    //--------------------------------------------------
    // Control Unit
    //--------------------------------------------------
    CU CU0(
        .clk(clk),
        .rst_n(rst_n),
        .start_program(start_program),
        .next_op_available(next_op_available),
        .inerrupt_need_res(interrupt_need_res),
        .stop_streaming(stop_streaming),
        .RData(RD_data),
        .req_data(req_data),
        .send_data(send_data),
        .Burst_en(Burst_en),
        .Burst_length_known(Burst_length_known),
        .inc_Nwrap(inc_Nwrap),
        .Burst_length(Burst_length),
        .Data_size(Data_size),
        .Addr(Addr),
        .Data(WData),
        .avilable_res(available_res),
        .stop_burst(stop_burst)
    );

    //--------------------------------------------------
    // Master
    //--------------------------------------------------
    Master MASTER0(
        .req_data(req_data),
        .send_data(send_data),
        .available_res(available_res),
        .Data_size(Data_size),
        .Addr(Addr),
        .Burst_en(Burst_en),
        .Burst_length_known(Burst_length_known),
        .stop_Burst(stop_burst),
        .Burst_length(Burst_length),
        .inc_Nwrap(inc_Nwrap),
        .WData(WData),
        .HReady(HREADY),
        .HRESP(HRESP),
        .Hrst_n(rst_n),
        .Hclk(clk),
        .HRDATA(HRDATA),
        .HADDR(HADDR),
        .HWRITE(HWRITE),
        .HSIZE(HSIZE),
        .HBURST(HBURST),
        .HTRANS(HTRANS),
        .HWDATA(HWDATA),
        .RData(RD_data),
        .next_op_avilable(next_op_available),
        .HPROT(HPROT),
        .HMASTLOCK(HMASTLOCK)
    );

    //--------------------------------------------------
    // Slave
    //--------------------------------------------------
    AHB_Slave SLAVE0(
        .HSELX(HSELX),
        .HCLK(clk),
        .HRESETn(rst_n),
        .HADDR(HADDR),
        .HWDATA(HWDATA),
        .HWRITE(HWRITE),
        .HSIZE(HSIZE),
        .HBURST(HBURST),
        .HTRANS(HTRANS),
        .HRDATA(HRDATA_Slave),
        .HREADYOUT(HREADY_slave),
        .HRESP(HRESP_slave),
        .RD_en(RD_en),
        .WR_en(WR_en),
        .HPROT(HPROT),
        .HMASTLOCK(HMASTLOCK)
    );

endmodule