module Slave_FPGA (
    input  wire CLK50,
    input  wire SCK,
    input  wire MOSI,
    output wire MISO,
    input  wire NSS,
    input  wire FPGA_RST,
    output wire LED0,
    output wire LED1,
    output wire LED2,
    output wire LED3
);

  parameter LED_ACTIVE_LOW = 1'b1;

  reg [1:0] sck_sync;
  reg [1:0] nss_sync;
  reg [1:0] mosi_sync;
  reg [7:0] rx_shift;
  reg [7:0] tx_shift;
  reg [3:0] rx_count;
  reg [3:0] led_state;
  reg       miso_reg;

  wire nss_level;
  wire mosi_level;
  wire sck_rise;
  wire sck_fall;
  wire nss_rise;
  wire nss_fall;
  wire [3:0] led_drive;
  wire [7:0] status_byte;

  assign nss_level = nss_sync[1];
  assign mosi_level = mosi_sync[1];

  assign sck_rise = (sck_sync == 2'b01);
  assign sck_fall = (sck_sync == 2'b10);
  assign nss_rise = (nss_sync == 2'b01);
  assign nss_fall = (nss_sync == 2'b10);

  assign led_drive = LED_ACTIVE_LOW ? ~led_state : led_state;
  assign status_byte = {4'h0, led_state};

  assign LED0 = led_drive[0];
  assign LED1 = led_drive[1];
  assign LED2 = led_drive[2];
  assign LED3 = led_drive[3];
  assign MISO = (nss_level == 1'b0) ? miso_reg : 1'b0;

  function [3:0] decode_led_byte;
    input [7:0] value;
    begin
      case (value)
        8'h00: decode_led_byte = 4'h0;
        8'h01: decode_led_byte = 4'h1;
        8'h02: decode_led_byte = 4'h2;
        8'h04: decode_led_byte = 4'h4;
        8'h08: decode_led_byte = 4'h8;
        8'h0F: decode_led_byte = 4'hF;
        default: decode_led_byte = led_state;
      endcase
    end
  endfunction

  always @(posedge CLK50 or negedge FPGA_RST) begin
    if (!FPGA_RST) begin
      sck_sync <= 2'b00;
      nss_sync <= 2'b11;
      mosi_sync <= 2'b00;
      rx_shift <= 8'h00;
      tx_shift <= 8'h00;
      rx_count <= 4'd0;
      led_state <= 4'h0;
      miso_reg <= 1'b0;
    end else begin
      sck_sync <= {sck_sync[0], SCK};
      nss_sync <= {nss_sync[0], NSS};
      mosi_sync <= {mosi_sync[0], MOSI};

      if (nss_fall) begin
        rx_shift <= 8'h00;
        rx_count <= 4'd0;
        tx_shift <= status_byte;
        miso_reg <= status_byte[7];
      end else if (nss_level == 1'b0) begin
        if (sck_rise) begin
          rx_shift <= {rx_shift[6:0], mosi_level};
          if (rx_count != 4'd8) begin
            rx_count <= rx_count + 1'b1;
          end
        end

        if (sck_fall) begin
          tx_shift <= {tx_shift[6:0], 1'b0};
          miso_reg <= tx_shift[6];
        end
      end

      if (nss_rise) begin
        if (rx_count == 4'd8) begin
          led_state <= decode_led_byte(rx_shift);
        end
      end
    end
  end

endmodule
