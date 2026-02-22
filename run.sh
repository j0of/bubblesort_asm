mkdir -p bin
nasm -felf64 -o bin/sort.o sort.asm
ld -o bin/sort bin/sort.o
bin/sort
