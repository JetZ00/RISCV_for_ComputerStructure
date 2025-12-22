.include "dacio_def.s"
.include "wait.s"

.data
status: .word 0x80 

.text
	li t0, GPIOBASE
	li t1, 0xF0	
	sw t1, GPFSEL(t0)
	
	li s0, TIMERBASE
	lw s1, MTIME_LO(s0)
	lw s2, MTIME_HI(s0)
	
	addi t1, s1, 200
	
loop:	lw s1, MTIME_LO(s0)
	bge s1, t1, cambiarstatus
	j loop
	
cambiarstatus:
	la t2, status
	lw t3, (t2)  		# Carga estado actual
	li t1, 0x80
	beq t3, t1, encender1
	li t1, 0x10
	beq t3, t1, encender2
	li t1, 0x20
	beq t3, t1, encender3
	li t1, 0x40
	beq t3, t1, encender4
	
encender1:
	sw t1, GPCLR(t0)
	li t3, 0x10
	sw t3, GPSET(t0)
	j guardar
	
encender2:
	sw t1, GPCLR(t0)
	li t3, 0x20
	sw t3, GPSET(t0)
	j guardar
	
encender4:
	sw t1, GPCLR(t0)
	li t3, 0x80
	sw t3, GPSET(t0)
	j guardar
	
encender3:
	sw t1, GPCLR(t0)
	li t3, 0x40
	sw t3, GPSET(t0)
	
guardar:
	addi t1, s1, 200
	sw t3, (t2)
	j loop