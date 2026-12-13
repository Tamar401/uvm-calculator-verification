
typedef enum logic [1:0] {
    OP_PLUS  = 2'b00,
    OP_MINUS = 2'b01,
    OP_MULT  = 2'b10,
    OP_DIV   = 2'b11
} oper_e;

module Calculator (
    input logic clk,
    input logic rst,
    input logic valid,
    input logic [31:0] operand1,
    input logic [31:0] operand2,
    input oper_e operator,
    output logic [31:0] result
);

    logic [31:0] next_result; 

    
    always_comb begin
        next_result = 0; 
        
        case (operator)
            OP_PLUS: begin
                next_result = operand1 + operand2;
            end
            
            OP_MINUS: begin
                if (operand2 > operand1) 
                    next_result = 0; 
                else 
                    next_result = operand1 - operand2;
            end
            
            OP_MULT: begin
                next_result = operand1 * operand2;
            end
            
            OP_DIV: begin
                if (operand2 == 0)
                    next_result = 0; 
                else
                    next_result = operand1 / operand2;
            end
        endcase
    end

   
    always @(negedge clk or posedge rst) begin
        if (rst) begin
            result <= 0; 
        end else begin
            if (valid) begin
                result <= next_result;
            end
        end
    end

endmodule
