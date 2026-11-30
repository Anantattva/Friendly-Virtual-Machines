ENTRY(main)

SECTIONS
{
  . = 0x0;
  .text : {
    *(.text.main)
    *(.text .text.*)
  }
  /DISCARD/ : {
    *(.comment .note* .eh_frame* .riscv.attributes)
  }
}
