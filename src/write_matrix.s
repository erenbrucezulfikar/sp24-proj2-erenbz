.globl write_matrix

.text
# ==============================================================================
# FUNCTION: Writes a matrix of integers into a binary file
# FILE FORMAT:
#   The first 8 bytes of the file will be two 4 byte ints representing the
#   numbers of rows and columns respectively. Every 4 bytes thereafter is an
#   element of the matrix in row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is the pointer to the start of the matrix in memory
#   a2 (int)   is the number of rows in the matrix
#   a3 (int)   is the number of columns in the matrix
# Returns:
#   None
# Exceptions:
#   - If you receive an fopen error or eof,
#     this function terminates the program with error code 27
#   - If you receive an fclose error or eof,
#     this function terminates the program with error code 28
#   - If you receive an fwrite error or eof,
#     this function terminates the program with error code 30
# ==============================================================================
write_matrix:

    # Prologue
    
    addi sp sp -40
    sw s8, 0(sp)
    sw s7, 4(sp)
    sw s6, 8(sp)
    sw s5, 12(sp)
    sw s4, 16(sp)
    sw s3, 20(sp)
    sw s2, 24(sp)
    sw s1, 28(sp)
    sw s0, 32(sp)
    sw ra, 36(sp)
    
    addi s3, a3, 0  
    addi s2, a2, 0  
    addi s1, a1, 0  
    addi s0, a0, 0  
    li a1, 1           
    jal fopen          
      
    li t1, -1          
    beq a0, t1, error_27  
    addi s4, a0, 0     

    addi sp, sp, -8
    sw s2 0(sp)
    sw s3 4(sp) 

    addi a0, s4, 0            # Set file descriptor for fwrite function
    addi a1, sp, 0            # Set a1 to point to the data (rows and cols) on the stack
    li a2, 2             # Set a2 to 2, indicating two elements (row and col) are to be written
    li a3, 4   
    jal ra fwrite 
    
    
    addi sp sp 8 
    
    addi t0 x0 2
    bne a0 t0 error_30  
    mul t0 s2 s3  
    addi a0, s4, 0 
    addi a1, s1, 0 
    
    addi a2, t0, 0 
    addi a3, x0, 4 
    jal ra fwrite 
    
    mul t0 s2 s3
    bne a0 t0 error_30 
    addi a0, s4, 0   
    jal ra fclose
    
    addi t0 x0 -1
    beq a0 t0 error_28 #fclose error check 

    # Epilogue
    lw s8, 0(sp)       
    lw s7, 4(sp)       
    lw s6, 8(sp)
    lw s5, 12(sp)
    lw s4, 16(sp)
    lw s3, 20(sp)
    lw s2, 24(sp)
    lw s1, 28(sp)
    lw s0, 32(sp)
    lw ra, 36(sp)      

    addi sp, sp, 40    

    jr ra             
    
error_27:
    li a0 27
    j exit

error_28:
    li a0 28
    j exit

error_30:
    li a0 30
    j exit