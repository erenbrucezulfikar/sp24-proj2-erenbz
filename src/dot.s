.globl dot

.text
# =======================================================
# FUNCTION: Dot product of 2 int arrays
# Arguments:
#   a0 (int*) is the pointer to the start of arr0
#   a1 (int*) is the pointer to the start of arr1
#   a2 (int)  is the number of elements to use
#   a3 (int)  is the stride of arr0
#   a4 (int)  is the stride of arr1
# Returns:
#   a0 (int)  is the dot product of arr0 and arr1
# Exceptions:
#   - If the number of elements to use is less than 1,
#     this function terminates the program with error code 36
#   - If the stride of either array is less than 1,
#     this function terminates the program with error code 37
# =======================================================
dot:
    # Prologue
    li t5, 1
    
    blt a2, t5, exit_36
    blt a3, t5, exit_37
    blt a4, t5, exit_37
    
    mv t0, a0
    mv t1, a1
    li t2, 0
    li t3, 0
    
    slli a3, a3, 2
    slli a4, a4, 2

loop_start:
    lw t4, 0(t0)
    lw t5, 0(t1)
    
    mul t6, t4, t5
    add t3, t3, t6
    
    add t0, t0, a3
    add t1, t1, a4
    
    addi t2, t2, 1

    blt t2, a2, loop_start
    j loop_end

loop_end:
    mv a0, t3
    jr ra

exit_36:
    li a0, 36
    j exit
    
exit_37:
    li a0, 37
    j exit
  













