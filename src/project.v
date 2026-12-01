`default_nettype none

module tt_um_CONTADOR_BASYS2 (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,

    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,

    input  wire ena,
    input  wire clk,
    input  wire rst_n
);

    wire reset_manual = ui_in[0];   // 1 = reinicia a 0
    wire direccion    = ui_in[1];   // 1 = sube, 0 = baja

    reg [3:0] cuenta;

    // Contador ascendente/descendente: avanza en cada flanco del reloj externo
    always @(posedge clk) begin
        if (!rst_n || reset_manual)
            cuenta <= 4'd0;
        else if (direccion)
            cuenta <= cuenta + 4'd1;
        else
            cuenta <= cuenta - 4'd1;
    end

    // Decodificador hex a 7 segmentos (orden GFEDCBA, activo en 0, como en la Basys)
    reg [6:0] segmentos;

    always @(*) begin
        case (cuenta)
            4'h0: segmentos = 7'b1000000;
            4'h1: segmentos = 7'b1111001;
            4'h2: segmentos = 7'b0100100;
            4'h3: segmentos = 7'b0110000;
            4'h4: segmentos = 7'b0011001;
            4'h5: segmentos = 7'b0010010;
            4'h6: segmentos = 7'b0000010;
            4'h7: segmentos = 7'b1111000;
            4'h8: segmentos = 7'b0000000;
            4'h9: segmentos = 7'b0010000;
            4'hA: segmentos = 7'b0001000;
            4'hB: segmentos = 7'b0000011;
            4'hC: segmentos = 7'b1000110;
            4'hD: segmentos = 7'b0100001;
            4'hE: segmentos = 7'b0000110;
            4'hF: segmentos = 7'b0001110;
            default: segmentos = 7'b1111111;
        endcase
    end

    // TT: segmentos activos en 1, a = uo[0] ... g = uo[6], dp = uo[7]
    assign uo_out = {1'b0, ~segmentos};

    // 4 bits hacia el DAC en uio[3:0]
    assign uio_out = {4'b0000, cuenta};
    assign uio_oe  = 8'b0000_1111;

    wire _unused = &{ena, uio_in, ui_in[7:2], 1'b0};

endmodule

`default_nettype wire


