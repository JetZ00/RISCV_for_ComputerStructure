.include "dacio_def.s"
.include "wait.s"

.text
	li t0, GPIOBASE
	li t1, 0xF
	sw t1, GPFSEL(t0)
	li a0, 500		# 500ms de ESPERA
	
loop:	jal wait
	sw t1, GPSET(t0) #Enciende
	jal wait
	sw t1, GPCLR(t0) #Apaga
	j loop
	
	
	
	
	
	