.model small
.stack 100h

.data
    msg1 db 'Enter first number: $'
    msg2 db 0Dh, 0Ah, 'Enter second number: $'
    msg3 db 0Dh, 0Ah, 'Choose operation (+ - * /): $'
    msg4 db 0Dh, 0Ah, 'Result: $'

    msg_div0 db 0Dh, 0Ah, 'Error: Division by zero!$'
    msg_invalid db 0Dh, 0Ah, 'Error: Invalid operation!$'

    num1 dw ?
    num2 dw ?
    result dw ?

    buffer db 6 dup('$')

.code
main proc
    mov ax, @data
    mov ds, ax

    lea dx, msg1
    call print_msg
    
    lea di, buffer
    call read_number
    call string_to_int
    mov num1, ax

    lea dx, msg2
    call print_msg
    
    lea di, buffer
    call read_number
    call string_to_int
    mov num2, ax

    lea dx, msg3
    call print_msg

    call read_char
    mov cl, al

    mov ax, num1
    mov bx, num2

    cmp cl, '+'
    je do_add
    cmp cl, '-'
    je do_sub
    cmp cl, '*'
    je do_mul
    cmp cl, '/'
    je do_div

    lea dx, msg_invalid
    call print_msg
    jmp exit

do_add:
    add ax, bx
    jmp store_result

do_sub:
    sub ax, bx
    jmp store_result

do_mul:
    imul bx
    jmp store_result

do_div:
    cmp bx, 0
    je div_error
    cwd
    idiv bx
    jmp store_result

div_error:
    lea dx, msg_div0
    call print_msg
    jmp exit

store_result:
    mov result, ax
    call show_result
    jmp exit

print_msg proc
    mov ah, 09h
    int 21h
    ret
print_msg endp

read_number proc
    xor cx, cx
.next_digit:
        call read_char
        cmp al, 0Dh
        je .done_read
        cmp al, '0'
        jb .next_digit
        cmp al, '9'
        ja .next_digit
        mov [di], al
        inc di
        inc cx
        cmp cx, 5
        jb .next_digit
.done_read:
        mov [di], '$'
        ret
read_number endp

string_to_int proc
    lea si, buffer
    xor ax, ax
    mov bx, 10
.next_char:
        mov cl, [si]
        cmp cl, '$'
        je .done_conv
        sub cl, '0'
        imul bx
        add ax, cx
        inc si
        jmp .next_char
.done_conv:
        ret
string_to_int endp

read_char proc
    mov ah, 01h
    int 21h
    ret
read_char endp

show_result proc
    mov ah, 02h
    mov dl, 0Dh
    int 21h
    mov dl, 0Ah
    int 21h
    
    lea dx, msg4
    call print_msg
    
    mov ax, result
    call print_number
    ret
show_result endp

print_number proc
    test ax, ax
    jns .positive
    push ax
    mov dl, '-'
    mov ah, 02h
    int 21h
    pop ax
    neg ax
.positive:
    mov cx, 0
    mov bx, 10
.reverse:
        xor dx, dx
        div bx
        push dx
        inc cx
        cmp ax, 0
        jne .reverse
.print_loop:
        pop dx
        add dl, '0'
        mov ah, 02h
        int 21h
        loop .print_loop
    ret
print_number endp

exit:
    mov ah, 4Ch
    int 21h

end main
