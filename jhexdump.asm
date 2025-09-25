; Hex dump
; Version 1.0 By: Joey DeFrancesco
; Date: Circa High School (2007ish)?
;
; Build with:
;	nasm -f elf -g -F stabs hexdump.asm  - Assemble program
;	ld -o hexdump hexdump.o              - Link and create executable (ELF IA_32)
;   or use new Makefile

BITS 32			; 32 bit code
Section .bss	; Uninitialized data...

	BUFFLEN EQU 10
	Buff resb BUFFLEN


Section .data	; Section containing uninitialized data

	; Display our 16 byte line of hex data
	DumpLin: db " 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 "
	DUMPLEN	 EQU $-DumpLin
	ASCLin: db "|................|", 10
	ASCLEN EQU $-ASCLin
	FULLLEN EQU $-DumpLin

	; HexDigits table to convert numeric values to their hex equivalents.
	HexDigits:	db "0123456789ABCDEF"

	; ASCII character translation table - accessed using XLAT intruction
	; 	non-printable characters are represented with dots (2EH
	DotXlat:
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 20h,21h,22h,23h,24h,25h,26h,27h,28h,29h,2Ah,2Bh,2Ch,2Dh,2Eh,2Fh
		db 30h,31h,32h,33h,34h,35h,36h,37h,38h,39h,3Ah,3Bh,3Ch,3Dh,3Eh,3Fh
		db 40h,41h,42h,43h,44h,45h,46h,47h,48h,49h,4Ah,4Bh,4Ch,4Dh,4Eh,4Fh
		db 50h,51h,52h,53h,54h,55h,56h,57h,58h,59h,5Ah,5Bh,5Ch,5Dh,5Eh,5Fh
		db 60h,61h,62h,63h,64h,65h,66h,67h,68h,69h,6Ah,6Bh,6Ch,6Dh,6Eh,6Fh
		db 70h,71h,72h,73h,74h,75h,76h,77h,78h,79h,7Ah,7Bh,7Ch,7Dh,7Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh
		db 2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh,2Eh

Section .text ; Section containing code

;---------------------------------------------------------------------
; ClearLine: function to clear a hexdump line string to 16 zero values
; ARGS: None
; RETURN: None
; CALLS (other functions this procedure calls): DumpChar

ClearLine:

	pushad ; save callers registers
	mov edx, 15	; 16 pokes starting from 0

.poke:
	mov eax, 0
	call DumpChar	; insert '0' into hex dump string
	sub edx, 1 		; use sub not dec (dec does not have CF flag etiquette)
	jae	.poke       ; Loop back if EDX >= 0
	popad			; restore callers registers (GP)
	ret				; return to caller and pick up with next instruction

;--------------------------------------------------------------------
; DumpChar:	place values in a hexdump string
; ARGS:	8-bit value to be poked in EAX.
;		Position of value in the line. (where we will place the value)
; MODIFIES: EAX, ASCLin, DumpLin
; RETURN: None
; CALLS: None

DumpChar:

	push ebx 	; save callers EBX
	push edi	; Save callers EDI

; First handle ASCII portion of dumpline
	mov bl, byte [DotXlat+eax]	; Non printables translated into a dot
	mov byte [ASCLin+edx+1], bl	; Commit changes to ASCII portion of string

; Insert Hex-equivalents of input char to hex portion of dump line
	mov ebx, eax				; save second copy of input char
	lea edi, [edx*2+edx]		; Calc offset into string (EDX x 3)

; Look up low nybble character and insert it into the string:
	and eax, 0000000Fh			; Bit mask to get lower nybble of the byte
	mov al, byte [HexDigits+eax]	; find char equiv of the nybble
	mov byte [DumpLin+edi+2], al	; write char equiv to line string

; Look up high nybble character and insert it into the string:
	and ebx, 000000F0h 				; mask low nybble
	shr ebx, 4
	mov bl, byte [HexDigits+ebx]	; find char equiv of nybble
	mov byte [DumpLin+edi+1], bl	; write new obtained char to our dump string

; Done - clean up and go home
	pop edi
	pop ebx
	ret		; return to caller

;---------------------------------------
; PrintLine:	Displays DumpLin to stdout
; IN: None
; RETURN: None
; CALLS: sys_write

PrintLine:
	pushad		; Save caller's GP registers
	mov eax, 4	; sys_write
	mov ebx, 1
	mov ecx, DumpLin    ; file desc (stdout)
	mov edx, FULLLEN	; size of line string
	int 80h
	popad				; restore all caller's GP regs
	ret					; return to caller


;--------------------------------------
; LoadBuff: Fills buffer with data from stdin via sys_read
; IN: None
; RETURN: number of bytes read in EBP
; CALLS: sys_write

LoadBuff:
	push eax			; save caller's EAX EBX, EDX
	push ebx
	push edx

	mov eax, 3 			; sys_read call
	mov ebx, 0			; stdin
	mov ecx, Buff 		; pass offset of buffer to read into
	mov edx, BUFFLEN	; length of buffer
	int 80h 			; call kernel

	mov ebp, eax
	xor ecx, ecx
	pop edx				; restore callers registers
	pop ebx
	pop eax				; restore caller's EAX
	ret

; **********************************
; main() - entry point of the program
	GLOBAL _start

_start:

	nop			; for gdb
	nop

; Initialization before loop begins
	xor esi, esi		; byte counter set to 0
	call LoadBuff		; read first buffer of data from stdin
	cmp ebp, 0			; if ebp == 0, sys_read had reached EOF
	jbe Exit			; if we read in zero or less (error) we exit

; Convert buffer from binary values to hexadecimal
Scan:

	xor eax, eax	; Clear EAX to 0
	mov al, byte [Buff+ecx]
	mov edx,esi			; copy total counter into edx
	and edx, 0000000Fh
	call DumpChar		; call procedure to poke chars into hex dump line

; increment buffer pointer to next char
	inc esi
	inc ecx
	cmp ecx, ebp
	jb .modTest			; We have processed all characters in the buffer
	call LoadBuff		; go fill the buffer again
	cmp ebp, 0
	jbe	Done

; see if we're at end of block of 16 and need to display the line
.modTest:
	test esi, 0000000Fh		; test lower four bits in counter for 0
	jnz Scan
	call PrintLine			; ... print out hex line
	call ClearLine			; clear hex dump line to zeros
	jmp Scan				; back to scanning the buffer

; All done! Let's end this party:

Done:
	call PrintLine			; Print the leftovers line
Exit:	mov eax, 1
		mov ebx, 0
		int 80h				; kernel call to leave
