`timescale 1ns/1ps

module tb_Slave_FPGA;

  reg  CLK50;
  reg  SCK;
  reg  MOSI;
  reg  NSS;
  reg  FPGA_RST;
  wire MISO;
  wire LED0;
  wire LED1;
  wire LED2;
  wire LED3;

  reg [7:0] rx_byte;
  integer i;

  Slave_FPGA dut (
      .CLK50(CLK50),
      .SCK(SCK),
      .MOSI(MOSI),
      .MISO(MISO),
      .NSS(NSS),
      .FPGA_RST(FPGA_RST),
      .LED0(LED0),
      .LED1(LED1),
      .LED2(LED2),
      .LED3(LED3)
  );

  always #10 CLK50 = ~CLK50;

  task spi_transfer_byte;
    input [7:0] tx_byte;
    output [7:0] out_byte;
    begin
      out_byte = 8'h00;
      NSS = 1'b0;
      #80;
      for (i = 7; i >= 0; i = i - 1) begin
        MOSI = tx_byte[i];
        #80;
        SCK = 1'b1;
        #120;
        out_byte[i] = MISO;
        SCK = 1'b0;
        #80;
      end
      NSS = 1'b1;
      #200;
    end
  endtask

  initial begin
    CLK50 = 1'b0;
    SCK = 1'b0;
    MOSI = 1'b0;
    NSS = 1'b1;
    FPGA_RST = 1'b0;

    #200;
    FPGA_RST = 1'b1;
    #200;

    spi_transfer_byte(8'h01, rx_byte);
    if (rx_byte !== 8'h00) $display("FAIL: rx1=%02h", rx_byte);
    if ({LED3, LED2, LED1, LED0} !== 4'b1110) $display("FAIL: led1=%b", {LED3, LED2, LED1, LED0});

    spi_transfer_byte(8'h02, rx_byte);
    if (rx_byte !== 8'h01) $display("FAIL: rx2=%02h", rx_byte);
    if ({LED3, LED2, LED1, LED0} !== 4'b1101) $display("FAIL: led2=%b", {LED3, LED2, LED1, LED0});

    spi_transfer_byte(8'h0F, rx_byte);
    if (rx_byte !== 8'h02) $display("FAIL: rx3=%02h", rx_byte);
    if ({LED3, LED2, LED1, LED0} !== 4'b0000) $display("FAIL: led3=%b", {LED3, LED2, LED1, LED0});

    $display("TB DONE");
    #200;
    $finish;
  end

endmodule
