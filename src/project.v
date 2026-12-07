/*
 * Copyright (c) 2026
Cuauhtemoc Aguilera
Fabian Escalante 
Luis-Manuel Rico  
Gabriela De-La-Fuente
Juan-Pablo Garcia
Pedro Nunez
ITESO

 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// ============================================================
// TINY TAPEOUT SUPER TOP
// ============================================================

module tt_um_RingOsc_GF180_Clocks (

    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,

    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,

    input  wire ena,
    input  wire clk,
    input  wire rst_n

);


   // Bidirectional IOs configured as Outputs
    assign uio_oe  = 8'b11111111;

    // --------------------------------------------------------
    // Unused inputs
    // --------------------------------------------------------

    wire _unused = &{ui_in[7:6], uio_in, ena, 1'b0 };


    
    // --------------------------------------------------------
    // Ring oscillator Based on GF180 Standar Cells
    // N must be odd.
    // --------------------------------------------------------

    Ring_Oscillator_Top RO_Top_inst (.clock(clk), .reset_n(rst_n),
	.RO_enable_a(ui_in[1]), .RO_enable_b(ui_in[0]),
    	.sel_a(ui_in[3]), .sel_b(ui_in[2]),
	.all_off(ui_in[5]), .all_on(ui_in[4]),
	.freq_1(uo_out[0]), .freq_2(uo_out[1]), .freq_3(uo_out[2]), .freq_4(uo_out[3]),
	.Freq_Divided(uio_out),
	.clock_100KHz(uo_out[4]),.clock_10KHz(uo_out[5]),
	.clock_1KHz(uo_out[6]), .clock_1Hz(uo_out[7])
    	 );

    
endmodule


module Ring_Oscillator_Top(
    input wire clock,
    input wire reset_n,
    input wire RO_enable_a,
    input wire RO_enable_b,
    input wire sel_a,
    input wire sel_b,
    input wire all_off,
    input wire all_on,
    output wire freq_1,
    output wire freq_2,
    output wire freq_3,
    output wire freq_4,
    output wire [7:0] Freq_Divided,
    output wire clock_100KHz,
    output wire clock_10KHz,
    output wire clock_1KHz,
    output wire clock_1Hz
    );
   
   wire [3:0] T_w;
   wire freq_1_w, freq_2_w, freq_3_w, freq_4_w;
   wire mux_y_w;  
   
   assign freq_1 = freq_1_w;
   assign freq_2 = freq_2_w;
   assign freq_3 = freq_3_w;
   assign freq_4 = freq_4_w;
   
   One_Hot_On_Off One_Hot_On_Off_i (.a(RO_enable_a), .b(RO_enable_b),
                                    .all_on(all_on), .all_off(all_off), .T(T_w)    ); 
   
   Ring_Oscillator_GF180 #(.N(71))RO_71S_i (.en(T_w[0]), .RO_out(freq_1_w) );
   
   Ring_Oscillator_GF180 #(.N(141))RO_141S_i (.en(T_w[1]), .RO_out(freq_2_w) );
   
   Ring_Oscillator_GF180 #(.N(281))RO_281S_i (.en(T_w[2]), .RO_out(freq_3_w) );
   
   Ring_Oscillator_GF180 #(.N(561))RO_561S_i (.en(T_w[3]), .RO_out(freq_4_w) );
   
   
   MUX_4_1_1 Mux_4_1_1_i (.d0(freq_1_w), .d1(freq_2_w), .d2(freq_3_w), .d3(freq_4_w),
                           .SEL({sel_a, sel_b}), .y(mux_y_w)    ); 
                           

    Counter_M256  Counter_M256_i (.clk(mux_y_w), .rst_n(reset_n), .enable(1'b1), .Q(Freq_Divided)     );
    
    clock_divider clock_divider_i (.clock(clock), .reset_n(reset_n), .enable(1'b1),
                                   .fo_100KHz(clock_100KHz), .fo_10KHz(clock_10KHz),
                                   .fo_1KHz(clock_1KHz), .fo_1Hz(clock_1Hz) );
                                                              
endmodule


// ============================================================
// PARAMETRIZABLE RING OSCILLATOR
// Direct instantiation of GF180MCU standard cells
// ============================================================

module Ring_Oscillator_GF180 #(
    parameter integer N = 3
) (
    input  wire en,
    output wire RO_out
);

    // Internal ring nodes
     (* keep = "true" *)
    wire [N-1:0] RO_w;

    // --------------------------------------------------------
    // Stage 0: Physical NAND2 cell
    // --------------------------------------------------------

    (* keep = "true" *)
    gf180mcu_fd_sc_mcu7t5v0__nand2_1 u_nand_enable (
        .A1 (RO_w[N-1]),
        .A2 (en),
        .ZN (RO_w[0])
    );

    // --------------------------------------------------------
    // Stages 1 to N-1: Physical inverter cells
    // --------------------------------------------------------

    genvar k;

    generate

        for (k = 1; k < N; k = k + 1) begin : GEN_RING

            (* keep = "true" *)
            gf180mcu_fd_sc_mcu7t5v0__inv_1 u_inv (
                .I  (RO_w[k-1]),
                .ZN (RO_w[k])
            );

        end

    endgenerate

    // --------------------------------------------------------
    // Ring oscillator output
    // --------------------------------------------------------

    assign RO_out = RO_w[N-1];

endmodule



//////////////////////////

module One_Hot_On_Off (
    input  wire a,
    input  wire b,
    input  wire all_on,
    input  wire all_off,
    output reg  [3:0] T
);

always @(*) begin

    if (all_off) begin
        T = 4'b0000;
    end
    else if (all_on) begin
        T = 4'b1111;
    end
    else begin
        case ({a,b})
            2'b00: T = 4'b0001;
            2'b01: T = 4'b0010;
            2'b10: T = 4'b0100;
            2'b11: T = 4'b1000;
        endcase
    end

end

endmodule


///////////////////
module MUX_4_1_1(
    input  wire d0,
    input  wire d1,
    input  wire d2,
    input  wire d3,
    input  wire [1:0] SEL,
    output wire  y
    );
    
assign y =  (SEL==2'b00)?d0:
            (SEL==2'b01)?d1:
            (SEL==2'b10)?d2:
            (SEL==2'b11)?d3:1'b0;
    
endmodule


//////////////////

module Counter_M256 (
    input wire clk,
    input wire rst_n,
    input wire enable,
    output reg [7:0] Q
    );
  
   
  always @(posedge clk, negedge rst_n)
  begin
    if (rst_n == 1'b0)
        Q <= 8'b0000_000;
    else 
        if (enable)
                begin 
                Q <= Q + 1'b1;
                
                end 
                
         else
                Q <= Q;
                
    end
  
endmodule


////////////////////////



module clock_divider (
    input  wire clock,
    input  wire reset_n,
    input  wire enable,

    output reg  fo_100KHz,
    output reg  fo_10KHz,
    output reg  fo_1KHz,
    output reg  fo_1Hz
);

    // Contadores independientes
    reg [7:0]  cnt_250;
    reg [11:0] cnt_2500;
    reg [14:0] cnt_25000;
    reg [24:0] cnt_25000000;

    always @(posedge clock or negedge reset_n) begin

        if (!reset_n) begin

            cnt_250        <= 8'd0;
            cnt_2500       <= 12'd0;
            cnt_25000      <= 15'd0;
            cnt_25000000   <= 25'd0;

            fo_100KHz <= 1'b0;
            fo_10KHz  <= 1'b0;
            fo_1KHz   <= 1'b0;
            fo_1Hz    <= 1'b0;

        end
        else if (enable) begin

            // ------------------------------------
            // 100 kHz: toggle cada 250 ciclos
            // ------------------------------------
            if (cnt_250 == 8'd249) begin
                cnt_250  <= 8'd0;
                fo_100KHz <= ~fo_100KHz;
            end
            else begin
                cnt_250 <= cnt_250 + 1'b1;
            end

            // ------------------------------------
            // 10 kHz: toggle cada 2,500 ciclos
            // ------------------------------------
            if (cnt_2500 == 12'd2499) begin
                cnt_2500 <= 12'd0;
                fo_10KHz <= ~fo_10KHz;
            end
            else begin
                cnt_2500 <= cnt_2500 + 1'b1;
            end

            // ------------------------------------
            // 1 kHz: toggle cada 25,000 ciclos
            // ------------------------------------
            if (cnt_25000 == 15'd24999) begin
                cnt_25000 <= 15'd0;
                fo_1KHz <= ~fo_1KHz;
            end
            else begin
                cnt_25000 <= cnt_25000 + 1'b1;
            end

            // ------------------------------------
            // 1 Hz: toggle cada 25,000,000 ciclos
            // ------------------------------------
            if (cnt_25000000 == 25'd24999999) begin
                cnt_25000000 <= 25'd0;
                fo_1Hz <= ~fo_1Hz;
            end
            else begin
                cnt_25000000 <= cnt_25000000 + 1'b1;
            end

        end

    end

endmodule



