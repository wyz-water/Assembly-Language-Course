; ============================================================
; print8.asm : 模块4 - 打印 table (4行 x 21列)
; 跨模块引用 calc8 里的 divdw (两模块同属 cseg_proc 段, 近调用)
; ============================================================
data segment public 'DATA'
data ends

table segment public
table ends

cseg_proc segment public 'CODE'
    assume cs:cseg_proc, ds:data, es:table
    public print_table
    extrn divdw:near

print_table proc far
    push bx
    push cx
    push dx
    push si
    push di
    ; 第1行: 21个年份
    mov cx,21
    xor di,di
p_year:
    mov bx,4
py_ch:
    mov dl,es:[di]
    mov ah,2
    int 21h
    inc di
    dec bx
    jnz py_ch
    mov dl,' '
    mov ah,2
    int 21h
    add di,12             ; 行内剩余 12 字节
    loop p_year
    call print_nl
    ; 第2行: 21个收入(dword)
    mov cx,21
    xor di,di
p_inc:
    mov ax,es:[di+5]
    mov dx,es:[di+7]
    call print_dword
    mov dl,' '
    mov ah,2
    int 21h
    add di,16
    loop p_inc
    call print_nl
    ; 第3行: 21个雇员(word)
    mov cx,21
    xor di,di
p_emp:
    mov ax,es:[di+10]
    call print_word
    mov dl,' '
    mov ah,2
    int 21h
    add di,16
    loop p_emp
    call print_nl
    ; 第4行: 21个人均收入(word)
    mov cx,21
    xor di,di
p_avg:
    mov ax,es:[di+12]
    call print_word
    mov dl,' '
    mov ah,2
    int 21h
    add di,16
    loop p_avg
    call print_nl
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
print_table endp

; 打印 32 位数 (DX:AX), 用 divdw 逐位除 10
print_dword proc near
    push ax
    push bx
    push cx
    push dx
    push si
    xor si,si             ; si = 位数
pd_loop:
    call divdw            ; dx:ax=商, cx=余
    push cx               ; 余数压栈
    inc si
    mov cx,ax
    or cx,dx              ; 商为0?
    jnz pd_loop
pd_pop:
    pop dx
    add dl,'0'
    mov ah,2
    int 21h
    dec si
    jnz pd_pop
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
print_dword endp

; 打印 16 位数 (AX)
print_word proc near
    push bx
    push cx
    push dx
    mov bx,10
    xor cx,cx
pw1:
    xor dx,dx
    div bx
    push dx
    inc cx
    test ax,ax
    jnz pw1
pw2:
    pop dx
    add dl,'0'
    mov ah,2
    int 21h
    loop pw2
    pop dx
    pop cx
    pop bx
    ret
print_word endp

print_nl proc near
    push dx
    mov dl,0dh
    mov ah,2
    int 21h
    mov dl,0ah
    mov ah,2
    int 21h
    pop dx
    ret
print_nl endp
cseg_proc ends
end