module Command_Register_File(
    input start_program,
    input next_op_available,
    input clk,
    input rst_n,
    output [75:0]  instruction
);

    reg [75:0] mem [0:15];
    reg [4:0] pointer;
    reg [75:0] current_instruction;
    reg [75:0] next_instruction;
    
  
wire [3:0]addr_comb;
integer i;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        pointer <= 0;
        for (i = 0; i < 16; i = i +1)begin
            mem[i] <= 0;
        end
    end
    else if (pointer == 15) begin
        pointer <= pointer;
    end
    else if (!start_program) begin
        pointer <= addr_comb;
    end
end

assign addr_comb = (pointer == 16)?         pointer :
                    (next_op_available)?     (pointer + 1) : pointer ;

assign instruction = mem[addr_comb];
endmodule