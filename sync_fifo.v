// ===== Sync FIFO (depth 8, 8-bit data) =====
module sync_fifo #(parameter DEPTH=8, AW=3)(
  input clk, rst, wr_en, rd_en,
  input  [7:0] din,
  output reg [7:0] dout,
  output full, empty
);
  reg [7:0] mem [0:DEPTH-1];
  reg [AW:0] wr_ptr, rd_ptr;
  wire [AW-1:0] widx = wr_ptr[AW-1:0];
  wire [AW-1:0] ridx = rd_ptr[AW-1:0];
  assign empty = (wr_ptr == rd_ptr);
  assign full  = (wr_ptr[AW] != rd_ptr[AW]) && (widx == ridx);
  always @(posedge clk or posedge rst) begin
    if (rst) begin wr_ptr <= 0; rd_ptr <= 0; dout <= 0; end
    else begin
      if (wr_en && !full) begin mem[widx] = din; wr_ptr = wr_ptr + 1; end
      if (rd_en && !empty) begin dout = mem[ridx]; rd_ptr = rd_ptr + 1; end
    end
  end
endmodule

// ===== Testbench =====
module tb_fifo;
  reg clk=0, rst=1, wr_en=0, rd_en=0;
  reg [7:0] din=0;
  wire [7:0] dout;
  wire full, empty;
  integer i;
  sync_fifo dut(.clk(clk),.rst(rst),.wr_en(wr_en),.rd_en(rd_en),
                .din(din),.dout(dout),.full(full),.empty(empty));
  always #5 clk = ~clk;
  initial begin
    $dumpfile("fifo.vcd"); $dumpvars(0,tb_fifo);
    #12 rst = 0;
    for (i=0;i<8;i=i+1) begin
      @(negedge clk); din=i; wr_en=1;
      @(negedge clk); wr_en=0;
    end
    for (i=0;i<8;i=i+1) begin
      @(negedge clk); rd_en=1;
      @(negedge clk); rd_en=0;
    end
    #20; $finish;
  end
endmodule