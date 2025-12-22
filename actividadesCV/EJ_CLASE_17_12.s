.include "dacio_def.s"

.data
seg_izq: .word 0x00020000, 0x00010000, 0x00008000, 0x00004000, 0x00002000, 0x00001000
seg_der: .word 0x02000000, 0x01000000, 0x00800000, 0x00400000, 0x00200000, 0x00100000
timer: .word 1000
status: .word 0x0

.text
# -------- Prepara incio del programa ---------------- 
	la t0, int_handle
	csrw t0, utvec    	# Dirección manejador de interrupcion
		
	li t0, GPIOBASE  
	li t1, 0x0FFFFFFF	# configura pines de leds como salida y pines de botones como entrada
	sw t1, GPFSEL(t0)
	
	li t1, 0x70000000     
	sw t1, GPIEN(t0)      # Habiltar interrupcion en GPIO para todos los pines
	
	li t1, 0x00000110	# habilitar interrupciones externas en modeo usuario (bit 8 de uie)
	csrs t1, uie
	
	li t1, 0x00000001     # Habilitar interrupciones globales en modo usuario (bit 0 de ustatus)
	csrs t1, ustatus 
	
	li t0, TIMERBASE
	lw t1, MTIME_LO(t0)	#Guardamos el valor de la parte baja del timer
	lw t2, MTIME_HI(t0)	#Guardamos el valor de la parte alta del timer 
	addi t3, t1, 2000
	bgtu t3, t1, nocarry
	addi t2, t2, 1
nocarry:
	li t5, 0xFFFFFFFF	#Cargamos en s4 el mayor valor de 32 bits posibles
	sw t5, MTIMECMP_HI(t0)	#Almacenamos  dicho valor en la parte alta del comparador del TIMER
	sw t3, MTIMECMP_LO(t0)	#Almacenamos en la parte baja del comparador, la parte baja calculada en s3
	sw t2, MTIMECMP_HI(t0)	#Almzcemos en la parte alta del comparador, la parte alta calculada en s2
	
	li s3, 0		#Contador de las luces rojas encendidas
	li s5, 4
	
	la s0, seg_izq     # puntero izquierda
    	la s1, seg_der     # puntero derecha
    	li s2, 0           # contador izq
    	li s4, 0           # contador der
    	li s6, 0
	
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
	bnez t3, leds
	
	# -------- Botón D1------
	li t2, 0x20000000
	and t3, t1, t2
	bnez t3, sc
	
	# -------- Botón D2--------
	li t2, 0x40000000
	and t3, t1, t2
	bnez t3, acelera
	
leds:	la t3, status
	lw t1, (t3)
	li t2, 0xF0
	beq t1, t2, apagar_verde
	bge s3, s5, verde
	
	beqz s3, encender1
	li t1, 1
	beq s3, t1, encender2
	li t1, 2
	beq s3, t1, encender3
	li t1, 3
	beq s3, t1, encender4
	
encender1:
	la t1, timer
	lw t2, (t1)
	li t3, 1000
	sw t3, (t1)
	li t1, RLED0
	sw t1, GPSET(t0)
	addi s3, s3, 1
	j rearmar_int
	
encender2:
	li t1, RLED1
	sw t1, GPSET(t0)
	addi s3, s3, 1
	j rearmar_int
	
encender3:
	li t1, RLED2
	sw t1, GPSET(t0)
	addi s3, s3, 1
	j rearmar_int
	
encender4:
	li t1, RLED3
	sw t1, GPSET(t0)
	addi s3, s3, 1
	j rearmar_int
	
verde:	
	li s3, 0	
	li t1, 0xF
	sw t1, GPCLR(t0)
	sw t2, GPSET(t0)
	sw t2, (t3)
	la t1, timer
	lw t2, (t1)
	li t3, 3000
	sw t3, (t1)
	j rearmar_int
	
apagar_verde:	
	sw t2, GPCLR(t0)
	la t1, timer
	lw t2, (t1)
	li t3, 1000
	sw t3, (t1)
	j ruedas
	
reset_ruedas:
	la s0, seg_izq     # puntero izquierda
    	la s1, seg_der     # puntero derecha
    	li s2, 0           # contador izq
    	li s6, 0
	
ruedas:	
	li t2, 6
	bge s2, t2, reset_ruedas
	li t1, 0x0FFFF000
	sw t1, GPCLR(t0)
	lw t3, (s0)
	sw t3, GPSET(t0)
	lw t3, 0(s1)
	sw t3, GPSET(t0)
	addi s0, s0, 4
	addi s1, s1, 4
	addi s2, s2, 1

	j rearmar_int
	
sc:	li t1, 0x0FFFF000
	sw t1, GPCLR(t0)
	
	bnez s6, reset_ruedas
	li t1, 0x396D000
	sw t1, GPSET(t0)
	li s6, 1
	j rearmar_int
	
acelera:
	la t1, timer
	lw t4, (t1)
	addi t5, t4, -50
	beqz t5, ruedas
	sw t5, (t1)
	j ruedas

rearmar_int:	
	la t1, timer
	lw t4, (t1)

	li t1, 0x70000000  # Rearmar la interrupción en GPIO: Activar el bit asociado a la interrrupcion de todos los botones en GPDECS
	sw t1, GPCEDS(t0)
	
	li t0, TIMERBASE	# Programar el disparo del timer
	lw t1, MTIME_LO(t0)
	lw t2, MTIME_HI(t0)
	add t3, t1, t4		# Espera x segundos
	bgtu t3, t1, nocarry2
	addi t2, t2, 1
nocarry2:
	li t5, 0xffffffff
	sw t5, MTIMECMP_HI(t0)
	sw t3, MTIMECMP_LO(t0)
	sw t2, MTIMECMP_HI(t0)
	
salir:	
	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	addi sp, sp, 16								
	uret
