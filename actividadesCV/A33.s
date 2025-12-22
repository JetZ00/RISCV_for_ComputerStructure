.include "dacio_def.s"
.include "task.s"

.text
	li t0, GPIOBASE
	
	li t1, 0xFFF
	sw t1, GPFSEL(t0)
	sw t1, GPSET(t0)
	
pool:	lw t1, GPLEV(t0)	# Comprobar que se pulsa

	# -------- Botón D0-------
	li t2, 0x10000000
	and t3, t1, t2
	bnez t3, rojo
	
	# -------- Botón D1-------
	li t2, 0x20000000
	and t3, t1, t2
	
	
	# -------- Botón D2-------
	li t2, 0x40000000
	and t3, t1, t2

	    
	j pool
	
azul:	
	li t1, 0x00000F00      # apagar azules
    	sw t1, GPCLR(t0)

    	li t1, 0x000000FF      # encender rojos + verdes
    	sw t1, GPSET(t0)
	j pool

	
verde:	 
	li t1, 0x000000F0      # apagar verdes
   	sw t1, GPCLR(t0)

  	li t1, 0x00000F0F      # encender rojos + azules
   	sw t1, GPSET(t0)
	j pool
	
rojo:	
	li t1, 0x0000000F      # apagar rojos
    	sw t1, GPCLR(t0)

    	li t1, 0x00000FF0      # encender verdes + azules
    	sw t1, GPSET(t0)
	j pool
	
