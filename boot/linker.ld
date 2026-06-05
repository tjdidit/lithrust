ENTRY(_start)

SECTIONS {
    . = 0x100000;

    .text : {
        KEEP(*(.text._start))   /* force _start to be first */
        *(.text*)
    }

    .rodata : {
        *(.rodata*)
    }

    .data : {
        *(.data*)
    }

    .bss : {
        *(.bss*)
        *(COMMON)
    }

    /DISCARD/ : {
        *(.eh_frame*)
        *(.note*)
        *(.comment*)
    }
}