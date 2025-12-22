.include "dacio_def.s"
.include "task.s"

.data
status: .word 0x80          

.text
main:

# -------- Prepara incio del programa ---------------- 
	la t0, int_handle
	csrw t0, utvec    	# Dirección manejador de interrupcion
		
	li t0, GPIOBASE  
	li t1, 0x0FFFFFFF	# configura pines de leds como salida y pines de botones como entrada
	sw t1, GPFSEL(t0)
	
	li t4, 0xF0	# t4 = leds verdes
	sw t4, GPCLR(t0)

# -------- Habilitación de interrupciones para boton D0: tres pasos 

	li t1, 0x00000010     # habilitar interrupciones externas en modeo usuario (bit 8 de uie)
	csrs t1, uie
	
	li t1, 0x00000001     # Habilitar interrupciones globales en modo usuario (bit 0 de ustatus)
	csrs t1, ustatus 
	
	
##---------ESTABLECEMOS EL TIMER Y ALARMAS
	li t0, TIMERBASE
	lw t1, MTIME_LO(t0)	#Guardamos el valor de la parte baja del timer
	lw t2, MTIME_HI(t0)	#Guardamos el valor de la parte alta del timer 
	addi t3, t1, 200
	bgtu t3, t1, nocarry
nocarry:
	li t4, 0xFFFFFFFF	#Cargamos en s4 el mayor valor de 32 bits posibles
	sw t4, MTIMECMP_HI(t0)	#Almacenamos  dicho valor en la parte alta del comparador del TIMER
	sw t3, MTIMECMP_LO(t0)	#Almacenamos en la parte baja del comparador, la parte baja calculada en s3
	sw t2, MTIMECMP_HI(t0)	#Almzcemos en la parte alta del comparador, la parte alta calculada en s2
	
	j task		      # Ejecuta el código principal 

# ------------ Rutina de tratamiento de la interrupción -----
int_handle:
	addi sp, sp, -16	      # Incrementamos la pila y  guardamos registros temporales en la pila
	sw t0, 0(sp)
	sw t1, 4(sp) 
	sw t2, 8(sp)
	sw t3, 12(sp)
	
######## PROGRAMA
	li t0, GPIOBASE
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
	j rearmar_int
	
encender2:
	sw t1, GPCLR(t0)
	li t3, 0x20
	sw t3, GPSET(t0)
	j rearmar_int
	
encender4:
	sw t1, GPCLR(t0)
	li t3, 0x80
	sw t3, GPSET(t0)
	j rearmar_int
	
encender3:
	sw t1, GPCLR(t0)
	li t3, 0x40
	sw t3, GPSET(t0)
	
	
rearmar_int:	sw t3, (t2)
	li t0, TIMERBASE	# Programar el disparo del timer
	lw t1, MTIME_LO(t0)
	lw t2, MTIME_HI(t0)
	addi t3, t1, 200	# Espera 2 segundos
	bgtu t3, t1, nocarry2
	addi t2, t2, 1
nocarry2:
	li t4, 0xffffffff
	sw t4, MTIMECMP_HI(t0)
	sw t3, MTIMECMP_LO(t0)
	sw t2, MTIMECMP_HI(t0)
	

#####################################################
salir:
	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	addi sp, sp, 16								
	uret
	
