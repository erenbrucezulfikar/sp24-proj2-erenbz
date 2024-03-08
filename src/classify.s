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

    addi sp, sp, -52
    sd ra, 48(sp)
    sd s0, 40(sp)
    sd s1, 32(sp)
    sd s2, 24(sp)
    sd s3, 16(sp)
    sd s4, 8(sp)

    # Store arguments in local variables
    mv s0, a0    # argc
    mv s1, a1    # argv
    mv s2, a2    # silent mode

    # Check if the number of arguments is correct
    li t0, 5
    bne s0, t0, arg_error

    # Read pretrained matrices from files
    # Read m0
    la a0, 1(s1)          # Load filepath of m0
    li a1, 0              # Allocate memory for rows
    li a2, 0              # Allocate memory for columns
    jal read_matrix       # Read m0 from file
    mv s3, a0             # Store pointer to m0

    # Read m1
    la a0, 2(s1)          # Load filepath of m1
    li a1, 0              # Allocate memory for rows
    li a2, 0              # Allocate memory for columns
    jal read_matrix       # Read m1 from file
    mv s4, a0             # Store pointer to m1

    # Read input matrix
    la a0, 3(s1)          # Load filepath of input matrix
    li a1, 0              # Allocate memory for rows
    li a2, 0              # Allocate memory for columns
    jal read_matrix       # Read input matrix from file
    mv s5, a0             # Store pointer to input matrix

    # Compute h = matmul(m0, input)
    li a0, 0              # Allocate memory for result
    jal matmul            # Perform matrix multiplication
    mv s6, a0             # Store pointer to result matrix

    # Compute h = relu(h)
    jal relu              # Perform ReLU operation

    # Compute o = matmul(m1, h)
    li a0, 0              # Allocate memory for result
    jal matmul            # Perform matrix multiplication
    mv s7, a0             # Store pointer to result matrix

    # Write output matrix o to file
    la a0, 4(s1)          # Load filepath of output file
    mv a1, s7             # Pointer to output matrix
    jal write_matrix      # Write output matrix to file

    # Compute and return argmax(o)
    li a0, 0              # Initialize index variable
    jal argmax            # Compute argmax
    mv s8, a0             # Store index

    # If silent mode is not enabled, print classification
    beqz s2, print_result # Check if silent mode is disabled
    j end_classification  # Jump to end of classification

print_result:
    mv a0, s8             # Load classification
    jal print_int         # Print classification
    li a0, '\n'           # Load newline character
    jal print_char        # Print newline

end_classification:
    # Free allocated memory and restore registers
    mv a0, s3             # Pointer to m0
    jal free_matrix       # Free memory for m0
    mv a0, s4             # Pointer to m1
    jal free_matrix       # Free memory for m1
    mv a0, s5             # Pointer to input matrix
    jal free_matrix       # Free memory for input matrix
    mv a0, s6             # Pointer to intermediate result matrix
    jal free_matrix       # Free memory for result matrix
    mv a0, s7             # Pointer to final result matrix
    jal free_matrix       # Free memory for result matrix

    # Return classification result
    ld ra, 48(sp)
    ld s0, 40(sp)
    ld s1, 32(sp)
    ld s2, 24(sp)
    ld s3, 16(sp)
    ld s4, 8(sp)
    addi sp, sp, 52
    jr ra

# Handle incorrect number of arguments error
arg_error:
    li a0, ARG_ERROR   # Error code for incorrect number of arguments
    j exit

# Handle memory allocation failure error
malloc_error:
    li a0, MALLOC_ERROR   # Error code for memory allocation failure
    j exit