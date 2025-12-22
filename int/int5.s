.include "dacio_def.s"
.include "task.s"

.data
timer: .word 1000		# Ms de timer
led_status: .word 0x00000000	# 0 Apagado, F Encendido

.text

# -------- Prepara incio del programa ---------------- 
	
	la t0, int_handle
	csrw t0, utvec
	
	li t0, GPIOBASE  
	li t1, 0x0FFFFFFF	# Configura pines de leds como salida y pines de botones como entrada
	sw t1, GPFSEL(t0)
	sw t1, GPCLR(t0)

# -------- Prepara el timer para generar interrpción cunado pasen 3 segundos  			
	
	li t1, 0x70000000     
	sw t1, GPIEN(t0)      # Habiltar interrupcion en GPIO para los 3 botones
	
	li t0, 0x00000110    #  Habilitar interrupciones del timer en modo usuario 
	csrs t0, uie 		
	
	li t0, 0x00000001     # Habilitar interrupciones globales en modo usuario 
	csrs t0, ustatus
	
	# programación del tiempo de la interrupción del TIMER	
	li t0, TIMERBASE 	# cargamos dir. base TIMER
	lw t1, MTIME_LO(t0) 	# cargar valor TIMER (parte baja)
	lw t2, MTIME_HI(t0) 	# cargar valor TIMER (parte alta)
	addi t3, t1, 1000	 	# sumamos 1000 ms (1 segundos)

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
	addi sp, sp, -28	      # Incrementamos la pila y  guardamos registros temporales en la pila
	sw t0, 0(sp)
	sw t1, 4(sp) 
	sw t2, 8(sp)
	sw t3, 12(sp)
	sw t4, 16(sp)
	sw t5, 20(sp)
	sw t6, 24(sp)
	
	li t0, GPIOBASE
	lw t1, GPFSEL(t0)
	li t2, 0x000000F0
	or t1, t1, t2		# Dejamos la configuración que hubiera en GPSEL y añadimos pin de red rojo
	sw t1, GPFSEL(t0)
	
###############################################################
	# 1. Ver si la interrupcion es de timer o de boton
	csrr t0, ucause
	li t1, 0x80000004
	and t0, t0, t1
	beq t0, t1, int_timer
	
int_botones: # La interrupcion ha sido provocada por algun boton
	li t0, GPIOBASE
	lw t1, GPEDS(t0)
	
	li t2, 0x10000000
	and t2, t1, t2
	beq t1, t2, boton0 # Se ha pulsado el boton 0
	
	li t2, 0x20000000
	and t2, t1, t2
	beq t1, t2, boton1 # Se ha pulsado el boton 1
	
	li t2, 0x40000000
	and t2, t1, t2
	beq t1, t2, boton2 # Se ha pulsado el boton 2
	
	j exit # Esto no deberia pasar pero weno
	
boton0:
	la t0, timer
	li t1, 1000
	sw t1, (t0)
	
	j exit

boton1:
	la t0, timer
	li t1, 500
	sw t1, (t0)
	
	j exit

boton2:
	la t0, timer
	li t1, 250
	sw t1, (t0)
	
	j exit
	
int_timer: # La interrupcion ha sido provocada por el timer
	li t0, GPIOBASE
	li t2, 0x000000F0
	sw t2, GPCLR(t0)
	
	la t1, led_status
	lw t3, (t1)
	xor t2, t3, t2
	sw t2, GPSET(t0)
	sw t2, (t1)
###############################################################

# programación del tiempo de la interrupción del TIMER	

	li t0, TIMERBASE 	# cargamos dir. base TIMER
	lw t1, MTIME_LO(t0) 	# cargar valor TIMER (parte baja)
	lw t2, MTIME_HI(t0) 	# cargar valor TIMER (parte alta)
	la t4, timer
	lw t4, (t4)
	add t3, t1, t4	 	# sumamos 1000 ms (1 segundos)

	bgtu t3, t1, nocarry1 	# comprobamos si ha habido acarreo
	addi t2, t2, 1		# sumamos 1 a parte alta si acarreo

nocarry1: 
	li t4, 0xffffffff 	# cargamos máximo valor de 32 bits
	sw t4, MTIMECMP_HI(t0) 	# lo guardamos en parte alta CMP
	sw t3, MTIMECMP_LO(t0) 	# cargamos t3 en parte baja de CMP
	sw t2, MTIMECMP_HI(t0)  # cargamos t2 en parte alta de CMP
	
exit:
	li t0, GPIOBASE
	li t1, 0x70000000  
	sw t1, GPCEDS(t0) 	# Rearmar la interrupción en GPIO:

	lw t0, 0(sp)		# Recuperar valores y restaura la pila
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	lw t4, 16(sp)
	lw t5, 20(sp)
	lw t6, 24(sp)
	addi sp, sp, 28
	uret
