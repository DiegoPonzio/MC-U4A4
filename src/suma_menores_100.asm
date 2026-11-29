.MODEL SMALL
.STACK 100h

.DATA
    ; Tabla fuente disponible en otra area de memoria para cargarla (Paso 4)
    DATOS_ORIGEN DB 45, 120, 80, 15, 200, 99, 100, 10, 250, 5
    LONGITUD     DB 10
    
    ; Mensajes para mostrar resultados (Paso 11)
    MSG_SUMA     DB 13, 10, 'Suma total (< 100): $'
    MSG_CORR     DB 13, 10, 'Datos correctos:    $'
    MSG_DESC     DB 13, 10, 'Datos descartados:  $'

.CODE
MAIN PROC
    ; Inicializar segmento de datos
    MOV AX, @DATA
    MOV DS, AX
    
    ; --- PASO 4: Ingresar la tabla de datos en las localidades indicadas ---
    MOV AL, LONGITUD
    MOV DS:[0201h], AL          ; Guardar longitud en localidad 201h
    
    LEA SI, DATOS_ORIGEN        ; Puntero a datos fuente
    MOV DI, 0202h               ; Direccion destino inicial (202h)
    MOV CL, DS:[0201h]
    MOV CH, 00h
CARGAR_TABLA:
    MOV AL, [SI]
    MOV DS:[DI], AL             ; Cargar dato en memoria [202h..20Bh]
    INC SI
    INC DI
    LOOP CARGAR_TABLA

    ; --- PASO 1: Invocar rutina desde el programa principal ---
    CALL RUTINA_SUMA_MENORES_100

    ; --- PASO 12: Fin del programa principal ---
    MOV AH, 4Ch
    INT 21h
MAIN ENDP

; ======================================================================
; SUBRUTINA: Calcula suma de valores < 100, cuenta validos y descartados
; ======================================================================
RUTINA_SUMA_MENORES_100 PROC
    ; --- PASO 2 y 3: Definir e inicializar variables en 0 ---
    MOV BYTE PTR DS:[0200h], 00h   ; Suma en localidad 200h = 0
    MOV BYTE PTR DS:[0198h], 00h   ; Cantidad de datos correctos (198h) = 0
    MOV BYTE PTR DS:[0199h], 00h   ; Cantidad de datos descartados (199h) = 0
    XOR BX, BX                     ; BX llevara la suma total de 16 bits (por si > 255)

    ; --- PASO 5: Configurar contador (CX) y puntero inicial ---
    MOV CL, DS:[0201h]             ; Cargar longitud de la tabla desde 201h
    MOV CH, 00h                    ; Asegurar CX = longitud exacta
    MOV SI, 0202h                  ; Inicio de la tabla de datos en 202h

    JCXZ FIN_RECORRIDO             ; Si longitud es 0, saltar ciclo

    ; --- PASO 6: Recorrer la tabla ---
CICLO_TABLA:
    MOV AL, DS:[SI]                ; Leer elemento actual de la tabla

    ; --- PASO 7: Verificar si el dato es menor a 100 ---
    CMP AL, 100                    ; Comparar dato actual con 100
    JAE DATO_DESCARTADO            ; Si AL >= 100 (Above or Equal), descartar

DATO_CORRECTO:
    ; --- PASO 8: Sumar el dato y contabilizar como correcto ---
    ADD DS:[0200h], AL             ; Acumular suma en localidad 200h
    MOV AH, 00h
    ADD BX, AX                     ; Acumular en BX (16 bits) para impresion precisa
    INC BYTE PTR DS:[0198h]        ; Incrementar contador de correctos en 198h
    JMP SIGUIENTE_ELEMENTO

DATO_DESCARTADO:
    INC BYTE PTR DS:[0199h]        ; Incrementar contador de descartados en 199h

SIGUIENTE_ELEMENTO:
    ; --- PASO 9 y 10: Actualizar puntero/contador y verificar fin ---
    INC SI                         ; Apuntar a la siguiente localidad de memoria
    LOOP CICLO_TABLA               ; Decrementa CX; si CX != 0, vuelve a CICLO_TABLA

FIN_RECORRIDO:
    ; --- PASO 11: Mostrar resultados en pantalla ---
    ; 1. Mostrar Suma Total
    LEA DX, MSG_SUMA
    MOV AH, 09h
    INT 21h
    MOV AX, BX                     ; Pasar suma total a AX para imprimir
    CALL IMPRIMIR_NUM

    ; 2. Mostrar Cantidad de Datos Correctos
    LEA DX, MSG_CORR
    MOV AH, 09h
    INT 21h
    MOV AL, DS:[0198h]
    MOV AH, 00h
    CALL IMPRIMIR_NUM

    ; 3. Mostrar Cantidad de Datos Descartados
    LEA DX, MSG_DESC
    MOV AH, 09h
    INT 21h
    MOV AL, DS:[0199h]
    MOV AH, 00h
    CALL IMPRIMIR_NUM

    RET                            ; Retornar al programa principal
RUTINA_SUMA_MENORES_100 ENDP

; Rutina auxiliar para imprimir numeros enteros (0 - 65535) en decimal
IMPRIMIR_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV CX, 0
    MOV BX, 10
DIVIDIR:
    XOR DX, DX
    DIV BX                         ; AX / 10 -> Cociente en AX, Residuo en DX
    PUSH DX                        ; Guardar digito en pila
    INC CX
    CMP AX, 0
    JNE DIVIDIR

MOSTRAR_DIGITOS:
    POP DX
    ADD DL, 30h                    ; Convertir a caracter ASCII
    MOV AH, 02h
    INT 21h
    LOOP MOSTRAR_DIGITOS

    POP DX
    POP CX
    POP BX
    POP AX
    RET
IMPRIMIR_NUM ENDP

END MAIN