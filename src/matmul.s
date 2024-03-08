.globl matmul

.text
# =======================================================
# FUNCTION: Matrix Multiplication of 2 integer matrices
#   d = matmul(m0, m1)
# Arguments:
#   a0 (int*)  is the pointer to the start of m0
#   a1 (int)   is the # of rows (height) of m0
#   a2 (int)   is the # of columns (width) of m0
#   a3 (int*)  is the pointer to the start of m1
#   a4 (int)   is the # of rows (height) of m1
#   a5 (int)   is the # of columns (width) of m1
#   a6 (int*)  is the pointer to the the start of d
# Returns:
#   None (void), sets d = matmul(m0, m1)
# Exceptions:
#   Make sure to check in top to bottom order!
#   - If the dimensions of m0 do not make sense,
#     this function terminates the program with exit code 38
#   - If the dimensions of m1 do not make sense,
#     this function terminates the program with exit code 38
#   - If the dimensions of m0 and m1 don't match,
#     this function terminates the program with exit code 38
# =======================================================

matmul:

    # Error checks
    li t0, 1
    blt a1, t0, exit_38
    blt a2, t0, exit_38
    blt a4, t0, exit_38
    blt a5, t0, exit_38
    bne a2, a4, exit_38
    
    # Setup
    addi sp, sp, -40
    sw s0, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)
    sw s3, 12(sp)
    sw s4, 16(sp)
    sw s5, 20(sp)
    sw s6, 24(sp)
    sw s7, 28(sp)
    sw s8, 32(sp)  
    sw ra, 36(sp)  
    
    # Storage
    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3
    mv s4, a4
    mv s5, a5
    mv s6, a6
    mv s7, x0
    mv s8, x0
    
    # Prologue
    add s7, x0, x0  # Set row index counter to 0

outer_loop_start:
    bge s7, s1, outer_loop_end  # If row counter >= # of rows, finish outer loop
    
    add s8, x0, x0  # Set col index counter to 0

inner_loop_start:
    bge s8, s5, inner_loop_end  # If col counter >= # of cols, finish inner loop
    
    # Row setup
    addi t1, x0, 4  
    mul t1, t1, s2  
    mul t1, t1, s7  
    add t1, t1, s0  
    # t1 is the relevant bit index pointer of m0
    
    # Col setup
    addi t2, x0, 4  
    mul t2, t2, s8  
    add t2, t2, s3  
    
    # Setup function params
    mv a0, t1  
    mv a1, t2  
    mv a2, s2  
    addi a3, x0, 1  
    mv a4, s5  
    
    # Function call
    jal ra, dot  # Call dot
    sw a0, 0(s6)
    addi s6, s6, 4
    
    addi s8, s8, 1  
    j inner_loop_start
    
inner_loop_end:
    addi s7, s7, 1
    j outer_loop_start

outer_loop_end:
    # Epilogue
    lw s0, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    lw s3, 12(sp)
    lw s4, 16(sp)
    lw s5, 20(sp)
    lw s6, 24(sp)
    lw s7, 28(sp)
    lw s8, 32(sp)  
    lw ra, 36(sp)  
    addi sp, sp, 40
    ret

exit_38:
    li a0, 38
    j exit 