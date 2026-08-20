module CU (
    input clk,
    input rst_n,
    input start_program,
    input next_op_available,
    input inerrupt_need_res,
    input stop_streaming,
    input [31:0] RData,
    output req_data,
    output send_data,
    output Burst_en,
    output Burst_length_known,
    output inc_Nwrap,
    output [1:0] Burst_length,
    output [2:0] Data_size,
    output [31:0] Addr,
    output [31:0] Data,
    output avilable_res,
    output stop_burst
);
    //The instruction got from reg file
    wire [75:0] instruction;

    //--------------------------------------------------
    // Command Reg File
    //--------------------------------------------------
    Command_Register_File RF (
        .start_program(start_program),
        .next_op_available(next_op_available),
        .clk(clk),
        .rst_n(rst_n),
        .instruction(instruction)
    );

    //--------------------------------------------------
    // Command Decoder
    //--------------------------------------------------
    Command_Decoder DEC (
        .start_program(start_program),
        .instruction(instruction),
        .req_data(req_data),
        .send_data(send_data),
        .Burst_en(Burst_en),
        .Burst_length_known(Burst_length_known),
        .inc_Nwrap(inc_Nwrap),
        .Burst_length(Burst_length),
        .Data_size(Data_size),
        .Addr(Addr),
        .Data(Data)
    );

    assign avilable_res = ~inerrupt_need_res;
    assign stop_burst = stop_streaming;

endmodule