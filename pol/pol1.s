# Ejercicio 1 Polling -> Número de grupo en display 7 seg
.include "dacio_def.s"

.text
	li t0,GPIOBASE
	
	# Un 1 en el 7SEG IZQ
	li t1, 0x03F06000
	sw t1, GPFSEL(t0)
	sw t1, GPSET(t0)