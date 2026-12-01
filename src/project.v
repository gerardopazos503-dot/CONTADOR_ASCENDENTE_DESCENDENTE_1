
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

    wire reset_manual;
    wire direccion;

    assign reset_manual = ui_in[0];
    assign direccion    = ui_in[1];

    reg [25:0] div_cont;
    reg tick_1hz;

    reg [3:0] cuenta;

    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            div_cont <= 26'd0;
            tick_1hz <= 1'b0;
        end else if (reset_manual) begin
            div_cont <= 26'd0;
            tick_1hz <= 1'b0;
        end else if (ena) begin
            if (div_cont == 26'd49999999) begin
                div_cont <= 26'd0;
                tick_1hz <= 1'b1;
            end else begin
                div_cont <= div_cont + 1'b1;
                tick_1hz <= 1'b0;
            end
        end else begin
            tick_1hz <= 1'b0;
        end
    end


    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cuenta <= 4'd0;
        end else if (reset_manual) begin
            cuenta <= 4'd0;
        end else if (ena && tick_1hz) begin
            if (direccion)
                cuenta <= cuenta + 1'b1;
            else
                cuenta <= cuenta - 1'b1;
        end
    end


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

    assign uo_out[6:0] = ~segmentos;


    assign uo_out[7] = 1'b0;


    assign uio_out[3:0] = cuenta;
    assign uio_out[7:4] = 4'b0000;

    // Habilitar solamente los cuatro pines del DAC
    assign uio_oe = 8'b00001111;

    // Entradas y bits reservados sin utilizar
    wire unused;
    assign unused = &{uio_in, ui_in[7:2]};

endmodule

`default_nettype wire


