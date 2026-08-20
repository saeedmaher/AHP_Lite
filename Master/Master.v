module Master (
    input req_data,
    input send_data,
    input available_res,
    input [2:0] Data_size,
    input [31:0] Addr,
    input Burst_en,
    input Burst_length_known,
    input stop_Burst,
    input [1:0] Burst_length,
    input inc_Nwrap,
    input [31:0] WData,
    input HReady,
    input HRESP,
    input Hrst_n,
    input Hclk,
    input [31:0] HRDATA,
    output reg [31:0] HADDR,
    output reg HWRITE,
    output [2:0] HSIZE,
    output reg [2:0] HBURST,
    output reg [1:0] HTRANS,
    output reg [31:0] HWDATA,
    output reg [31:0] RData,
    output next_op_avilable,
    output HMASTLOCK,
    output [3:0]HPROT
);

    // states of the FSM
    localparam IDLE      = 2'b00,
               SEQ       = 2'b01,
               NON_SEQ   = 2'b10,
               BUSY      = 2'b11;
    
    //internal signals
    reg [1:0] cs, ns; // current and next states 
    reg done;
    wire incr_en; //enabling the increment in beat counter
    wire reach_target; // indicate counter finished or not
    wire [8:0] size_offset; // offset to increment the address by a value
    reg [31:0] wrap_size; // determine the wrap size to get the boundries
    reg [31:0] boundary_start; // the boundry of wraper start
    reg [31:0] boundary_end; // the boundry of wraper end
    wire start_counter; // start the counter to count beats
    
    //size offset decoder
    offset_decoder U0(
        .Data_size(Data_size),
        .offset(size_offset)
    );
    
    // instantiate counter to check burst is done
    Beat_counter U1 (
        .rstn(Hrst_n),
        .clk(Hclk),
        .limit(Burst_length),
        .inc(incr_en),
        .start_beat(start_counter),
        .done(reach_target)
    );
    //enable of the increment 
    assign incr_en = HReady & (cs == SEQ || cs == NON_SEQ) & Burst_length_known; 
    // start counter of beats
    assign start_counter = ((ns == NON_SEQ))? 1:0;
    //done flag logic to determine end of burst
    always @(*) begin
        if (Burst_length_known) begin
            done = reach_target & !(cs == BUSY);
        end
        else begin
            done = stop_Burst;
        end
    end
    

    // wrapind boundry
    always @(*) begin
        case(Burst_length)
            2'b01: wrap_size = size_offset << 2;   // 4 beats
            2'b10: wrap_size = size_offset << 3;   // 8 beats
            2'b11: wrap_size = size_offset << 4;   // 16 beats
            default: wrap_size = 0; 
        endcase
        boundary_start = HADDR & ~(wrap_size-1);
        boundary_end = boundary_start + wrap_size;
    end

//registering the control signal to allow the CU to give the new inputs


    //next state transation 
    always @(posedge Hclk or negedge Hrst_n) begin
        if (!Hrst_n) begin
            cs <= IDLE;
        end
        else begin
            cs <= ns;
        end
    end

    //next state logic + HTRANS logic
    always @(*) begin
        case (cs)
            
            IDLE: begin
                HTRANS = 2'b00;
                if ((send_data || req_data) && available_res) begin
                    ns = NON_SEQ;
                end else begin
                    ns = IDLE;
                end
            end

            SEQ: begin
                HTRANS = 2'b11;
                if (!HReady) begin
                    ns = SEQ;
                end
                else if (done) begin
                   if (req_data || send_data) begin
                        ns = NON_SEQ;
                   end
                   else begin
                        ns = IDLE;
                   end
                end
                else if (!(available_res) && !(done)) begin
                    ns = BUSY;
                end 
                else begin
                    ns = SEQ;
                end
            end 

            NON_SEQ: begin
                HTRANS = 2'b10;
                if (!HReady) begin
                    ns = NON_SEQ;
                end
                else if (Burst_en && ((Burst_length != 0) || (Burst_length_known == 0))) begin
                    if (available_res) begin
                        ns = SEQ;
                    end else begin
                        ns = BUSY;
                    end
                end
                else if (req_data || send_data) begin
                    ns = NON_SEQ;
                end
                else begin
                    ns = IDLE;
                end
            end

            BUSY: begin
                HTRANS = 2'b01;
                if (done && HReady) begin
                    if (req_data || send_data) begin
                        ns = NON_SEQ;
                    end
                    else begin
                        ns = IDLE;
                    end
                end 
                else if (available_res) begin
                    ns = SEQ;
                end
                else begin
                    ns = BUSY;
                end  
            end

            default: begin 
                ns = IDLE;
                HTRANS = 0;
            end

        endcase
    end

    // output logic
    // the write read data enable
    always@(posedge Hclk or negedge Hrst_n) begin
        if(!Hrst_n) begin
            HWRITE <= 0;
        end
        else begin
            HWRITE <= send_data;
        end
    end
    //size of data
    assign HSIZE = Data_size;
    //Burst bus
    always @(*) begin
        if(!Burst_en) begin
            HBURST = 3'b000;
        end
        else begin
            if (!Burst_length_known) begin
                HBURST = 3'b001;
            end else begin
                case (Burst_length)
                    0: begin
                        HBURST[2:1] = 2'b00;
                    end
                    1: begin
                        HBURST[2:1] = 2'b01;
                    end
                    2:begin
                        HBURST[2:1] = 2'b10;
                    end
                    3:begin
                        HBURST[2:1] = 2'b11;
                    end
                endcase
                HBURST[0] = inc_Nwrap;
            end
        end
    end     

    //address logic
    always @(posedge Hclk or negedge Hrst_n) begin
        if(!Hrst_n) begin
            HADDR <= 0;
        end
        else if (!HReady || cs == BUSY) begin
            HADDR <= HADDR;
        end
        else if (ns == SEQ || (ns == BUSY && cs == SEQ)) begin
             if (inc_Nwrap) begin
                    HADDR <= HADDR + size_offset;
                end
                else begin
                    if (HADDR + size_offset >= boundary_end)
                        HADDR <= boundary_start;
                    else
                        HADDR <= HADDR + size_offset;
                end
        end
        else begin
            HADDR <= Addr;
        end
    end
    // write data logic
    always @(posedge Hclk or negedge Hrst_n) begin
        if(!Hrst_n) begin
            HWDATA <= 0;
        end
        else if (!HReady || cs == BUSY) begin
            HWDATA <= HWDATA;
        end
        else begin
            HWDATA <= WData;
        end
    end
    //read data logic
    always @(posedge Hclk or negedge Hrst_n) begin
        if(!Hrst_n) begin
            RData <= 0;
        end
        else if (HReady) begin
            RData <= HRDATA;
        end
    end

    assign next_op_avilable = ((HReady & done & Burst_en) | (HReady & ~Burst_en) | (cs == IDLE)) & Hrst_n;

    //unsupoorted signals
    assign HMASTLOCK = 0;
    assign HPROT = 0;

endmodule   