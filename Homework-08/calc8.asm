; ============================================================
; calc8.asm : 模块3 - 填 table (含人均收入计算)
; 提供 fill_table(远) 和 divdw(近, 供 print8 调用)
; ============================================================
data segment public 'DATA'
    extrn years:byte, revenue:dword, employees:word
data ends

table segment public
table ends

cseg_proc segment public 'CODE'
    assume cs:cseg_proc, ds:data, es:table
    public fill_table, divdw

; 填 table: 每行16字节, 同时算人均收入(取整)
fill_table proc far
    push bx
    push cx
    push dx
    push si
    push di
    mov cx,21
    xor si,si              ; si = 第几年 (0..20)
    xor di,di              ; di = table 行偏移
ft_loop:
    ; 年份: 4 字符复制 (ds:years -> es:table)
    mov ax,si
    shl ax,1
    shl ax,1               ; ax = si*4 (年份串偏移)
    mov bx,ax              ; bx = si*4 (收入/年份都用)
    push si
    mov si,offset years
    add si,ax
    movsw                  ; 复制2字节
    movsw                  ; 再2字节 -> 共4字符
    pop si
    mov al,' '
    stosb                  ; [4] 空格
    ; 收入 dword -> table[5..8]
    mov ax,word ptr revenue[bx]
    mov dx,word ptr revenue[bx+2]
    mov es:[di],ax
    mov es:[di+2],dx
    add di,4
    mov al,' '
    stosb                  ; [9] 空格
    ; 雇员 word -> table[10..11]
    mov ax,si
    shl ax,1               ; si*2
    mov bx,ax
    mov ax,employees[bx]
    mov es:[di],ax
    add di,2
    ; 人均 = 收入 / 雇员 (32位/16位除法)
    push cx                ; 保存外层循环计数器
    mov ax,si
    shl ax,1
    mov bx,ax              ; si*2 (雇员索引)
    mov cx,employees[bx]   ; cx = 除数(雇员)
    push cx                ; 除数先存到栈上
    mov ax,si
    shl ax,1
    shl ax,1               ; si*4 (收入索引)
    mov bx,ax
    mov ax,word ptr revenue[bx]
    mov dx,word ptr revenue[bx+2]
    pop cx                 ; 取回除数
    div cx                 ; DX:AX / CX -> AX=商(人均)
    pop cx                 ; 恢复循环计数器
    mov es:[di],ax
    add di,2
    mov al,' '
    stosb                  ; [14] 空格
    mov al,0
    stosb                  ; [15] 补 0
    inc si
    loop ft_loop
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
fill_table endp

; 32位数除以 10: 输入 DX:AX, 输出 DX:AX=商, CX=余数
; 公式: X=H*65536+L, X/10 = int(H/10)*65536 + (H%10*65536+L)/10
; 这样商永远能放进 16 位, 避免直接除产生的溢出
divdw proc near
    push bx
    mov bx,ax             ; 存 L
    mov ax,dx             ; ax = H
    mov dx,0
    mov cx,10
    div cx                ; ax = H/10, dx = H%10
    push ax               ; 存商的高16位
    mov ax,bx             ; ax = L, dx = H%10
    div cx                ; (H%10):L / 10 -> ax=商低16位, dx=余数
    mov cx,dx             ; cx = 余数
    pop dx                ; dx = 商高16位
    pop bx
    ret
divdw endp
cseg_proc ends
end