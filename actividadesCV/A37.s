.include "dacio_def.s"
.include "task.s"

.data
seg_izq: .word 0x00001000, 0x00002000, 0x00004000, 0x00008000, 0x00010000, 0x00020000, 0x00040000
seg_der: .word 0x00100000, 0x00200000, 0x00400000, 0x00800000, 0x01000000, 0x02000000, 0x04000000

.text
	li t0, GPIOBASE
	
	li t1, 0x0FFFFFFF
	sw t1, GPFSEL(t0)
	sw t1, GPCLR(t0)
	
	li t1, 0x111
	sw t1, GPSET(t0)
	
	# Punteros y contadores
    	la s0, seg_izq     # puntero izquierda
    	la s1, seg_der     # puntero derecha
    	li s2, 0           # contador izq
    	li s3, 0           # contador der
    	
pool:	lw t3, GPLEV(t0)	# Comprobar que se pulsa

	# -------- Botón D2--------
	li t4, 0x40000000	
	bge t3, t4, apagar
	
	# -------- Botón D1--------
	li t4, 0x20000000	
	bge t3, t4, der
	
	# -------- Botón D0--------
	li t4, 0x10000000	
	blt t3, t4, pool
	
izq:
	li t2, 7
	bge s2, t2, pool
	lw t3, (s0)
	sw t3, GPSET(t0)
	addi s0, s0, 4
	addi s2, s2, 1
	j soltar

der:
	li t2, 7
	bge s3, t2, pool
	lw t3, 0(s1)
	sw t3, GPSET(t0)
	addi s1, s1, 4
	addi s3, s3, 1
	j soltar

apagar:
	li t3, 0x0FFFF000
	sw t3, GPCLR(t0)
	la s0, seg_izq
	la s1, seg_der
	li s2, 0
	li s3, 0

soltar:	lw t3, GPLEV(t0)	# Comprobar que se suelta
	li t4, 0x10000000
	bge t3, t4, soltar
	j pool