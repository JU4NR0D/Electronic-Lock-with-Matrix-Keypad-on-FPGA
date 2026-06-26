module control_pwm_servo (
    input clk,               // Reloj interno de la FPGA
    input posicion_abierto,  // Viene de la maquina de estados: 1 = Abre (90°), 0 = Cierra (0°)
    output reg servo_pwm     // Pin físico que va hacia el cable naranja del servo
);

    // 1. Contador para generar el periodo de 20 ms necesario apara servo SG90
    reg [19:0] contador_tiempo = 20'd0;

    always @(posedge clk) begin
        if (contador_tiempo < 20'd999999)
            contador_tiempo <= contador_tiempo + 1'b1;
        else
            contador_tiempo <= 20'd0; // Reinicia cada 20 ms
    end

    // 2. Definición de los anchos de pulso en ciclos de reloj de 50 MHz
    // 1 ms (para 0°)  = 0.001 s * 50,000,000 Hz = 50,000 ciclos.
    // 2 ms (para 90°) = 0.002 s * 50,000,000 Hz = 100,000 ciclos.
    reg [19:0] ancho_pulso;

    always @(*) begin
        if (posicion_abierto == 1'b1)
            ancho_pulso = 20'd100000; // Registro para 90°
        else
            ancho_pulso = 20'd50000;  // Registro para 0°
    end

    // 3. Comparador digital para generar la forma de onda PWM física
    always @(*) begin
        if (contador_tiempo < ancho_pulso)
            servo_pwm = 1'b1; // Mantiene la señal en ALTO al inicio del ciclo
        else
            servo_pwm = 1'b0; // Cae a BAJO el resto de los 20 ms
    end

endmodule