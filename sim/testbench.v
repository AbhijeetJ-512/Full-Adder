`timescale 1ns/1ps
// sim/testbench.v - Full adder functional simulation
module tb;
  reg a, b, cin;
  wire sum, cout;

  fullAdder uut(.A(a), .B(b), .Cin(cin), .Sum(sum), .Cout(cout));

  integer i;
  initial begin
    $dumpfile("sim/waveform.vcd");
    // Optionally uncomment for post-layout timing if SDF available:
    // $sdf_annotate("design.sdf", uut);
    $dumpvars(0, tb);
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, cin} = i;
      #10;
    end
    $finish;
  end
endmodule
