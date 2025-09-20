// RTL: Half Adder

module halfAdder (
    input  wire A,     // First input
    input  wire B,     // Second input
    output wire Sum,   // Sum output
    output wire Carry  // Carry output
);
    assign Sum   = A ^ B;   // XOR for Sum
    assign Carry = A & B;   // AND for Carry
endmodule
