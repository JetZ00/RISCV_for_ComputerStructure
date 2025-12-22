# Ejemplo de interrupción con timer: parpaedo de led con interruociones
.include "dacio_def.s"
.include "task.s"

.data
_led_status_: .word 0x0   # 0-> Apagado, 1-> Encendido

.text

# -------- Prepara incio del programa ---------------- 
	
	la t0, int_handle
	csrw t0, utvec        # Dirección manejador de interrupcion
	

# -------- Prepara el timer para generar interrpción cunado pasen 3 segundos  			
	
	
	li t0, 0x00000010    #  Habilitar interrupciones del timer en modo usuario 
	csrs t0, uie 		
	
	li t0, 0x00000001     # Habilitar interrupciones globales en modo usuario 
	csrs t0, ustatus 
	
	# programación del tiempo de la interrupción del TIMER	
	li t0, TIMERBASE 	# cargamos dir. base TIMER
	lw t1, MTIME_LO(t0) 	# cargar valor TIMER (parte baja)
	lw t2, MTIME_HI(t0) 	# cargar valor TIMER (parte alta)
	addi t3, t1, 500 	# sumamos 2000 ms (2 segundos)

	bgtu t3, t1, nocarry 	# comprobamos si ha habido acarreo
	addi t2, t2, 1		# sumamos 1 a parte alta si acarreo

nocarry: 
	li t4, 0xffffffff 	# cargamos máximo valor de 32 bits
	sw t4, MTIMECMP_HI(t0) 	# lo guardamos en parte alta CMP
	sw t3, MTIMECMP_LO(t0) 	# cargamos t3 en parte baja de CMP
	sw t2, MTIMECMP_HI(t0)  # cargamos t2 en parte alta de CMP

	j task

 #------------ Rutina de tratamiento de la interrupción -----

int_handle:
	addi sp, sp, -20	      # Incrementamos la pila y  guardamos registros temporales en la pila
	sw t0, 0(sp)
	sw t1, 4(sp) 
	sw t2, 8(sp)
	sw t3, 12(sp)
	sw t4, 16(sp)
	
	li t0, GPIOBASE
	lw t1, GPFSEL(t0)
	li t2, 0x00000001
	or t1, t1, t2		# Dejamos la configuración que hubiera en GPSEL y añadimos pin de red rojo
	sw t1, GPFSEL(t0)
	
	la t2, _led_status_
	lw t3, (t2)	  
	xori t3, t3, 0x01
	bnez t3, encender
	li t4 0x00000001
	sw t4, GPCLR(t0)
	j salir
encender:
	li t4 0x00000001
	sw t4,GPSET(t0)	 	
		
salir:	sw t3, (t2) 		# Actulizar _led_status

# programación del tiempo de la interrupción del TIMER	
	li t0, TIMERBASE 	# cargamos dir. base TIMER
	lw t1, MTIME_LO(t0) 	# cargar valor TIMER (parte baja)
	lw t2, MTIME_HI(t0) 	# cargar valor TIMER (parte alta)
	addi t3, t1, 500 	# sumamos 2000 ms (2 segundos)

	bgtu t3, t1, nocarry1 	# comprobamos si ha habido acarreo
	addi t2, t2, 1		# sumamos 1 a parte alta si acarreo

nocarry1: 
	li t4, 0xffffffff 	# cargamos máximo valor de 32 bits
	sw t4, MTIMECMP_HI(t0) 	# lo guardamos en parte alta CMP
	sw t3, MTIMECMP_LO(t0) 	# cargamos t3 en parte baja de CMP
	sw t2, MTIMECMP_HI(t0)  # cargamos t2 en parte alta de CMP

	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	lw t4, 16(sp)
	addi sp, sp, 20								
	uret
