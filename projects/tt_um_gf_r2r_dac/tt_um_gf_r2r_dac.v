`default_nettype none

// just a stub to keep the Tiny Tapeout tools happy

module tt_um_gf_r2r_dac (
    input  wire       VGND,
    input  wire       VDPWR,
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    inout  wire [7:0] ua, // analog pins
    input  wire       ena,      // will go high when the design is enabled
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
    
    wire [7:0] r2r_out;
    wire       vco_vdd;     // VCO supply, switched by vco_pwr_sw

    r2r_dac_control r2r_dac_control(
        .clk(clk),                  // expect a 10M clock
        .n_rst(rst_n),
        .ext_data(uio_in[0]),       // if this is high, then DAC data comes from ui_in[7:0]
        .load_divider(uio_in[1]),   // load value set on data to the clock divider
        .data(ui_in),               // connect to ui_in[7:0]
        .r2r_out(r2r_out),          // 8 bit out to the R2R DAC
        .cnt_zero(uo_out[2]),
        .VDD(VDPWR),
        .VSS(VGND)
        );

    r2r r2r(
        .b0(r2r_out[0]),
        .b1(r2r_out[1]),
        .b2(r2r_out[2]),
        .b3(r2r_out[3]),
        .b4(r2r_out[4]),
        .b5(r2r_out[5]),
        .b6(r2r_out[6]),
        .b7(r2r_out[7]),
        .out(ua[3]),
        .VGND(VGND)
        );

    // Quadrature VCO by Sylvain Munaut (github.com/smunaut/tt_tnt_gf_vco, ttgf0p3), on its original pins.
    // Powered through a header switch: uio_in[2] = 1 runs it.
    vco_pwr_sw vco_pwr_sw(
        .VDD(VDPWR),
        .VSS(VGND),
        .en(uio_in[2]),
        .vdd_sw(vco_vdd)
        );

    vco vco(
        .GND(VGND),
        .VDD(vco_vdd),
        .ctrl(ua[2]),
        .out_0(uo_out[0]),
        .out_90(ua[1]),
        .out_180(ua[0]),
        .out_270(uo_out[1])
        );

    // ties for the unused outputs and the output enables
    assign uo_out[3] = VGND;
    assign uo_out[4] = VGND;
    assign uo_out[5] = VGND;
    assign uo_out[6] = VGND;
    assign uo_out[7] = VGND;

    assign uio_out[0] = VGND;
    assign uio_out[1] = VGND;
    assign uio_out[2] = VGND;
    assign uio_out[3] = VGND;
    assign uio_out[4] = VGND;
    assign uio_out[5] = VGND;
    assign uio_out[6] = VGND;
    assign uio_out[7] = VGND;

    assign uio_oe[0] = VGND;
    assign uio_oe[1] = VGND;
    assign uio_oe[2] = VGND;
    assign uio_oe[3] = VGND;
    assign uio_oe[4] = VGND;
    assign uio_oe[5] = VGND;
    assign uio_oe[6] = VGND;
    assign uio_oe[7] = VGND;

endmodule
