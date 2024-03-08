.globl read_matrix

.text
# ==============================================================================
# FUNCTION: Allocates memory and reads in a binary file as a matrix of integers
#
# FILE FORMAT:
#   The first 8 bytes are two 4 byte ints representing the # of rows and columns
#   in the matrix. Every 4 bytes afterwards is an element of the matrix in
#   row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is a pointer to an integer, we will set it to the number of rows
#   a2 (int*)  is a pointer to an integer, we will set it to the number of columns
# Returns:
#   a0 (int*)  is the pointer to the matrix in memory
# Exceptions:
#   - If malloc returns an error,
#     this function terminates the program with error code 26
#   - If you receive an fopen error or eof,
#     this function terminates the program with error code 27
#   - If you receive an fclose error or eof,
#     this function terminates the program with error code 28
#   - If you receive an fread error or eof,
#     this function terminates the program with error code 29
# ==============================================================================
read_matrix:
    # Prologue
    addi sp, sp, -40
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)
    sw s3, 16(sp)
    sw s4, 20(sp)
    sw s5, 24(sp)
    sw s6, 28(sp)
    sw s7, 32(sp)
    sw s8, 36(sp)

    
    addi s0, a0, 0              
    addi s1, a1, 0               
    addi s2, a2, 0
    addi a0, s0, 0
    li a1, 0
    jal fopen
    blt a0, zero, exit_27 
    addi s5, a0, 0 

    addi a0, s5, 0 
    addi a1, s1, 0
    li a2, 4
    
    jal fread
    li t0, 4
    bne a0, t0, exit_29 
    addi a0, s5, 0
    addi a1, s2, 0
    li a2, 4
    
    jal fread
    li t0, 4
    bne a0, t0, exit_29 
    lw t2, 0(s1) 
    lw t3, 0(s2)  
    mul t2, t2, t3 
    add t2, t2, t2 
    add t2, t2, t2
    addi a0, t2, 0
    
    jal malloc
    beq a0, x0, exit_26 
    addi s3, a0, 0 
    li s6, 0             
    lw t2, 0(s1)         
    lw t3, 0(s2)        
    mul t2, t2, t3       
    add t2, t2, t2
    add t2, t2, t2       
    addi s7, t2, 0   

start_loop:
    addi a0, s5, 0     
    addi a1, s3, 0     
    add a1, a1, s6     
    addi a2, s7, 0
    
    jal fread
    add s6, s6, a0
    blt s6, s7, start_loop
    addi a0, s5, 0
    jal fclose
    slti t1, a0, 0
    bnez t1, exit_28 
    addi t0, s3, 0

    # Epilogue
    addi sp, sp, 0   
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    lw s5, 24(sp)
    lw s6, 28(sp)
    lw s7, 32(sp)
    lw s8, 36(sp)
    addi sp, sp, 40   
    addi a0, t0, 0    
    jalr x0, ra, 0


exit_26:
    li a0, 26
    j exit

exit_27:
    li a0, 27
    j exit

exit_28:
    li a0, 28
    j exit

exit_29:
    li a0, 29
    j exit