.include "dacio_def.s"
.include "task.s"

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
	
	li t1, 0xFFF
	sw t1, GPSET(t0)
	
	j task		      # Ejecuta el código principal 
	
int_handle:
	addi sp, sp, -16	      # Incrementamos la pila y  guardamos registros temporales en la pila
	sw t0, 0(sp)
	sw t1, 4(sp) 
	sw t2, 8(sp)
	sw t3, 12(sp)
	
	li t0, GPIOBASE
	lw t1, GPFSEL(t0)
#####################################################
	lw t1, GPEDS(t0)	# Comprobar que se pulsa

	# -------- Botón D0 (rojo) --------
	li t2, 0x10000000
	and t3, t1, t2
	bnez t3, rojo
	
	# -------- Botón D1 (verde) -------
	li t2, 0x20000000
	and t3, t1, t2
	bnez t3, verde
	
	# -------- Botón D2 (azul) --------
	li t2, 0x40000000
	and t3, t1, t2
	bnez t3, azul
	
azul:	
	li t1, 0x00000F00      # apagar azules
    	sw t1, GPCLR(t0)

    	li t1, 0x000000FF      # encender rojos + verdes
    	sw t1, GPSET(t0)
	j salir

	
verde:	 
	li t1, 0x000000F0      # apagar verdes
   	sw t1, GPCLR(t0)

  	li t1, 0x00000F0F      # encender rojos + azules
   	sw t1, GPSET(t0)
	j salir
	
rojo:	
	li t1, 0x0000000F      # apagar rojos
    	sw t1, GPCLR(t0)

    	li t1, 0x00000FF0      # encender verdes + azules
    	sw t1, GPSET(t0)
    	
  salir:
	li t1, 0x70000000  
	sw t1, GPCEDS(t0) 	# Rearmar la interrupción en GPIO: Activar el bit asociado a la interrrupcion de todos los botones en GPDECS
	
	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	addi sp, sp, 16								
	uret
