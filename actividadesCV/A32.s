.include "dacio_def.s"
.include "wait.s"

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
	
	li s3, 0		#Contador de las luces rojas encendidas
	li s5, 4
	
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
	bnez t3, apagar
	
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
	j salir
	
sc:	li t1, 0xFFFFFFF
	sw t1, GPCLR(t0)
	li t1, 0x396D000
	sw t1, GPSET(t0)
	j salir
	
apagar:
	li t1, 0xFFFF000
	sw t1, GPCLR(t0)

salir:	li t1, 0x70000000  
	sw t1, GPCEDS(t0) 	# Rearmar la interrupción en GPIO: Activar el bit asociado a la interrrupcion de todos los botones en GPDECS
	
	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	addi sp, sp, 16								
	uret