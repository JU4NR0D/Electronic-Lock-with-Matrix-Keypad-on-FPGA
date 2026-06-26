module teclado_4x4 (
    input clk,                          // Reloj interno de la FPGA
    input [3:0] columnas_entrada,       // Columnas del teclado (Weak Pull-Up activado)
    output reg [3:0] filas_escaneo,     // Filas del teclado (Barrido activo en BAJO)
    output reg [3:0] codigo_binario,    // Salida para los 4 LEDs de datos
    output reg tecla_detectada,         // LED indicador al presionar una tecla
	 output clk_muestreo
);

    // 1. Divisor de frecuencia para el escaneo del teclado (aprox 1.5 kHz)
    reg [14:0] contador_reloj;
    always @(posedge clk) begin
        contador_reloj <= contador_reloj + 1'b1;
    end
    
    wire reloj_escaneo = contador_reloj[14]; 

    // 2. Máquina de estados para el escaneo de filas
    reg [1:0] estado = 2'b00;
    always @(posedge reloj_escaneo) begin
        case (estado)
            2'b00: begin filas_escaneo <= 4'b1110; estado <= 2'b01; end // Fila 1
            2'b01: begin filas_escaneo <= 4'b1101; estado <= 2'b10; end // Fila 2
            2'b10: begin filas_escaneo <= 4'b1011; estado <= 2'b11; end // Fila 3
            2'b11: begin filas_escaneo <= 4'b0111; estado <= 2'b00; end // Fila 4
        endcase
    end

    // Variables internas
    reg [3:0] codigo_interno;
    reg deteccion_interna;
    
    // Registro para estabilizar 
    reg [3:0] codigo_estable;
    reg deteccion_estable;
    reg bandera_presionado; // indica si se encuentra una tecla en la vuelta actual

    // 3. Decodificación combinacional (Mapeo de teclas)
    always @(*) begin
        deteccion_interna = 1'b0; 
        codigo_interno = 4'h0;
        case ({filas_escaneo, columnas_entrada})
            // --- Fila 1 ---
            8'b1110_1110: begin codigo_interno = 4'h1; deteccion_interna = 1'b1; end // 1
            8'b1110_1101: begin codigo_interno = 4'h2; deteccion_interna = 1'b1; end // 2
            8'b1110_1011: begin codigo_interno = 4'h3; deteccion_interna = 1'b1; end // 3
            8'b1110_0111: begin codigo_interno = 4'hA; deteccion_interna = 1'b1; end // A

            // --- Fila 2 ---
            8'b1101_1110: begin codigo_interno = 4'h4; deteccion_interna = 1'b1; end // 4
            8'b1101_1101: begin codigo_interno = 4'h5; deteccion_interna = 1'b1; end // 5
            8'b1101_1011: begin codigo_interno = 4'h6; deteccion_interna = 1'b1; end // 6
            8'b1101_0111: begin codigo_interno = 4'hB; deteccion_interna = 1'b1; end // B

            // --- Fila 3 ---
            8'b1011_1110: begin codigo_interno = 4'h7; deteccion_interna = 1'b1; end // 7
            8'b1011_1101: begin codigo_interno = 4'h8; deteccion_interna = 1'b1; end // 8
            8'b1011_1011: begin codigo_interno = 4'h9; deteccion_interna = 1'b1; end // 9
            8'b1011_0111: begin codigo_interno = 4'hC; deteccion_interna = 1'b1; end // C

            // --- Fila 4 ---
            8'b0111_1110: begin codigo_interno = 4'hE; deteccion_interna = 1'b1; end // *
            8'b0111_1101: begin codigo_interno = 4'h0; deteccion_interna = 1'b1; end // 0
            8'b0111_1011: begin codigo_interno = 4'hF; deteccion_interna = 1'b1; end // #
            8'b0111_0111: begin codigo_interno = 4'hD; deteccion_interna = 1'b1; end // D
            
            default: begin
                codigo_interno = 4'h0;
                deteccion_interna = 1'b0;
            end
        endcase
    end

    // 4. LÓGICA DE ALMACENAMIENTO (Sincronizada con el reloj de escaneo)
    // Esto evitará que la señal parpadee mientras se cambian las filas
    always @(posedge reloj_escaneo) begin
        if (estado == 2'b00) begin
            // Al inicio de una vuelta completa (Fila 1), se revisa
            deteccion_estable <= bandera_presionado;
            bandera_presionado <= 1'b0; // Reseteamos la bandera para la nueva vuelta
        end
        
        if (deteccion_interna == 1'b1) begin
            codigo_estable     <= codigo_interno; // Almacena el número de forma fija
            bandera_presionado <= 1'b1;           // Avisa que hay un dedo presionando
        end
    end

    // 5. Asignación final con lógica inversa para la FPGA
    always @(*) begin
        codigo_binario[3] = ~codigo_estable[0]; // Bit menos significativo (Derecha)
        codigo_binario[2] = ~codigo_estable[1];
        codigo_binario[1] = ~codigo_estable[2];
        codigo_binario[0] = ~codigo_estable[3]; // Bit más significativo (Izquierda)
        
        tecla_detectada = ~deteccion_estable;
    end
	 
	assign clk_muestreo = reloj_escaneo;
	
endmodule