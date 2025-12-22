.include "dacio_def.s"
.include "task.s"

.data
_led_status_: .word 0x00F 	# 0 Apagado, 1 Encendido

.text
main:

# -------- Prepara inicio del programa ---------------- 

	la t0, int_handle
	csrw t0, utvec		# csrw(CSR write) -> Escribir en registro CSR (Control Status Register)
		
	li t0, GPIOBASE  
	li t1, 0xFFFFFFF
	sw t1, GPFSEL(t0)	
	li t1, 0xF
	sw t1, GPSET(t0)	

# -------- Habilitación de interrupciones para boton D0: tres pasos (DOCUMENTACIÓN)----------
	
	# GPIEN Pin Interrupt Enable -> Habiltar interrupcion en GPIO para pin 28 (boton D0)
	
	# UIE User Interrupt Enable -> Configuración/Filtro de interrupción 
	#
	# por ejemplo:		Bit 8: 1 (¡Oído atento a señales externas!)
	# 			Resto de bits: 0 (Ignorar otros tipos de interrupciones)
	#
	# EN UIE -> 	USIE (Interrupcion Software) = Bit 0 0x0
	#		UTIE (Interrupcion temporizador/Reloj) = Bit 4 0x10
	#		UEIE (Interrupcion Externa/botones) = Bit 8 0x100 (este caso)
	#
	# csrs(CSR Set bits) CSRS es como una OR que no apaga
	
	# USTATUS User Status ->
	#
	#
	# EN USTATUS ->		UIE - Bit 0 -> 0x1 (ESCUCHAR INTERRUPCIONES)
	#				       0X0 ( NO ESCUCHAR INTERRUPCIONES)
	
# -------- Habilitación de interrupciones para boton D0: tres pasos (DESARROLLO)-------------

	
	li t1, 0x20000000    # Cambiar según si quiero D0, D1 y/o D2  
	sw t1, GPIEN(t0)
	
	li t1, 0x100
	csrs t1, uie
	
	
	li t1, 0x1
	csrs t1, ustatus 

	j task		      # Ejecuta el código principal 


# ------------ Rutina de tratamiento de la interrupción -----

int_handle:
	addi sp, sp, -16
	sw t0, 0(sp)
	sw t1, 4(sp) 
	sw t2, 8(sp)
	sw t3, 12(sp)
	
	li t0, GPIOBASE
	lw t1, GPFSEL(t0)
	li t2, 0xFFFFFFF
	or t1, t1, t2
	sw t1, GPFSEL(t0)
	li t2, 0xFFFFFFF
	sw t2, GPCLR(t0)
	
	# No tocar hasta aqui
	
	la t1, _led_status_
	lw t2, 0(t1)  		# Carga estado actual
	sw t2, GPSET(t0)	 
		
salir:	
	lw t2, 0(t1)
	li t3, 0xF00
	beq t2, t3, reset_status 	# Si 3 = 3 -> estado a 1
	slli t2, t2, 4 			# Estado 0xXFX -> 0xFXX 
	j procede
	
reset_status:
	srli t2, t2, 8
procede:
	sw t2, 0(t1)		# Actualiza estado	
	li t1, 0x20000000  
	sw t1, GPCEDS(t0) 	# Rearmar la interrupción en GPIO: Activar el bit asociado a la interrrupcion del boton D0 (bit 28) en GPDECS
	
	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	addi sp, sp, 16								
	uret
	
