ENTRY(main)

SECTIONS
{
  . = 0x0;
  .text : {
    *(.text.main)
    *(.text .text.*)
  }
  .rodata : {
    *(.rodata .rodata.*)
  }
  . = ALIGN(4);
  .data : {
    *(.data .data.*)
  }
  .bss : {
    *(.bss .bss.*)
  }
  /DISCARD/ : {
    *(.comment .note* .eh_frame* .riscv.attributes)
  }
}
