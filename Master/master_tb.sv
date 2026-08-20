`timescale 1ns/1ps

module Master_tb;

    // Inputs
    reg req_data;
    reg send_data;
    reg available_res;
    reg [2:0] Data_size;
    reg [31:0] Addr;
    reg Burst_en;
    reg Burst_length_known;
    reg stop_Burst;
    reg [1:0] Burst_length;
    reg inc_Nwrap;
    reg [31:0] WData;
    reg HReady;
    reg HRESP;
    reg Hrst_n;
    reg Hclk;
    reg [31:0] HRDATA;

    // Outputs
    wire [31:0] HADDR;
    wire HWRITE;
    wire [2:0] HSIZE;
    wire [2:0] HBURST;
    wire [1:0] HTRANS;
    wire [31:0] HWDATA;
    wire [31:0] RData;
    wire next_op_avilable;

    // DUT instantiation
    Master dut(
        .req_data(req_data),
        .send_data(send_data),
        .available_res(available_res),
        .Data_size(Data_size),
        .Addr(Addr),
        .Burst_en(Burst_en),
        .Burst_length_known(Burst_length_known),
        .stop_Burst(stop_Burst),
        .Burst_length(Burst_length),
        .inc_Nwrap(inc_Nwrap),
        .WData(WData),
        .HReady(HReady),
        .HRESP(HRESP),
        .Hrst_n(Hrst_n),
        .Hclk(Hclk),
        .HRDATA(HRDATA),
        .HADDR(HADDR),
        .HWRITE(HWRITE),
        .HSIZE(HSIZE),
        .HBURST(HBURST),
        .HTRANS(HTRANS),
        .HWDATA(HWDATA),
        .RData(RData),
        .next_op_avilable(next_op_avilable)
    );

    // Clock generator
    initial begin
        Hclk = 0;
        forever #5 Hclk = ~Hclk;
    end

    // Monitoring data
    initial begin
        $display("---------------------------------------------------------------");
        $display("Time\tState\tHTRANS\tHREADY\tHADDR");
        $monitor("%0t\t%b\t%b\t%h",
                 $time,
                 HTRANS,
                 HReady,
                 HADDR);
    end
    initial begin
        // Default values to avoid undefined one at tasks
        req_data            = 0;
        send_data           = 0;
        available_res       = 1;
        Data_size           = 3'b010;      // Word
        Addr                = 32'h1000;
        Burst_en            = 1;
        Burst_length_known  = 1;
        Burst_length        = 2'b01;       // INCR4
        inc_Nwrap           = 1;
        stop_Burst          = 0;
        WData               = 32'h12345678;
        HRDATA              = 32'h87654321;
        HReady              = 1;
        HRESP               = 0;
        // tasks for each test
        reset_dut();
        check_reset();
        test_incr_undefined();
        test_wrap8_busy();
        test_back_to_back_bursts();
        test_back_to_back_single_reads();
        $stop;

    end
    
    // Reset Task
    task reset_dut();
    begin
        // Default input values
        req_data            = 0;
        send_data           = 0;
        available_res       = 1;
        Data_size           = 3'b010;      // Word
        Addr                = 32'h0;
        Burst_en            = 0;
        Burst_length_known  = 1;
        stop_Burst          = 0;
        Burst_length        = 2'b00;
        inc_Nwrap           = 1;
        WData               = 32'h0;
        HRDATA              = 32'h0;
        HReady              = 1;
        HRESP               = 0;
        // Apply reset
        Hrst_n = 0;
        @(negedge Hclk);
    end
    endtask

    // Check Reset
    task check_reset();
    begin
        if (HTRANS !== 2'b00)
            $error("[%0t] Reset Failed: HTRANS != IDLE", $time);

        if (HADDR !== 32'h0)
            $error("[%0t] Reset Failed: HADDR != 0", $time);

        if (HBURST !== 3'b000)
            $error("[%0t] Reset Failed: HBURST != SINGLE", $time);

        if (next_op_avilable !== 1'b0)
            $error("[%0t] Reset Failed: next_op_available incorrect", $time);

        $display("[%0t] Reset Test DONE", $time);
    end
    endtask

    // Test Undefined-Length INCR Burst
    task test_incr_undefined;
    begin
        reg [31:0] expected_addr;
        $display("\n========== Undefined INCR Burst Test ==========");
        //stimulus
        Hrst_n             = 1;
        Addr               = 32'h0000_1000;
        Data_size          = 3'b010;      // Word (4 bytes)
        send_data          = 1;
        req_data           = 0;

        Burst_en           = 1;
        Burst_length_known = 0;           // Undefined INCR burst
        inc_Nwrap          = 1;           // Increment burst
        Burst_length       = 2;
        available_res      = 1;
        stop_Burst         = 0;

        expected_addr = Addr;

        // First Beat (NONSEQ)
        @(negedge Hclk);

        if (HTRANS !== 2'b10)
            $error("Expected NONSEQ, got %b", HTRANS);

        if (HADDR !== expected_addr)
            $error("Address mismatch. Expected %h Got %h",
                    expected_addr, HADDR);
        // Four SEQ beats
        repeat (4) begin

            expected_addr = expected_addr + 4;

            @(negedge Hclk);

            if (HTRANS !== 2'b11)
                $error("Expected SEQ, got %b", HTRANS);

            if (HADDR !== expected_addr)
                $error("Address mismatch. Expected %h Got %h",
                        expected_addr, HADDR);

        end
        // Stop the burst
        stop_Burst = 1;
        send_data  = 0;
        // Final address check
        if (HADDR !== expected_addr)
            $error("Final address incorrect. Expected %h Got %h",
                    expected_addr, HADDR);

        @(negedge Hclk);

        stop_Burst = 1;
        // Next cycle should be IDLE "end cycle"
        if (HTRANS !== 2'b00)
            $error("Burst did not terminate correctly.");


        $display("Undefined INCR Burst Test DONE");

    end
    endtask

    // WRAP8 Burst with BUSY insertion
    task test_wrap8_busy;
    begin
        reg [31:0] exp_addr;
        $display("\n========== WRAP8 + BUSY Test ==========");
        //stimulus
        Addr               = 32'h0000_003C;
        Data_size          = 3'b010;      // Word = 4 Bytes
        send_data          = 1;
        req_data           = 0;
        Burst_en           = 1;
        Burst_length_known = 1;
        Burst_length       = 2'b10;       // 8 beats
        inc_Nwrap          = 0;           // WRAP burst
        available_res      = 1;
        HReady             = 1;
        exp_addr = 32'h3C;
        // Beat 1 : NONSEQ
        @(negedge Hclk);
        if (HTRANS !== 2'b10)
            $error("Expected NONSEQ");

        if (HADDR !== exp_addr)
            $error("Expected %h Got %h",exp_addr,HADDR);

        // Beat 2 : Wrap to 0x20
        exp_addr = 32'h20;
        @(negedge Hclk);

        if (HTRANS !== 2'b11)
            $error("Expected SEQ");

        if (HADDR !== exp_addr)
            $error("Expected %h Got %h",exp_addr,HADDR);

        // Insert BUSY
        available_res = 0;
        @(negedge Hclk);
        exp_addr = 32'h24;

        if (HTRANS !== 2'b01)
            $error("Expected BUSY");

        // Address must remain constant during BUSY
        if (HADDR !== exp_addr)
            $error("Address changed during BUSY");

        // Hold BUSY one extra cycle
        HReady = 0;

        @(negedge Hclk);

        if (HTRANS !== 2'b01)
            $error("Should remain BUSY while HREADY LOW");

        if (HADDR !== exp_addr)
            $error("Address changed while waiting");

        // ready to continue burst but wait HReady
        ;
        available_res = 1;
        @(negedge Hclk);
        // Trans now is SEQ but need to red the address it stopped in
        if (HTRANS !== 2'b11)
            $error("Should be SEQ while HREADY LOW no incremen in address");

        if (HADDR !== exp_addr)
            $error("Address stopped in changed");

        HReady = 1;

        repeat (5) begin

            exp_addr = exp_addr + 4;

            @(negedge Hclk);

            if (HTRANS !== 2'b11)
                $error("Expected SEQ");

            if (HADDR !== exp_addr)
                $error("Expected %h Got %h",exp_addr,HADDR);

        end

        // Finish burst
        send_data = 0;
        Burst_en  = 0;

        if (HADDR !== 32'h38)
            $error("Final address incorrect expected: %h Got:%h",exp_addr,HADDR);

        @(negedge Hclk);

        if (HTRANS !== 2'b00)
            $error("Burst did not terminate");


        $display("WRAP8 + BUSY test DONE");

    end

    endtask   

    // INCR4 followed immediately by INCR16
    task test_back_to_back_bursts;    
    begin
        reg [31:0] exp_addr;
        $display("\n========== INCR4 -> INCR16 Back-to-Back ==========");
        // First Burst : INCR4 stimulus
        Addr               = 32'h0000_1000;
        Data_size          = 3'b010;      // Word (4 bytes)
        send_data          = 1;
        req_data           = 0;
        Burst_en           = 1;
        Burst_length_known = 1;
        Burst_length       = 2'b01;       // INCR4
        inc_Nwrap          = 1;
        available_res      = 1;
        HReady             = 1;
        exp_addr = Addr;

        // Beat 1
        @(negedge Hclk);
        if (HTRANS != 2'b10)
            $error("Expected NONSEQ for first burst.");

        // Remaining 3 beats
        repeat (3) begin
            exp_addr = exp_addr + 4;

            @(negedge Hclk);

            if (HTRANS != 2'b11)
                $error("Expected SEQ during INCR4.");

            if (HADDR != exp_addr)
                $error("Address mismatch. Expected %h Got %h",
                        exp_addr,HADDR);
        end

        // Prepare next burst BEFORE previous finishes
        Addr         = 32'h0000_2000;
        Burst_length = 2'b11;         // INCR16
        //check avilabel next operatio
                if (next_op_avilable !== 1'b1)
            $error("[%0t] Reset Failed: next_op_available incorrect", $time);


        // Keep send_data and Burst_en asserted

        // First beat of second burst
        @(negedge Hclk);

        if (HTRANS != 2'b10)
            $error("Expected NONSEQ immediately after INCR4.");

        if (HADDR != 32'h0000_2000)
            $error("Incorrect start address for INCR16.");

        exp_addr = 32'h0000_2000;

        // Remaining 15 beats
        repeat (15) begin

            exp_addr = exp_addr + 4;

            @(negedge Hclk);

            if (HTRANS != 2'b11)
                $error("Expected SEQ during INCR16.");

            if (HADDR != exp_addr)
                $error("Address mismatch. Expected %h Got %h",
                        exp_addr,HADDR);

        end

        // Finish
        send_data = 0;
        Burst_en  = 0;

        @(negedge Hclk);

        if (HTRANS != 2'b00)
            $error("Expected IDLE after second burst.");

        $display("INCR4 -> INCR16 Back-to-Back DONE");

    end

    endtask

    // Back-to-Back SINGLE Read Test
    task test_back_to_back_single_reads;        
    begin        
        integer i;
        reg [31:0] addr [0:3];
        reg [31:0] expected_data [0:3];
        $display("\n========== Back-to-Back SINGLE Reads ==========");

        // Test vectors
        addr[0] = 32'h0000_1000;
        addr[1] = 32'h0000_2000;
        addr[2] = 32'h0000_3000;
        addr[3] = 32'h0000_4000;
        expected_data[0] = 32'h1111_AAAA;
        expected_data[1] = 32'h2222_BBBB;
        expected_data[2] = 32'h3333_CCCC;
        expected_data[3] = 32'h4444_DDDD;
    
        //stimulus
        req_data           = 1;
        send_data          = 0;          // Read operation
        Burst_en           = 0;          // SINGLE
        Burst_length_known = 1;
        Data_size          = 3'b010;
        available_res      = 1;
        HReady             = 1;

        // Execute four SINGLE reads
        for(i = 0; i < 4; i = i + 1) begin

            Addr   = addr[i];
            HRDATA = expected_data[i];

            @(negedge Hclk);

            // Should start with NONSEQ
            if (HTRANS !== 2'b10)
                $error("Transfer %0d : Expected NONSEQ", i);

            if (HADDR !== addr[i])
                $error("Transfer %0d : Address mismatch", i);

            // Data returned from slave
            if (RData !== expected_data[i])
                $error("Transfer %0d : Expected %h Got %h",
                        i,
                        expected_data[i],
                        RData);

        end

        // Finish the last transaction
        req_data = 0;

        @(negedge Hclk);

        if (HTRANS !== 2'b00)
            $error("Expected IDLE after last SINGLE transfer.");

        $display("Back-to-Back SINGLE Read Test DONE");

    end

    endtask


endmodule