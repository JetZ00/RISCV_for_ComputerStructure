.include "dacio_def.s"

.text
	li t0, GPIOBASE
	li t1, 0xFFF
	sw t1, GPFSEL(t0)
	sw t1, GPCLR(t0)
	sw t1, GPSET(t0)
	
	# Direccion LED
	li t2, 0xF
	li t3, 0xF0
	li t4, 0xF00
	
	# Estado LED
	li a1, 1
	li a2, 1
	li a3, 1
	
	# Temporizadores
	li s0, TIMERBASE
	lw s1, MTIME_LO(s0)	
	addi s2,s1,500		# s2 Temporizador Rojo
	addi s3,s1,700		# s3		  Verde
	addi s4,s1,900		# s4		  Azul
	
	# Ejecucion del Programa Principal
	
	
	loop:	lw s1, MTIME_LO(s0)
		bgeu s1,s2, jRojo
		bgeu s1,s3, jVerde
		bgeu s1,s4, jAzul
		j loop
	
	jRojo:	addi s2,s1,500
		sw t2, GPCLR(t0)
		xori a1, a1, 1
		beqz a1, sRojo
		sw t2, GPSET(t0)
	sRojo:	j loop
	
	jVerde:	addi s3,s1,700
		sw t3, GPCLR(t0)
		xori a2, a2, 1
		beqz a2, sVerde
		sw t3, GPSET(t0)
	sVerde:	j loop
	
	jAzul:	addi s4,s1,900
		sw t4, GPCLR(t0)
		xori a3, a3, 1
		beqz a3, sAzul
		sw t4, GPSET(t0)
	sAzul:	j loop
	
