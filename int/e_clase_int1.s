# Tratamos interrución del boton DO para encender y apagar el led rojo
.include "dacio_def.s"
.include "task.s"

.data
_led_status_: .word 0x00000000 	# 0 Apagado, 1 Encendido

.text
main:

# -------- Prepara incio del programa ---------------- 

	la t0, int_handle
	csrw t0, utvec    	# Dirección manejador de interrupcion
		
	li t0, GPIOBASE  
	li t1, 0x0FFFFFFF	# configura pines de leds como salida y pines de botones como entrada
	sw t1, GPFSEL(t0)
	
	li t1, 0x00000001	# Apaga el primer LED rojo
	sw t1, GPCLR(t0)	

# -------- Habilitación de interrupciones para boton D0: tres pasos 

	li t1, 0x10000000     
	sw t1, GPIEN(t0)      # Habiltar interrupcion en GPIO para pin 28 (boton D0)
	
	li t1, 0x00000100     # habilitar interrupciones externas en modeo usuario (bit 8 de uie)
	csrs t1, uie
	
	li t1, 0x00000001     # Habilitar interrupciones globales en modo usuario (bit 0 de ustatus)
	csrs t1, ustatus 

	j task		      # Ejecuta el código principal 


# ------------ Rutina de tratamiento de la interrupción -----

int_handle:
	addi sp, sp, -16	      # Incrementamos la pila y  guardamos registros temporales en la pila
	sw t0, 0(sp)
	sw t1, 4(sp) 
	sw t2, 8(sp)
	sw t3, 12(sp)
	
	li t0, GPIOBASE
	lw t1, GPFSEL(t0)
	li t2, 0x00000001
	or t1, t1, t2		# Dejamos la configuración que hubiera en GPSEL y añadimos pin de red rojo
	sw t1, GPFSEL(t0)
	
	li t1, 0x00000001  	# Actuar sobre led rojo
	la t2, _led_status_
	lw t3, (t2)  		# Carga estado actual
	xori t3, t3, 1  	# Modifica estado
	bnez t3, encender
	sw t1, GPCLR(t0)
	j salir
encender:
	sw t1, GPSET(t0)	 
		
salir:	sw t3, (t2)		# Actualiza estado	

	li t1, 0x10000000  
	sw t1, GPCEDS(t0) 	# Rearmar la interrupción en GPIO: Activar el bit asociado a la interrrupcion del boton D0 (bit 28) en GPDECS
	
	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	addi sp, sp, 16								
	uret
	
