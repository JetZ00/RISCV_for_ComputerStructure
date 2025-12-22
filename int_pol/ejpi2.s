# Ejemplo de interrupción con timer: parpaedo de led con interruociones
.include "dacio_def.s"

.data
__digitos__: .byte 0b00111111,0b00000110,0b01011011,0b01001111,0b01100110
             .byte 0b01101101,0b01111101,0b00000111,0b01111111,0b01101111

_num_: .byte 0      # unidades
_dec_: .byte 0      # decenas

.text
.global _start

_start:
	la t0, int_handle
	csrw t0, utvec        # Dirección manejador de interrupcion
	li t0, GPIOBASE  
	li t1, 0x0FFFFFFF	# configura pines de leds como salida y pines de botones como entrada
	sw t1, GPFSEL(t0)
	
	li t1, 0x03F3F000	
	sw t1, GPSET(t0)
	
    # Habilitar interrupciones de timer
	li t0, 0x00000010    #  Habilitar interrupciones del timer en modo usuario 
	csrs t0, uie 		
	
	li t0, 0x00000001     # Habilitar interrupciones globales en modo usuario 
	csrs t0, ustatus 

    # Inicializar display a 00
    la t0, _num_
    sb zero, (t0)
    la t0, _dec_
    sb zero, (t0)
    

antes_de_empezar:
	li t0, GPIOBASE 
	lw t3, GPLEV(t0)


	# ==== Si se pulsa PB0 (botón 28) → encender TODOS los LEDs rojos ====
	li t4, 0x10000000          # PB0 (pin 28)
	and t5, t3, t4             # t5 = t3 & PB0
	beqz t5, antes_de_empezar 

programa_timer:
    li t0, TIMERBASE
    lw t1, MTIME_LO(t0)
    lw t2, MTIME_HI(t0)
    addi t3, t1, 1000       # 1 segundo (ajustado a tu sistema)

    bgtu t3, t1, nocarry
    addi t2, t2, 1

nocarry:
    li t4, 0xffffffff
    sw t4, MTIMECMP_HI(t0)
    sw t3, MTIMECMP_LO(t0)
    sw t2, MTIMECMP_HI(t0)
    
main_loop:
	li t0, GPIOBASE
	lw t3, GPLEV(t0)
	li t4, 0x20000000      		# B0
	and t5, t3, t4             	# t5 = t3 & PB0
	beqz t5, main_loop		# Si no esta pulsado


    li t1, 0x0FFFF000
    sw t1, GPCLR(t0)
    li t1, 0x03F3F000	# Encender el primer LED rojo
    sw t1, GPSET(t0)
    la t0, _num_
    sb zero, (t0)
    la t0, _dec_
    sb zero, (t0)
    j main_loop



 #------------ Rutina de tratamiento de la interrupción -----

int_handle:
    addi sp, sp, -32
    sw t0, 0(sp)
    sw t1, 4(sp)
    sw t2, 8(sp)
    sw t3,12(sp)
    sw t4,16(sp)
    sw t5,20(sp)
    sw t6,24(sp)

    # Incrementar contador
    la t0, _num_
    lb t1, (t0)
    addi t1, t1, 1
    li t2, 10
    blt t1, t2, guardar

    li t1, 0
    sb t1, (t0)
    la t0, _dec_
    lb t1, (t0)
    addi t1, t1, 1
    li t2, 10
    blt t1, t2, guardar_dec
    li t1, 0

guardar_dec:
    sb t1, (t0)
    j mostrar

guardar:
    sb t1, (t0)

mostrar:
    li t0, GPIOBASE
    la t3, __digitos__

    # Limpiar display
    li t6, 0x0FFFF000
    sw t6, GPCLR(t0)

    la t1, _num_
    lb t2, (t1)
    add t2, t3, t2
    lb t2, (t2)
    slli t2, t2, 20

    la t1, _dec_
    lb t4, (t1)
    add t4, t3, t4
    lb t4, (t4)
    slli t4, t4, 12

    or t2, t2, t4
    sw t2, GPSET(t0)

    li t0, TIMERBASE
    lw t1, MTIME_LO(t0)
    lw t2, MTIME_HI(t0)
    addi t3, t1, 1000       # 1 segundo (ajustado a tu sistema)

    bgtu t3, t1, nocarry1
    addi t2, t2, 1

nocarry1:
    li t4, 0xffffffff
    sw t4, MTIMECMP_HI(t0)
    sw t3, MTIMECMP_LO(t0)
    sw t2, MTIMECMP_HI(t0)

    lw t0, 0(sp)
    lw t1, 4(sp)
    lw t2, 8(sp)
    lw t3,12(sp)
    lw t4,16(sp)
    lw t5,20(sp)
    lw t6,24(sp)
    addi sp, sp, 32
    uret


