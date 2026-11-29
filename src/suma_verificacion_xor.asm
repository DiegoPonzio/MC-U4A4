; ==============================================================================
; NOMBRE DE LA RUTINA : SUMAVERIF
; FUNCION             : Calcula la suma de verificacion (checksum LRC) de una
;                       serie de bytes mediante la operacion logica O-Exclusiva
;                       (XOR) sucesiva entre todos sus elementos.
; ENTRADAS            : [201h] -> Longitud de la serie de datos (N bytes).
;                       [202h] -> Direccion inicial de la serie de datos.
; SALIDAS             : [200h] -> Resultado final de la suma de verificacion.
; REGISTROS USADOS    : AX (AL), BX, CX
; ==============================================================================

SUMAVERIF:                          ; Etiqueta de inicio / punto de entrada de la subrutina
    MOV   CH, 0                     ; 1. Pone en 0 la parte alta de CX para asegurar conteo limpio de 16 bits
    MOV   CL, [201]                 ; 2. Carga en CL la longitud de la serie almacenada en la direccion 201h
    MOV   BX, 200                   ; 3. Inicializa el puntero BX en la direccion 200h (nota: deberia ser 202h)
    MOV   AL, [BX]                  ; 4. Carga en el acumulador AL el primer dato apuntado por BX
SUMAO:                              ; Etiqueta de retorno para el bucle de calculo XOR
    INC   BX                        ; 5. Incrementa BX en 1 para apuntar al siguiente byte en memoria
    XOR   AL, [BX]                  ; 6. Aplica operacion XOR bit a bit entre AL y el contenido de [BX]
    DEC   CX                        ; 7. Decrementa en 1 el contador de elementos restantes
    LOOP  SUMAO                     ; 8. Decrementa CX y salta a SUMAO si CX != 0 (nota: produce doble decremento junto con linea 7)
    MOV   [200], AL                 ; 9. Almacena la suma de verificacion final en la localidad 200h
    RET                             ; 10. Retorna el control al programa principal que invoco la rutina