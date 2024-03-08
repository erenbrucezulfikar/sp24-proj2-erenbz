.globl classify

.text
# =====================================
# COMMAND LINE ARGUMENTS
# =====================================
# Args:
#   a0 (int)        argc
#   a1 (char**)     argv
#   a1[1] (char*)   pointer to the filepath string of m0
#   a1[2] (char*)   pointer to the filepath string of m1
#   a1[3] (char*)   pointer to the filepath string of input matrix
#   a1[4] (char*)   pointer to the filepath string of output file
#   a2 (int)        silent mode, if this is 1, you should not print
#                   anything. Otherwise, you should print the
#                   classification and a newline.
# Returns:
#   a0 (int)        Classification
# Exceptions:
#   - If there are an incorrect number of command line args,
#     this function terminates the program with exit code 31
#   - If malloc fails, this function terminates the program with exit code 26
#
# Usage:
#   main.s <M0_PATH> <M1_PATH> <INPUT_PATH> <OUTPUT_PATH>
classify:

    # Prologue
    addi sp sp -52
    sw ra 0(sp)
    sw s0 4(sp)
    sw s1 8(sp)
    sw s2 12(sp)
    sw s3 16(sp)
    sw s4 20(sp)
    sw s5 24(sp)
    sw s6 28(sp)
    sw s7 32(sp)
    sw s8 36(sp)
    sw s9 40(sp)
    sw s10 44(sp)
    sw s11 48(sp)

    addi s0, a0, 0 
    addi s1, a1, 0 
    addi s2, a2, 0 
    
    li t1, 5                     
    bne s0, t1, arg_error        

    li a0, 4                     
    call malloc                 
    beqz a0, malloc_error        
    addi s4, a0, 0                   
    
    # Repeat memory allocation for another variable
    li a0, 4                     
    call malloc                
    beqz a0, malloc_error        
    addi s5, a0, 0
    
    lw a0 4(s1) 
    addi a1, s4, 0 
    addi a2, s5, 0     
    jal read_matrix
    addi s3, a0, 0 
    

    addi t1, s4, 0
    lw s4 0(s4)
    addi a0, t1, 0
    jal free
    
    addi a0, s5, 0             
    lw s5, 0(s5)          
    jal free 
    
    # Read pretrained m1
    li a0, 4              
    jal malloc            
    beqz a0, malloc_error 
    addi s7, a0, 0     


    li a0, 4              
    jal malloc            
    beqz a0, malloc_error
    addi s8, a0, 0

    lw a0, 8(s1)       
    addi a1, s7, 0          
    addi a2, s8, 0          
    jal read_matrix    

    # Store the result of read_matrix
    addi s6, a0, 0         

    # Release allocated memory for m1
    addi t1, s7, 0          
    lw s7, 0(s7)       
    addi a0, t1, 0          
    jal free
    mv t1, s8           
    lw s8, 0(s8)        
    mv a0, t1           
    jal free            
    li a0, 4            
    jal malloc          
    beqz a0, malloc_error  
    addi s10, a0, 0
    
    li a0, 4               
    jal malloc             
    beqz a0, malloc_error  
    addi s11, a0, 0           


    lw a0, 12(s1)          
    addi a1, s10, 0             
    addi a2, s11, 0             
    jal read_matrix      
    addi s9, a0, 0

    addi a0, s10, 0         
    lw s10, 0(s10)     
    jal free           

    # Prepare and free memory pointed by s11
    addi a0, s11, 0        
    lw s11, 0(s11)   
    jal free

    mul t1 s4 s11 
    slli t1, t1, 2 
    mv a0, t1          
    jal malloc         
    beqz a0, malloc_error 

    addi a6, a0, 0 
    addi a0, s3, 0 
    addi a1, s4, 0
    addi a2, s5, 0
    addi a3, s9, 0 
    addi a4, s10, 0
    addi a5, s11, 0 
    
    addi sp sp -4
    sw a6 0(sp)
    jal matmul 
    
    lw a0 0(sp) 
    mul a1 s4 s11 
    jal relu 
    
    # Compute o = matmul(m1, h)
    mul t1, s7, s11      
    li t2, 4             
    mul t1, t1, t2       
    mv a0, t1
    jal malloc 
    lw a7 0(sp) 
    addi sp sp 4 
    
    beq a0 x0 malloc_error 

    addi a6, a0, 0 
    addi a0, s6, 0
    addi a1, s7, 0
    addi a2, s8, 0 
    addi a3, a7, 0
    addi a4, s4, 0 
    addi a5, s11, 0 
    
    addi sp sp -8
    sw a6 0(sp)
    sw a7 4(sp)
    
    jal matmul 
    
    lw a7 4(sp)
    lw a6 0(sp) 
    addi sp sp 8

    lw a0 16(s1) 
    addi a1, a6, 0 
    addi a2, s7, 0 
    addi a3, s11, 0 
    
    addi sp sp -8
    sw a6 0(sp)
    sw a7 4(sp)
    
    jal write_matrix
    
    # Compute and return argmax(o)
    lw a0, 0(sp)          
    mul a1, s7, s11       

    # Call the argmax function
    jal argmax            
    addi s1, a0, 0            

    # Restore previously saved values from the stack
    lw a6, 0(sp)          
    lw a7, 4(sp)          
    addi sp, sp, 8
    bne s2, x0, end

    addi sp, sp, -8     
    sw a6, 0(sp)        
    sw a7, 4(sp)

    addi a0, s1, 0
    call print_int         

    # Print a newline character
    li a0, 10              
    jal print_char         

    # Restore register values from the stack
    lw a6, 0(sp)           
    lw a7, 4(sp)           
    addi sp, sp, 8 

end:
    # Epilogue
    addi sp, sp, -4      
    sw a6, 0(sp)         

    addi a0, a7, 0            
    jal free             

    lw a6, 0(sp)         
    addi sp, sp, 4       
    addi a0, a6, 0            
    jal free             

    
    addi a0, s3, 0            
    jal free             
    addi a0, s6, 0            
    jal free             
    addi a0, s9, 0            
    jal free
 
    addi a0, s1, 0
    lw ra 0(sp)
    lw s0 4(sp)
    lw s1 8(sp)
    lw s2 12(sp)
    lw s3 16(sp)
    lw s4 20(sp)
    lw s5 24(sp)
    lw s6 28(sp)
    lw s7 32(sp)
    lw s8 36(sp)
    lw s9 40(sp)
    lw s10 44(sp)
    lw s11 48(sp)
    
    addi sp sp 52
    jr ra
    
malloc_error:
    li a0 26
    j exit
    
arg_error:
    li a0 31
    j exit