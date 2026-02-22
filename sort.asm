; This program sorts an array of 8-bit integers stored in the label 'array' using the bubble sort algorithm, and outputs the before and after

bits 64

;|------------|
;| arg1 - buf |
;| arg2 - len |
;|------------|
%macro printmsg 2
    mov    eax, 1
    mov    edi, 1
    mov    esi, %1
    mov    edx, %2
    syscall
%endmacro

section  .data
    array    db 5, 2, 1, 4, 3 ; array to be sorted; can be changed to whatever
    len      equ $- array
    printbuf db 0x0, 0xA ; string buffer used to store character of number being printed (address will be moved to esi)
    msg_unsorted db  "Unsorted array:",0xA
    unsorted_len equ $- msg_unsorted
    msg_sorted   db  "Sorted array:",0xA
    sorted_len   equ $- msg_sorted

section .text
	global  _start

_start:
	printmsg msg_unsorted, unsorted_len
	call     printarray
	call     sort
	printmsg msg_sorted, sorted_len
	call     printarray
	mov      eax, 60
	mov      edi, 0
	syscall

sort:
	mov ecx, len; outer counter/limiter for swapping

outer:
	dec ecx
	jz  end; finished sorting

	xor edx, edx; inner index

inner:
	mov al, [array + edx * 1] ; using al/bl registers because we want only want 8 bits out of the array since it's a db
                              ;   moving into bigger registers will break, e.g. using ax will mov 0x0102 instead of just 0x01
	mov bl, [array + edx * 1 + 1]
	cmp al, bl
	jle no_swap ; array[n] <= array[n + 1] therefore no need to swap
	mov [array + edx * 1], bl ; writing to memory
	mov [array + edx * 1 + 1], al

no_swap:
	inc edx
	cmp edx, ecx ; continue swapping ...
	jl  inner ; finished swapping up to n, decrement and continue
	jmp outer

end:
	ret

; NOTE : Only works for single digit numbers
; The sort function still works for n > 9 however the console output will not be accurate
; I am too lazy to write a more complex printing function
; Using C stdlib is cheating :P
printarray:
	xor ebx, ebx

loopbegin:
	cmp   ebx, len
	je    loopend
	mov   eax, 1
	mov   edi, 1
	movzx esi, byte [array + ebx]
	mov   [printbuf], sil
	add   byte [printbuf], '0'
	mov   esi, printbuf
	mov   edx, 2
	syscall
	inc   ebx
	jmp   loopbegin

loopend:
	ret
