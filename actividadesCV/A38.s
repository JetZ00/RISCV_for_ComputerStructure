.include "dacio_def.s"
.include "task.s"

.data
seg_izq: .word 0x00001000, 0x00002000, 0x00004000, 0x00008000, 0x00010000, 0x00020000, 0x00040000
seg_der: .word 0x00100000, 0x00200000, 0x00400000, 0x00800000, 0x01000000, 0x02000000, 0x04000000

.text
# -------- Prepara incio del programa ---------------- 
	la t0, int_handle
	csrw t0, utvec    	# Dirección manejador de interrupcion
		
	li t0, GPIOBASE  
	li t1, 0x0FFFFFFF	# configura pines de leds como salida y pines de botones como entrada
	sw t1, GPFSEL(t0)
	
	li t1, 0x70000000     
	sw t1, GPIEN(t0)      # Habiltar interrupcion en GPIO para todos los pines
	
	li t1, 0x00000100	# habilitar interrupciones externas en modeo usuario (bit 8 de uie)
	csrs t1, uie
	
	li t1, 0x00000001     # Habilitar interrupciones globales en modo usuario (bit 0 de ustatus)
	csrs t1, ustatus 
	
	li t1, 0xFFFF000
	sw t1, GPCLR(t0)
	
	li t1, 0x111
	sw t1, GPSET(t0)
	
	# Punteros y contadores
    	la s0, seg_izq     # puntero izquierda
    	la s1, seg_der     # puntero derecha
    	li s2, 0           # contador izq
    	li s3, 0           # contador der
   
  main_loop:
    j main_loop
	
int_handle:
	addi sp, sp, -16	      # Incrementamos la pila y  guardamos registros temporales en la pila
	sw t0, 0(sp)
	sw t1, 4(sp) 
	sw t2, 8(sp)
	sw t3, 12(sp)
	
	li t0, GPIOBASE
#####################################################
	lw t1, GPEDS(t0)	# Comprobar que se pulsa

	# -------- Botón D0--------
	li t2, 0x10000000
	and t3, t1, t2
	bnez t3, izq
	
	# -------- Botón D1------
	li t2, 0x20000000
	and t3, t1, t2
	bnez t3, der
	
	# -------- Botón D2--------
	li t2, 0x40000000
	and t3, t1, t2
	bnez t3, apagar
	
izq:
	li t2, 7
	bge s2, t2, salir
	lw t3, (s0)
	sw t3, GPSET(t0)
	addi s0, s0, 4
	addi s2, s2, 1
	j salir

der:
	li t2, 7
	bge s3, t2, salir
	lw t3, 0(s1)
	sw t3, GPSET(t0)
	addi s1, s1, 4
	addi s3, s3, 1
	j salir

apagar:
	li t3, 0x0FFFF000
	sw t3, GPCLR(t0)
	la s0, seg_izq
	la s1, seg_der
	li s2, 0
	li s3, 0
    	
salir:	li t1, 0x70000000  
	sw t1, GPCEDS(t0) 	# Rearmar la interrupción en GPIO: Activar el bit asociado a la interrrupcion de todos los botones en GPDECS
	
	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	addi sp, sp, 16								
	uret
