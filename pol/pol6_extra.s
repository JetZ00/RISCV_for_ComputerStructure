	.include "dacio_def.s"
	.include "wait.s"
	
	.text
		li t0, GPIOBASE
		li t1, 0xFFFFFFF
		sw t1, GPFSEL(t0)
		sw t1, GPCLR(t0)
		
		li s0, 0x10000000 
		li s1, 0x20000000 
		li s2, 0x40000000 
		
		
	loop:		lw t2, GPLEV(t0)
		
			and s5, t2, s0
			beqz s5, avance1
			j ejecucionBoton0
			
	avance1:	and s5, t2, s1
			beqz s5, avance2
			j ejecucionBoton1
			
	avance2:	and s5, t2, s2
			beqz s5, avance3
			j ejecucionBoton2
			
	avance3:	j loop

	ejecucionBoton0: 

		li a0, 1000
		li t3, 0X1
		sw t3, GPSET(t0)
		jal wait

		li t3, 0X3
		sw t3, GPSET(t0)
		jal wait
		
		li t3, 0X7
		sw t3, GPSET(t0)
		jal wait
		
		li t3, 0XF
		sw t3, GPSET(t0)
		jal wait
		
		sw t3, GPCLR(t0)
		li t3, 0xF0
		sw t3, GPSET(t0)
		li a0, 3000
		jal wait
		
		sw t3, GPCLR(t0)
		j loop
		
	ejecucionBoton1:
		li t4, 0x396D000
		sw t4, GPSET(t0)
		j loop
		
	ejecucionBoton2:
		li t5, 0x396D000
		sw t5, GPCLR(t0)
		j loop	