// RTL: Full Adder

module fullAdder (
    input  wire A,      // First input
    input  wire B,      // Second input
    input  wire Cin,    // Carry-in
    output wire Sum,    // Sum output
    output wire Cout    // Carry-out
);

    wire sum1, carry1, carry2;

    // First half adder
    halfAdder HA1 (
        .A(A),
        .B(B),
        .Sum(sum1),
        .Carry(carry1)
    );

    // Second half adder
    halfAdder HA2 (
        .A(sum1),
        .B(Cin),
        .Sum(Sum),
        .Carry(carry2)
    );

    // Final carry
    assign Cout = carry1 | carry2;

endmodule
