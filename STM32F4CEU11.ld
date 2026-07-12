/*STM32F4CEU11.ld*/

/*Set entry point to the Reset_Handler*/
ENTRY(Reset_Handler)

/*Memory section definition*/
MEMORY {
  FLASH (rx)      : ORIGIN = 0x08000000, LENGTH = 512K
  SRAM  (rwx)     : ORIGIN = 0x20000000, LENGTH = 128K
}

/*end of stack symbol*/
_estack = ORIGIN(SRAM)+LENGTH(SRAM);

/*symbols for dynamic memory allocation*/
_max_heap_size = 0x200;
_max_stack_size = 0x400;

/*section layout definition*/
SECTIONS
{
/*text section*/
    .text :
    {
        . = ALIGN(4);
        _stext = .;
        *(.isr_vector_table)
        *(.text)
        *(.rodata)
        . = ALIGN(4);
        _etext = .;
    }>FLASH

/*data section*/
    .data :
    {
        . = ALIGN(4);
        _sdata = .;
        *(.data)
        . = ALIGN(4);
        _edata = .;
    }>SRAM AT> FLASH

/*bss section*/
    .bss :
    {
        . = ALIGN(4);
        _sbss = .;
        *(.bss)
        . = ALIGN(4);
        _ebss = .;
    }>SRAM
}
