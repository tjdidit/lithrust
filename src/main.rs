#![no_std]
#![no_main]

use core::panic::PanicInfo;
use core::arch::global_asm;

#[panic_handler]
fn panic(_info: &PanicInfo) -> ! {
	loop {}
}

global_asm!(
    ".section .text._start",
    ".global _start",
    "_start:",
    "call kernel_main",
    "2: jmp 2b",
);


fn clear_screen() {
    let vga = 0xB8000 as *mut u8;
    unsafe {
        for i in 0..2000 {
            *vga.offset(i * 2) = b' ';       // character
            *vga.offset(i * 2 + 1) = 0x00;   // black on black
        }
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn kernel_main() -> ! {
    clear_screen();

    // Now write something clean
    let vga = 0xB8000 as *mut u8;
    unsafe {
        let msg = b"Lithium Operating System, NOW IN RUST!!";
        for (i, &byte) in msg.iter().enumerate() {
            *vga.offset(i as isize * 2) = byte;
            *vga.offset(i as isize * 2 + 1) = 0x0A; // green on black
        }
    }

    loop {}
}
#[unsafe(no_mangle)]
pub extern "C" fn rust_eh_personality() {}