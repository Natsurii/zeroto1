MEMORY {
  FLASH (rx)      : ORIGIN = 0x08000000, LENGTH = 512K
  RAM (xrx)       : ORIGIN = 0x20000000, LENGTH = 128K
}

_estack = ORIGIN(RAM)+LENGTH(RAM);

_max_heap_size = 0x200;
_max-stack_size = 0x400;

SECTIONS
{
  .isr_vector :
  {
    . = ALIGN(4);
    KEEP()
  }
}
