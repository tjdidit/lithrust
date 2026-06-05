KERNEL_ELF = ../target/i686-unknown-linux-gnu/debug/lithium

all: boot.bin

stage2.bin: stage2.asm
	nasm -f bin stage2.asm -o stage2.bin

kernel.bin: $(KERNEL_ELF)
	objcopy -O binary $(KERNEL_ELF) kernel.bin

$(KERNEL_ELF):
	cd .. && cargo build

boot.bin: stage1.asm stage2.bin kernel.bin
	nasm -f bin stage1.asm -o boot.tmp
	cat boot.tmp stage2.bin kernel.bin > boot.raw
	dd if=/dev/zero bs=512 count=2880 > boot.bin 2>/dev/null
	dd if=boot.raw of=boot.bin conv=notrunc 2>/dev/null

run: boot.bin
	qemu-system-x86_64 \
		-drive format=raw,file=boot.bin,index=0,media=disk \
		-m 32M

clean:
	rm -f *.bin *.tmp *.raw
	cd .. && cargo clean