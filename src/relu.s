.globl relu

.text
# ==============================================================================
# FUNCTION: Performs an inplace element-wise ReLU on an array of ints
# Arguments:
#   a0 (int*) is the pointer to the array
#   a1 (int)  is the # of elements in the array
# Returns:
#   None
# Exceptions:
#   - If the length of the array is less than 1,
#     this function terminates the program with error code 36
# ==============================================================================
relu:
    addi a5, x0, 1
    bge a1, a5, loop_start
    li a0, 36
    j exit

loop_start:
    add a4, x0, x0
    addi a5, x0, 4
    add a6, x0, a0

loop_continue:
    beq a1, a4, loop_end
    lw t3, 0(a6)
    bge t3, x0, loop_continue
    sw x0, 0(a6)
    j loop_continue

loop_end:
    jr ra

exit:
    li a0, 36
    j exit