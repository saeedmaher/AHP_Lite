module Beat_counter (
    input [1:0] limit,
    input inc,
    input rstn,
    input clk,
    input start_beat,
    output done
);

    reg [3:0] boundry;
    reg [3:0] count;
    reg [1:0] limit_reg;
    
    always @(posedge clk) begin
        limit_reg <= limit;
    end
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            count <= 0;
        end
        else if (start_beat) begin
            count <= 0;
        end
        else if (inc) begin
            count <= count + 1;
        end
    end

    assign done = (count == boundry)? 1:0;

    always @(*) begin
        case(limit_reg)

            2'b00: boundry = 0;
            2'b01: boundry = 3;
            2'b10: boundry = 7;
            2'b11: boundry = 15;

        endcase
    end

    
endmodule