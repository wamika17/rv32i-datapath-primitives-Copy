    addi x5, x0, 64
    addi x6, x0, 15
    addi x7, x0, 0
    addi x8, x0, 1

loop:
    sw   x7, 0(x5)
    add  x9, x7, x8
    addi x7, x8, 0
    addi x8, x9, 0
    addi x5, x5, 4
    addi x6, x6, -1
    bne  x6, x0, loop

    addi x10, x0, 15

done:
    beq  x0, x0, done
