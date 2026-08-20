module Command_Decoder(
    input start_program,
    input [75:0] instruction,
    output reg req_data,
    output reg send_data,
    output reg Burst_en,
    output reg Burst_length_known,
    output reg inc_Nwrap,
    output reg [1:0] Burst_length,
    output reg [2:0] Data_size,
    output [31:0] Addr,
    output [31:0] Data
);

wire [3:0] opcode;
wire [1:0] size;
wire [1:0] burst;
wire [3:0] length;

assign opcode = instruction[75:72];
assign size   = instruction[71:70];
assign burst  = instruction[69:68];
assign length = instruction[67:64];

assign Addr = instruction[63:32];
assign Data = instruction[31:0];

always @(*) begin
    req_data = 0;
    send_data = 0;
    Burst_en = 0;
    Burst_length_known = 0;
    inc_Nwrap = 1;
    Burst_length = 2'b00;
    Data_size = {1'b0,size};
    
    if (start_program) begin
        req_data = 0;
        send_data = 0;    
    end
    else begin
        case(opcode)
        // Write in single transaction
        4'h1:
        begin
            send_data = 1;
        end
        // Read in single transaction
        4'h2:
        begin
            req_data = 1;
        end
        // Write in burst
        4'h3:
        begin
            send_data = 1;
            Burst_en = 1;
            case(burst)
                // Undefined INCR
                2'b01:
                begin
                    Burst_length_known = 0;
                    inc_Nwrap = 1;
                end
                // WRAP
                2'b10:
                begin
                    Burst_length_known = 1;
                    inc_Nwrap = 0;
                end
                // Defined INCR
                2'b11:
                begin
                    Burst_length_known = 1;
                    inc_Nwrap = 1;
                end
                default: Burst_length_known = 0;
            endcase

        end
        // Read in burst
        4'h4:
        begin
            req_data = 1;
            Burst_en = 1;
            case(burst)
                // Undefined INCR
                2'b01:
                begin
                    Burst_length_known = 0;
                    inc_Nwrap = 1;
                end
                // WRAP
                2'b10:
                begin
                    Burst_length_known = 1;
                    inc_Nwrap = 0;
                end
                // Defined INCR
                2'b11:
                begin
                    Burst_length_known = 1;
                    inc_Nwrap = 1;
                end
                default: Burst_length_known = 0;
            endcase
        end
    endcase
    end
    case(length)
        1 : Burst_length = 2'b00;
        4 : Burst_length = 2'b01;
        8 : Burst_length = 2'b10;
        15: Burst_length = 2'b11;
        default: Burst_length = 2'b00;
    endcase
end

endmodule