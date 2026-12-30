    addi x5, x0, 1071
    addi x6, x0, 462

loop:
    beq  x5, x6, done
    blt  x5, x6, less
    sub  x5, x5, x6
    beq  x0, x0, loop

less:
    sub  x6, x6, x5
    beq  x0, x0, loop

done:
    addi x10, x5, 0

stop:
    beq  x0, x0, stop
