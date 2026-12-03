; ============================================================
; main8.asm : 模块2 - 主程序
; DS=data, ES=table, 远调用 fill_table / print_table
; ============================================================
data segment public 'DATA'
data ends

table segment public
table ends

stack8 segment stack
    db 400h dup(?)
stack8 ends

cseg_main segment public 'CODE'
    assume cs:cseg_main, ds:data, es:table, ss:stack8
    extrn fill_table:far, print_table:far
main proc far
    mov ax,data
    mov ds,ax
    mov ax,table
    mov es,ax
    call far ptr fill_table
    call far ptr print_table
    mov ax,4c00h
    int 21h
main endp
cseg_main ends
end main