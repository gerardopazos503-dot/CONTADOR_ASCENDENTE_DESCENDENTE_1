`default_nettype none

module tt_um_CONTADOR_BASYS2 (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

    // Divisor de 50 MHz a 1 Hz (50,000,000 ciclos = 1 segundo)
    parameter [25:0] DIV_MAX = 26'd49999999;

    // Entradas de control
    wire enable    = ui_in[0];
    wire direccion = ui_in[1];
    wire seg_bajo  = ui_in[2];
    wire rapido    = ui_in[3];

    reg [25:0] div_cont;
    reg        tick_1hz;
    reg [3:0]  cuenta;

    // 1. Generador de pulso de 1 segundo
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            div_cont <= 26'd0;
            tick_1hz <= 1'b0;
        end else if (!enable) begin
            div_cont <= 26'd0;
            tick_1hz <= 1'b0;
        end else if (div_cont == DIV_MAX) begin
            div_cont <= 26'd0;
            tick_1hz <= 1'b1;
        end else begin
            div_cont <= div_cont + 1'b1;
            tick_1hz <= 1'b0;
        end
    end

    // 2. Contador ascendente / descendente de 4 bits
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cuenta <= 4'd0;
        else if (enable && (rapido || tick_1hz)) begin
            if (direccion)
                cuenta <= cuenta + 1'b1;   // Ascendente (0 -> F)
            else
                cuenta <= cuenta - 1'b1;   // Descendente (F -> 0)
        end
    end

    // 3. Decodificador hexadecimal a 7 segmentos (tabla de la Basys 2: '0' = encendido)
    //    orden de bits: {g,f,e,d,c,b,a}
    reg [6:0] seg_n;
    always @(*) begin
        case (cuenta)
            4'h0: seg_n = 7'b1000000;
            4'h1: seg_n = 7'b1111001;
            4'h2: seg_n = 7'b0100100;
            4'h3: seg_n = 7'b0110000;
            4'h4: seg_n = 7'b0011001;
            4'h5: seg_n = 7'b0010010;
            4'h6: seg_n = 7'b0000010;
            4'h7: seg_n = 7'b1111000;
            4'h8: seg_n = 7'b0000000;
            4'h9: seg_n = 7'b0010000;
            4'hA: seg_n = 7'b0001000;
            4'hB: seg_n = 7'b0000011;
            4'hC: seg_n = 7'b1000110;
            4'hD: seg_n = 7'b0100001;
            4'hE: seg_n = 7'b0000110;
            default: seg_n = 7'b0001110;   // F
        endcase
    end

    // Salidas del display: la polaridad se elige con ui[2]; el punto decimal queda apagado
    assign uo_out[6:0] = seg_bajo ? seg_n : ~seg_n;
    assign uo_out[7]   = seg_bajo;

    // Salidas binarias para el DAC externo
    assign uio_out[3:0] = cuenta;
    assign uio_out[7:4] = 4'b0000;
    assign uio_oe       = 8'b00001111;

    wire _unused = &{ena, uio_in, ui_in[7:4], 1'b0};

endmodule

`default_nettype wire
