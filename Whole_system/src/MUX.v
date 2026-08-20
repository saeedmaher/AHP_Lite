module MUX #(parameter WIDTH = 32) (
    input [WIDTH-1:0] Data_S1,
    input [WIDTH-1:0] Data_S2,
    input sel,
    output [WIDTH-1:0] Data_M
);

    assign Data_M = (sel)? Data_S2 : Data_S1;
    
endmodule