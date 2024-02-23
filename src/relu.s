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

    # Prologue
    bge x0, a1, early_exit
    mv t0, x0
    mv t1, a0
     
loop_start:
    beq t0, a1, loop_end
    lw t2, 0(t1)
    blt t2, x0, set_zero
    
loop_continue:
    addi t0, t0, 1
    addi t1, t1, 4
    j loop_start

loop_end:
    # Epilogue
    jr ra
    
set_zero:
    sw x0, 0(t1)
    j loop_continue

early_exit:
    li a0, 36
    j exit
  
