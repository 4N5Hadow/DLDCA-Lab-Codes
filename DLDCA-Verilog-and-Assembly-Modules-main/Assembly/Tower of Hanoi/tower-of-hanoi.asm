section .data
    shifted_disk db "Shifted disk "
    from_str db " from "
    to_str db " to "
    a_rod db 'A'
    b_rod db 'B'
    c_rod db 'C'
    newline db 10
    shifted_len equ 13
    from_len equ 6
    to_len equ 4
    buffer db 100 dup(0) ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num resq 1         ; 64-bit integer

section .text
    global printNum
    global hanoi
    global _start 
    global printFromAndTo

printNum:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print an arbitary number stored in rax
    push rbx
    mov rbx, 99

.conv_loop:
    mov rcx, 10
    xor rdx, rdx
    div rcx
    add dl, '0'
    mov [buffer + rbx], dl
    sub rbx, 1
    cmp rax, 0
    jne .conv_loop

    mov rdx, 99
    sub rdx, rbx ; count = 99 - i
    mov rsi, buffer
    add rsi, rbx
    add rsi, 1 ; rsi = buffer + i + 1

    mov rax, 1
    mov rdi, 1
    syscall

    pop rbx
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

printFromAndTo:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print " from " *rax " to " *rdi
    mov r8, rax
    mov r9, rdi

    mov rsi, from_str
    mov rax, 1
    mov rdi, 1
    mov rdx, from_len
    syscall

    mov rsi, r8
    mov rax, 1
    mov rdi, 1
    mov rdx, 1
    syscall

    mov rsi, to_str
    mov rax, 1
    mov rdi, 1
    mov rdx, to_len
    syscall

    mov rsi, r9
    mov rax, 1
    mov rdi, 1
    mov rdx, 1
    syscall

    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

hanoi:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; C code for function
;;;; void hanoi(int n, char from, char to, char aux) {
;;;;     if (n == 1) {
;;;;         printf("Shifted disk 1 from %c to %c\n", from, to);
;;;;         return;
;;;;     }
;;;;     hanoi(n - 1, from, aux, to);
;;;;     printf("Shifted disk %d from %c to %c\n", n, from, to);
;;;;     hanoi(n - 1, aux, to, from);
;;;; }
push r12
cmp rdi, 1
jne .recurse

mov r8, rsi
mov r9, rdx
mov r12, rdi

mov rax, 1
mov rdi, 1
mov rsi, shifted_disk
mov rdx, shifted_len
syscall

mov rax, r12
call printNum

mov rax, r8
mov rdi, r9
call printFromAndTo

mov rax, 1
mov rdi, 1
mov rsi, newline
mov rdx, 1
syscall

pop r12
ret

.recurse:
    push rdi
    push rsi
    push rdx
    push rcx

    sub rdi, 1
    mov r11, rdx
    mov rdx, rcx
    mov rcx, r11
    call hanoi

    pop rcx
    pop rdx
    pop rsi
    pop rdi

    mov r8, rsi
    mov r9, rdx
    mov r10, rcx
    mov r12, rdi

    mov  rax, 1
    mov  rdi, 1
    mov  rsi, shifted_disk
    mov  rdx, shifted_len
    syscall

    mov  rax, r12
    call printNum

    mov  rax, r8
    mov  rdi, r9
    call printFromAndTo

    mov  rax, 1
    mov  rdi, 1
    mov  rsi, newline
    mov  rdx, 1
    syscall

    mov rdi, r12
    mov rsi, r10
    mov rdx, r9
    mov rcx, r8
    sub rdi, 1
    call hanoi

    pop r12
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to take in number as input, then call hanoi(num, 'A','B','C')
    mov rax, 0
    mov rdi, 0
    mov rsi, input_buf
    mov rdx, 20
    syscall
    
    mov rsi, input_buf  ; rsi points to buffer
    xor rax, rax        ; accumulator = 0

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .done1
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.done1:
; argument 1 - n - rdi taken from rax
; argument 2 - from - rsi
; argument 3 - to - rdx
; argument 4 - extra - rcx
    mov rdi, rax
    mov rsi, a_rod
    mov rdx, b_rod
    mov rcx, c_rod

    call hanoi
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall
