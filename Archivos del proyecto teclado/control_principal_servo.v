module control_principal_servo (
    input clk,                          // Reloj interno FPGA
    input [3:0] columnas_entrada,       // Pines físicos de entrada (columnas Teclado)
    output [3:0] filas_escaneo,         // Pines físicos de salida (filas Teclado)
    output [3:0] codigo_binario,        // Conexión física a los 4 LEDs de datos del teclado
    output tecla_detectada,             // Conexión física al LED indicador de tecla hundida
    output [3:0] leds_progreso,         // Conexión física a los 4 LEDs de progreso de la clave
    output servo_pwm                    // Pin físico de salida de control para el servomotor
);

    // Cables internos de interconexión del sistema
    wire [3:0] codigo_interno_cable;
    wire deteccion_interna_cable;
    wire clk_lento_cable;
    wire clave_correcta_cable;

    // =========================================================================
    // 1. CONEXIÓN DEL MÓDULO DEL TECLADO SECUENCIAL
    // =========================================================================
    teclado_4x4 mi_teclado (
        .clk(clk),
        .columnas_entrada(columnas_entrada),
        .filas_escaneo(filas_escaneo),
        .codigo_binario(codigo_binario),
        .tecla_detectada(tecla_detectada),
        .clk_muestreo(clk_lento_cable) // Exporta el reloj de escaneo sincronizado
    );
 
    // Desinversión estricta de las salidas para que la FSM reciba los bits sin la negación anterior del teclado
    assign codigo_interno_cable[0] = ~codigo_binario[3];
    assign codigo_interno_cable[1] = ~codigo_binario[2];
    assign codigo_interno_cable[2] = ~codigo_binario[1];
    assign codigo_interno_cable[3] = ~codigo_binario[0];
    
    // Desinversión del estado de presión: 1 = Dedo apoyado / 0 = Suelto
    assign deteccion_interna_cable = ~tecla_detectada;

    // =========================================================================
    // 2. CONEXIÓN DE LA MÁQUINA DE ESTADOS COMPLETA
    // =========================================================================
    Maquina_estados_contrasena mi_fsm (
        .clk(clk_lento_cable), // Sincronizada con el ritmo lento del teclado
        .tecla_pulsada(deteccion_interna_cable),
        .codigo_tecla(codigo_interno_cable),
        .leds_progreso(leds_progreso), 
        .clave_correcta(clave_correcta_cable) // Avisa el éxito de la contraseña
    );

    // =========================================================================
    // 3. CONEXIÓN DEL MÓDULO GENERADOR DE PWM
    // =========================================================================
    control_pwm_servo mi_pwm (
        .clk(clk),                          // Necesita los 50 MHz para en el módulo pasar a los 20ms
        .posicion_abierto(clave_correcta_cable), // Recibe la orden de la máquina de estados
        .servo_pwm(servo_pwm)               // Envía la onda cuadrada hacia el pin de la tarjeta
    );

endmodule