    addi x5, x0, 0
    addi x6, x0, 256
    addi x7, x0, 13

loop:
    lbu  x8, 0(x5)
    sb   x8, 0(x6)
    addi x5, x5, 1
    addi x6, x6, 1
    addi x7, x7, -1
    bne  x7, x0, loop

    addi x10, x0, 13

done:
    beq  x0, x0, done
