# Memory mapped I/O addresses of Timer registers
.eqv _TIMERBASE, 0xFFFF0200  # Timer base address
.eqv _MTIME_LO, 0x00c        # Low order Timer register
.eqv _MTIME_HI, 0x010        # High order Timer register
.text
j _skip

##############################################################################################
#funcion espera: único parametro de entrada registro a0 donde se especifica el retardo en ms #
##############################################################################################
wait:
# salvar los registros utilizados en la función
addi sp,sp, -16
sw t0, 0(sp)
sw t1, 4(sp)
sw t2, 8(sp)
sw t3, 12(sp)

#código de la función wait
li t0, _TIMERBASE
lw t3, _MTIME_LO(t0)
lw t2, _MTIME_HI(t0)
add t1,t3, a0
bgeu t1,t3, wloop1
addi t2,t2,1
wloop1: lw t3,  _MTIME_HI(t0)
        bltu t3, t2, wloop1
wloop2: lw  t3,  _MTIME_LO(t0)
        bltu t3, t1, wloop2   

# restaurar los registros utilizados en la función
lw t0, 0(sp)
lw t1, 4(sp)
lw t2, 8(sp)
lw t3, 12(sp)
addi sp, sp, 16

ret  
##############################################################################################   
_skip:
