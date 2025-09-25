ARCH := $(shell uname -m)

ifeq ($(ARCH),i686)
$(info 32-bit architecture detected. Can build!)
else
$(error This Makefile only supports 32-bit architecture. ABORTING!)
endif

NASM_FLAGS = -f elf -g -F stabs

jhexdump: jhexdump.o
	nasm $(NASM_FLAGS) -o jhexdump.o jhexdump.asm
	ld -o $@ jhexdump.o
