.globl argmax

.text
# =================================================================
# FUNCTION: Given a int array, return the index of the largest
#   element. If there are multiple, return the one
#   with the smallest index.
# Arguments:
#   a0 (int*) is the pointer to the start of the array
#   a1 (int)  is the # of elements in the array
# Returns:
#   a0 (int)  is the first index of the largest element
# Exceptions:
#   - If the length of the array is less than 1,
#     this function terminates the program with error code 36
# =================================================================
argmax:
    bge x0, a1, early_exit
    addi a5, x0, 1

loop_start:
    add a4, x0, x0
    addi a5, x0, 4
    add a6, x0, a0
    add a7, x0, x0
    lw t4, 0(a0)

loop_continue:
    beq a1, a4, loop_end
    lw t3, 0(a6)
    ble t3, t4, increment
    mv t4, t3
    mv a7, a4

increment:
    addi a4, a4, 1
    add a6, a6, a5
    j loop_continue

loop_end:
    mv a0, a7
    jr ra

early_exit:
    li a0, 36
    j exit

