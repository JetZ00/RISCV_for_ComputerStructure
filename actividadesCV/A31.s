.include "dacio_def.s"
.include "wait.s"

.text
	li t0, GPIOBASE
	li t1, 0xFFFFFFF
	sw t1, GPFSEL(t0)
	
	li s0, TIMERBASE
	lw s1, MTIME_LO(s0)
	lw s2, MTIME_HI(s0)
	
	li s3, 0		#Contador de las luces rojas encendidas
	li s5, 4
	
pool:	lw t1, GPLEV(t0)	# Comprobar que se pulsa

	# -------- Botón D0-------
	li t2, 0x10000000
	and t3, t1, t2
	bnez t3, leds
	
	# -------- Botón D1-------
	li t2, 0x20000000
	and t3, t1, t2
	bnez t3, sc
	
	# -------- Botón D2-------
	li t2, 0x40000000
	and t3, t1, t2
	bnez t3, apagar

	    
	j pool
	
leds:	li a0, 1000
	jal wait
	bge s3, s5, verde
	
	beqz s3, encender1
	li t1, 1
	beq s3, t1, encender2
	li t1, 2
	beq s3, t1, encender3
	li t1, 3
	beq s3, t1, encender4
	
encender1:
	li t1, RLED0
	sw t1, GPSET(t0)
	addi s3, s3, 1
	j leds
	
encender2:
	li t1, RLED1
	sw t1, GPSET(t0)
	addi s3, s3, 1
	j leds
	
encender3:
	li t1, RLED2
	sw t1, GPSET(t0)
	addi s3, s3, 1
	j leds
	
encender4:
	li t1, RLED3
	sw t1, GPSET(t0)
	addi s3, s3, 1
	j leds
	
verde:	li s3, 0	
	li t1, 0xF
	sw t1, GPCLR(t0)
	li t1, 0xF0
	sw t1, GPSET(t0)
	li a0, 3000
	jal wait
	sw t1, GPCLR(t0)
	j pool
	
sc:	li t1, 0xFFFFFFF
	sw t1, GPCLR(t0)
	li t1, 0x396D000
	sw t1, GPSET(t0)
	j pool
	
apagar:
	li t1, 0xFFFF000
	sw t1, GPCLR(t0)
	j pool
