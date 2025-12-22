.include "dacio_def.s"

.text
			li t0, GPIOBASE
			li t1, 0xF		# Puertos 28,29 -> ENTRADA (0)	0,1,2,3 -> SALIDA(1)
			sw t1, GPFSEL(t0)	# Chequea 0,1,2,3 como SALIDA
		
	encendido: 	lw t2, GPLEV(t0)	# Chequea si se ha pulsado
			li t3, 0x10000000 	# COMPROBADOR Encender LEDS (Puerto 28 -B0)
			and t2, t2, t3		# Si t2 AND t3 (t2-1 t3-1 -> t2-1)
			beqz t2, encendido	# Si es 0 LOOP -> POLLING (Iteracion hasta que salga)
			sw t1, GPSET(t0)	# Encendido de LEDs	
			
	 apagado:	lw t2, GPLEV(t0)	# Chequea si se ha pulsado
			li t3, 0x20000000 	# COMPROBADOR Apagado LEDS (Puerto 29 -B1)
			and t2, t2, t3		# Si t2 AND t3 (t2-1 t3-1 -> t2-1)
			beqz t2, apagado	# Si es 0 LOOP -> POLLING (Iteracion hasta que salga)
			sw t1, GPCLR(t0)	# Apagado de LEDs
		
	
			jal encendido		# Nunca termina
	
	
