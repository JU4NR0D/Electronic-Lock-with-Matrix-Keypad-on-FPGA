module Maquina_estados_contrasena (
    input clk,                      // No es el clk interno depende de teclado_4x4 (clk_muestreo)
    input tecla_pulsada,            // Viene del TOP (deteccion_interna_cable)
    input [3:0] codigo_tecla,       // Viene del TOP (codigo_interno_cable)
    output reg [3:0] leds_progreso, // 4 LEDs de progreso en LÓGICA INVERSA
    output reg clave_correcta       // 1 = Abre servo, 0 = Bloqueado
);

    // Definición de estados de control general se define localparam para que se queden como locales
	 // no se pueden modificar desde otro archivo como el que esté en top
    localparam INGRESANDO_DATOS = 2'b00,
               VERIFICAR        = 2'b01,
               DESBLOQUEADO     = 2'b10;

    reg [1:0] estado_actual = INGRESANDO_DATOS;
    reg [1:0] estado_siguiente;

    // Registros de memoria interna para guardar los 4 dígitos
    reg [3:0] digito_1, digito_2, digito_3, digito_4;
    reg [2:0] contador_teclas = 3'd0;

    // Detector de flancos síncrono
    reg tecla_pulsada_anterior;
    wire pulso_tecla;

    always @(posedge clk) begin
        tecla_pulsada_anterior <= tecla_pulsada;
    end
    assign pulso_tecla = (tecla_pulsada == 1'b1 && tecla_pulsada_anterior == 1'b0);

    // 1. Bloque Secuencial Principal: Control de Estados y Memoria
    always @(posedge clk) begin
        if (codigo_tecla == 4'hE && pulso_tecla) begin
            // El asterisco (*) actúa como un reset maestro en cualquier momento
            estado_actual   <= INGRESANDO_DATOS;
            digito_1        <= 4'h0;
            digito_2        <= 4'h0;
            digito_3        <= 4'h0;
            digito_4        <= 4'h0;
            contador_teclas <= 3'd0;
        end else begin
            estado_actual <= estado_siguiente;

            // Manejo del registro de desplazamiento e incremento de LEDs
            if (estado_actual == INGRESANDO_DATOS && pulso_tecla) begin
                digito_1 <= digito_2;
                digito_2 <= digito_3;
                digito_3 <= digito_4;
                digito_4 <= codigo_tecla; // El nuevo dígito entra silenciosamente
                
                contador_teclas <= contador_teclas + 1'b1;
            end
            
            // Si la verificación falló, limpiamos la memoria automáticamente en el siguiente ciclo
            if (estado_actual == VERIFICAR && estado_siguiente == INGRESANDO_DATOS) begin
                digito_1        <= 4'h0;
                digito_2        <= 4'h0;
                digito_3        <= 4'h0;
                digito_4        <= 4'h0;
                contador_teclas <= 3'd0;
            end
        end
    end

    // 2. Lógica Combinacional: Evaluación de Caminos (Seguridad Ciega)
    always @(*) begin
        estado_siguiente = estado_actual; // Por defecto se mantiene el estado
        
        case (estado_actual)
            INGRESANDO_DATOS: begin
                // Cuando se presiona el cuarto dígito, se pasa a el estado VERIFICAR
                if (contador_teclas == 3'd4) 
                    estado_siguiente = VERIFICAR;
            end

            VERIFICAR: begin
                // Evaluación estricta y simultánea de los 4 dígitos acumulados anteriormente
                if (digito_1 == 4'h1 && digito_2 == 4'h2 && digito_3 == 4'h3 && digito_4 == 4'h4)
                    estado_siguiente = DESBLOQUEADO; // Clave correcta -> Abre
                else
                    estado_siguiente = INGRESANDO_DATOS; // Clave incorrecta -> Reseteo automático
            end

            DESBLOQUEADO: begin
                // Se queda atrapado aquí (Abierto) hasta que el bloque secuencial detecte la tecla asterisco
                estado_siguiente = DESBLOQUEADO;
            end

            default: estado_siguiente = INGRESANDO_DATOS;
        endcase
    end

    // 3. Lógica Combinacional: Salidas Físicas (LÓGICA INVERSA en LEDs)
    always @(*) begin
        clave_correcta = 1'b0;
        
        case (estado_actual)
            INGRESANDO_DATOS: begin
                clave_correcta = 1'b0;
                case (contador_teclas)
                    3'd0:    leds_progreso = ~4'b0000; // 0 teclas: Todos apagados
                    3'd1:    leds_progreso = ~4'b0001; // 1 tecla: Prende LED 0
                    3'd2:    leds_progreso = ~4'b0011; // 2 teclas: Prende LED 0,1
                    3'd3:    leds_progreso = ~4'b0111; // 3 teclas: Prende LED 0,1,2
                    default: leds_progreso = ~4'b0000;
                endcase
            end

            VERIFICAR: begin
                // Mientras verifica mantiene momentáneamente los 4 leds encendidos
                leds_progreso = ~4'b1111;
                clave_correcta = 1'b0;
            end

            DESBLOQUEADO: begin
                leds_progreso = ~4'b1111; // Los 4 LEDs se quedan fijos encendidos porque fue correcta la contraseña
                clave_correcta = 1'b1;    // Mantiene la orden de apertura al servo
            end

            default: begin
                leds_progreso = ~4'b0000;
                clave_correcta = 1'b0;
            end
        endcase
    end

endmodule