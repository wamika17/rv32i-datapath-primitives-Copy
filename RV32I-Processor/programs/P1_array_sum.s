    addi x5, x0, 0
    addi x6, x0, 10
    addi x10, x0, 0

loop:
    lw   x7, 0(x5)
    add  x10, x10, x7
    addi x5, x5, 4
    addi x6, x6, -1
    bne  x6, x0, loop

done:
    beq  x0, x0, done
