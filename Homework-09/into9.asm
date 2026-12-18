; ============================================================
; into9.asm : 重写 INTO(4号) 溢出中断服务程序
; 流程:
;   1. 用 INT 21H 35H 读旧向量(保存), 25H 写新向量
;   2. 测试1: 127+1 -> OF=1, INTO 触发 4 号中断, 新 ISR 报错
;   3. 测试2: 1+1 -> OF=0, INTO 什么都不做
;   4. 恢复旧向量后退出
; 说明: 硬件在 INTO 时检查 OF, 所以不需要 JO/JNO 逻辑;
;       中断发生时 CPU 自动压入 FLAGS/CS/IP, iret 依次恢复。
; ============================================================
.model small
.stack 100h
.data
msg_old db 'old INT4 vector: $'
msg_inst db 'new ISR installed, testing...',0dh,0ah,'$'
msg_ovf  db 'OVERFLOW detected! (INT 4 / INTO)',0dh,0ah,'$'
msg_no   db 'no overflow, INTO did nothing',0dh,0ah,'$'
msg_rest db 'old INT4 vector restored',0dh,0ah,'$'
old_ip dw 0
old_cs dw 0
.code
main proc
    mov ax,@data
    mov ds,ax

    ; 保存原 4 号中断向量 (ES:BX = 旧地址)
    mov ah,35h
    mov al,4
    int 21h
    mov old_ip,bx
    mov old_cs,es

    ; 打印旧向量地址
    mov ah,9
    mov dx,offset msg_old
    int 21h
    mov ax,old_cs
    call print_hex4
    mov ah,2
    mov dl,':'
    int 21h
    mov ax,old_ip
    call print_hex4
    call newline

    ; 安装新向量: DS:DX = isr_into
    mov ax,seg isr_into
    mov ds,ax
    mov dx,offset isr_into
    mov ah,25h
    mov al,4
    int 21h
    mov ax,@data
    mov ds,ax

    mov ah,9
    mov dx,offset msg_inst
    int 21h

    ; 测试1: 127+1 有符号溢出(结果128超出-128~127) -> OF=1
    mov al,127
    add al,1
    into               ; OF=1 -> 产生 4 号中断, 进我们的 ISR

    ; 测试2: 1+1 正常 -> OF=0
    mov al,1
    add al,1
    into               ; OF=0 -> 什么都不做, 直接穿过

    mov ah,9
    mov dx,offset msg_no
    int 21h

    ; 恢复原向量
    mov dx,old_ip
    mov ax,old_cs
    mov ds,ax
    mov ah,25h
    mov al,4
    int 21h
    mov ax,@data
    mov ds,ax

    mov ah,9
    mov dx,offset msg_rest
    int 21h

    mov ax,4c00h
    int 21h
main endp

; 新的 4 号中断服务程序: 打印溢出提示
isr_into proc far
    push ax
    push dx
    push ds
    mov ax,@data
    mov ds,ax
    mov ah,9
    mov dx,offset msg_ovf
    int 21h
    pop ds
    pop dx
    pop ax
    iret               ; 恢复 FLAGS/CS/IP
isr_into endp

; 打印 AX 的 4 位十六进制
print_hex4 proc near
    push bx
    push cx
    push dx
    mov cx,4
ph_loop:
    rol ax,1
    rol ax,1
    rol ax,1
    rol ax,1           ; 高4位转到低4位
    push ax
    and al,0fh
    cmp al,10
    jb ph_digit
    add al,'A'-10
    jmp ph_out
ph_digit:
    add al,'0'
ph_out:
    mov dl,al
    mov ah,2
    int 21h
    pop ax
    loop ph_loop
    pop dx
    pop cx
    pop bx
    ret
print_hex4 endp

newline proc near
    push dx
    mov dl,0dh
    mov ah,2
    int 21h
    mov dl,0ah
    mov ah,2
    int 21h
    pop dx
    ret
newline endp
end main