# Ejemplo de interrupción con timer: parpaedo de led con interruociones
.include "dacio_def.s"

.data
_led_status_: .word 0x0   # 0-> Apagado, 1-> Encendido
_tiempo_: .word 1000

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
	addi t3, t1, 1000 	# sumamos 2000 ms (2 segundos)

	bgtu t3, t1, nocarry 	# comprobamos si ha habido acarreo
	addi t2, t2, 1		# sumamos 1 a parte alta si acarreo

nocarry: 
	li t4, 0xffffffff 	# cargamos máximo valor de 32 bits
	sw t4, MTIMECMP_HI(t0) 	# lo guardamos en parte alta CMP
	sw t3, MTIMECMP_LO(t0) 	# cargamos t3 en parte baja de CMP
	sw t2, MTIMECMP_HI(t0)  # cargamos t2 en parte alta de CMP

main_loop:
	# Leemos el estado de los botones (PB0, PB1, PB2)
	li  t0, GPIOBASE
    	lw t3, GPLEV(t0)


   	 # ==== Si se pulsa PB0 (botón 28) → encender TODOS los LEDs rojos ====
    	li t4, 0x10000000          # PB0 (pin 28)
    	and t5, t3, t4             # t5 = t3 & PB0
    	beqz t5, check_pb1         # si no está pulsado, saltar a comprobar PB1

    	# PB0 pulsado: encender los 4 LEDs rojos (bits 0..3)
    	la t4, _tiempo_
	li t6, 1000
	sw t6, 0(t4)
	j main_loop

check_pb1:
    	# ==== Si se pulsa PB1 (botón 29) → apagar TODOS los LEDs rojos ====
    	li t4, 0x20000000          # PB1 (pin 29)
    	and t5, t3, t4             # t5 = t3 & PB1
    	beqz t5, check_pb2              # si no está pulsado, chequear pb2

    	# PB1 pulsado: apagar los 4 LEDs rojosLEDs
    	la t4, _tiempo_
	li t6, 500
	sw t6, 0(t4)
	j main_loop
    	
check_pb2:
    	# ==== Si se pulsa PB1 (botón 29) → apagar TODOS los LEDs rojos ====
    	li t4, 0x40000000          # PB1 (pin 29)
    	and t5, t3, t4             # t5 = t3 & PB1
    	beqz t5, main_loop              # si no está pulsado, volver al bucle
	
	la t4, _tiempo_
	li t6, 250
	sw t6, 0(t4)
	j main_loop

 #------------ Rutina de tratamiento de la interrupción -----

int_handle:
	addi sp, sp, -24	      # Incrementamos la pila y  guardamos registros temporales en la pila
	sw t0, 0(sp)
	sw t1, 4(sp) 
	sw t2, 8(sp)
	sw t3, 12(sp)
	sw t4, 16(sp)
	sw t5, 20(sp)
	
	li t0, GPIOBASE
	lw t1, GPFSEL(t0)
	li t2, 0x0000000F
	or t1, t1, t2		# Dejamos la configuración que hubiera en GPSEL y añadimos pin de red rojo
	sw t1, GPFSEL(t0)
	la t4, _tiempo_
	lw t5, 0(t4) #tiempo actual
	
	la t2, _led_status_
	lw t3, (t2)	  
	xori t3, t3, 0x01
	bnez t3, encender
	li t4 0x0000000F
	sw t4, GPCLR(t0)
	j salir
encender:
	li t4 0x0000000F
	sw t4,GPSET(t0)	 	
		
salir:	sw t3, (t2) 		# Actulizar _led_status

# programación del tiempo de la interrupción del TIMER	
	li t0, TIMERBASE 	# cargamos dir. base TIMER
	lw t1, MTIME_LO(t0) 	# cargar valor TIMER (parte baja)
	lw t2, MTIME_HI(t0) 	# cargar valor TIMER (parte alta)
	
	add t3, t1, t5 	# sumamos 2000 ms (2 segundos)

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
	lw t5, 16(sp)
	addi sp, sp, 24								
	uret
