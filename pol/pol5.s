.include "dacio_def.s"

.data
__digitos__: .byte 0b00111111, 0b00000110, 0b01011011, 0b01001111, 0b01100110, 0b01101101, 0b01111101, 0b00000111, 0b01111111, 0b01101111, 0, 0

	
.text
	
		li t0, GPIOBASE
		li t1, 0xFFFFFFF
		sw t1, GPFSEL(t0)
		sw t1, GPCLR(t0)

		
		li s0, 0	# Unidades
		li s1, 0	# Decenas
		li s2, 9	# Comparador
		
		j confirmadoB1  # Inicializar a 00 (luego se va al Loop automaticamente)
		
loop:		# LOOP Pulsado de Botones
		lw t2, GPLEV(t0)
		mv t4, t2		# Copiar GPLEV
		li t3, 0x10000000
		and t2, t2, t3
		beqz t2, posibleB1
		j posibleB0
		
posibleB1: 	li t3, 0x20000000
		and t4, t4, t3
		beqz t4, loop
		j confirmadoB1
		# Fin LOOP Pulsado de Botones
		
posibleB0:	# Pulso Primario B0 (es necesario verificar FIN de pulsado B0)
		lw t2, GPLEV(t0)
		li t3, 0x10000000
		and t2, t2, t3
		beqz t2, confirmadoB0 	# Verificar hasta que se termine de pulsar
		j posibleB0

confirmadoB0:	# Añadir a un Contador el Número
		# ¿Como se cuando pasa a 10,20,30,etc..?
		# Pues si s0 es 9 (cambia la decena)
		bne s2, s0, sigue
		# ¿Y s1, es 9?
		beq s2, s1, confirmadoB1
		# Es s0=9 Y s1!=9 -> X-0
		li s0, 0
		# Es s0=9 Y s1 != 9 -> X+1-0
		addi s1, s1, 1
		j mostrar
		
		# Es s0 !=9
sigue:		addi s0, s0, 1

mostrar:	li t1, 0XFFFFFFF	
		sw t1, GPCLR(t0)
		
		la a0, __digitos__
		# Unidades
		add s4, a0, s0
		lb s5, 0(s4)
		slli s5, s5, 20 #S5 esta listo para imprimir
		# Decenas 
		add s4, a0, s1
		lb s6, 0(s4)
		slli s6, s6, 12
		
		or t1, s6, s5
		sw t1, GPSET(t0)
		
		j loop	
		
confirmadoB1: 	li s0, 0
		li s1, 0
		j mostrar
		
	# DOC:
#	t0 - GPIOBASE
#	t1 - Directorio 0xFFFFFFF / Usos de pines GPIO
#	t2 - GPLEV B0
#	t3 - Comparador B0/B1
#	t4 - GPLEV B1
#	s0 - Unidades
#	s1 - Decenas 
# 	s2 - Comparador (9)
#	a0 - __digitos__
