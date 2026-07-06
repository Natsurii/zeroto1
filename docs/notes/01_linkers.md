# The Linkers
The linkers aka linker scripts `.ld` are part of build process where we define the memory boundaries and sections to be used by firmware. The linker script doesn't populate data but only helps to organize the memory during startup.

## STM32 Memory Model
The STM32 memory consists of various areas. This can be seen in the reference manual of the chip. This note focuses on the STM32F411CE respectively.

### Flash Memory
One of the critical area is the flash. This memory space is a non-volatile memory area which means that whenever the power source was cutoff the data inside of this memory space retains. This memory is ideal on storing some data that doesn't needed to be written regularly. Due to its non-volatile nature, there is only a given lifespan on programming and erasing it. In STM32, there is a built in error correction mechanism to correct any identfied errors during storing the data or retrieving it.
Usually the flash memory are read-only in nature and starts on the address `0x08000000`. The size on it depends on the type of STM32 but for STM32F4CEU it is `512KB`.
The vector table location is usually starts on `0x08000004`.

### SRAM
Unlike the flash, the SRAM is a volatile memory, where the power was interrupted the data contents of this memory space is lost. It is called a volatile memory for some reason. This SRAM serves as high speed data buffer exchange where the temporary variables of the code stored here. 
Usually the SRAM are read and write, also starts on `0x20000000`. The size of SRAM for STM32CEU411 is around `128KB`.

### Peripheral Memory
Unlike the two, flash and SRAM, the peripheral memory is a memory space dedicated for interfacing the peripherals of the board. Peripherals are the ADC, DAC, GPIO, UART, SPI and etc, which are the components of the chip that also varies depends on what type of chip is it in. The peripheral memory space is made up of registers that can be used to configure these peripherals. This is called memory mapped input/output, which is a technique where the hardware peripherals can be used by accessing the memory mapped registers of the peripheral.

## Linker scripts
The script is used after the assembler was able to compile the object files, linker script was used to relocate the object files on the given instructions based on the script.
The firmware code contains the different sections of the code, for example, a variable resides the `.data` of the code while the `.code` itself.

### Linker sections
There a different sections within the object file that has unique name and size with specific atributes that dicates how they should be treated.

1. **Loadable Sections** - These sections that is being loaded to the memory during runtime. Essential for the execution of program and include the executable code and initialize data.
2. **Allocatable Sections** - These sections that doesn't carry any data content but they signals that the certain memory area should be reserved. These are the uninitialize data that will be defined during runtime.
3. **Non-loadable and non-allocatable sections** - Sections of memory that contains debugging information or metadata for development process but it is not required for program execution.

### Types of address during linking process
It is crucial for linking process in determination of address for each allocable and loadable output section. Sometimes both are the same and identical. 

1. **Virtual memory address (VMA)** - This address represents where the section will reside in memory during execution of the output file. It is the runtime address used by the system to access the section's data or instructions.
2. **Load memory address (LMA)** - This is the address where the section is physically loaded into memory.

An exception on this when the data section is initially loaded into flash memory then copied 
to SRAM upon startup.

### Address relocation and relocator
The output file produeced by the linker is not immediately usable for target microcontroller. Because different sections during the linking process do not necessary correspond to the actual memory layout of the target device. There fore these address must be relocation to match the target's memory space accurately.

In the GNU toolchain, the locator functionality is integrated into the linker, streamlining the process of address relocation. This capability ensures that the final executable is correctly mapped to the microcontroller's memory, making it ready for execution. 

## Key components of the linker script
Each of the components of the linker script plays role to ensure the firmware is correctly placed within the microcontroller's memory.

### Memory layout
Part of the linker where the layout of flash and SRAM are defined. This include the start of the address of each memory location and their sizes. 

### Section definitions
The linker script also defined where the different sections of the program are placed.

1. **.text** - This is the section where the program code is placed. It is usually positioned on the start of flash memory. This is only a read only section. Generally starts on lower region of the flash memory. eg. `0x00000000`  relocated to -> `0x08000000`.

2. **.bss (Block started by symbol)** - section of uninitialized static variables. Resides on the SRAM which is read-writable. Typically initialized @ value `0` on startup.

3. **.data** - contains the intitialized global and static variables, have initial values specified in the code. During runtime, the `.data` section are typically copied from FLASH to SRAM to allow faster access and modification. Copying these values from FLASH to SRAM is handled by **startup code**. Executed before the main function of the program.

4. **.rodata** - usually section for constant data, like string literals and constant arrays. Read only and stored in FLASH.

5. **.heap and .stack** - Sections used for dynamic memory allocation and function call stacks they are part of SRAM.

### Options and symbols

1. **Options** - commands in the linker script that influence the behaviour of the linker. The linker usually have directives containing the entry point of the program or the memory layout of the microcontroller.

2. **Symbols** - are identifiers that acts as placeholders or reference to specific memory locations, values or addresses within the microcontroller memory space. Can be used to **represent the start and the end** of addresses of memory sections or specific variables of the program. 

## Linker script directives

### `MEMORY` directive
Defines the microcontroller memory regions. 1 line in `MEMORY` directive = 1 distinct area of memory. Contains the name, start address and size. Allows us to define the memory layout of the device. 

#### Syntax
```ld
MEMORY
{
  name (attributes) : ORIGIN = origin, LENGTH = length
}
```
- `name` - the identifier of the region
- eatttributes` - access permissions of the region
- `ORIGIN` - defines the start of address
- `LENGTH` - Specifies the size of memory region

The following list of attributes is used to determine the access permission of the memory.
- `r` - read only. Usually used on executable code or constants.
- `w` - write only. Usually stores data dynamically.
- `x` - attribute where the executable code resides.
- `rw` - read-write. Used on SRAM where temporary data and variables stored and modified.
- `rx` - read-executable. Often used for flash memory to indicate the memory region where we can read and execute.
- `rwx` - read-write-executable - Less commonly used due to security and system stability consideration. Applicable in certain development or debug scenearios.
- `empty` - no permissions by default. Special cases where FW handles/modify the permissions.

### `ENTRY` directive
Defines the entry point of the program which executes the first piece of code upon reset.

#### Syntax
```ld
ENTRY(SymbolName)
```

### `SECTIONS` directive

Defines the mapping and ordering of sections from input files into output files

#### Syntax
```ld
SECTIONS
{
  .output_section_name address :
  {
    input_section_information
  } >memory_region [AT>load_address] [ALIGN(expression)] [:phdr_expression] [=fill_expression]

}
```
- `output_section_name` - name given to the output section. Ususally the `.text`, `.bss`, or `.data`
- `address` - optional and specifes the start address of section of the memory. Often blank so that the linker set the address based on the order of the sections and memory regions defined in the script.
- `input_section_information` - determines the input sections from compiled object files should be included in this output section. E.g. wildcard are used (`*(.text)`) to all `.text` in the object files should be reside to this memory output section.
- `>memory_region` - assign the specific region based on the `MEMORY` directives. We uses this to tell the linker what memory map should reside this section. E.g. the code sections should reside on `FLASH` regions, so we use `.code {} >FLASH`
- `[AT>load_address]` - another optional and specifies the load address of the section. Useful in some scenarions where execution address is different from loading address.
- `[ALIGN(expression)]` - Optional and aligns the start to a n daddres that meet the specific alignment requirements for speed and compatibility
- `[:phdr_expression]` - Optional and associates a specific section to a program header, which is part of Executable Linkable Format (ELF) file. ELF provides data to system loader about the information on how to load and execute the different segments of a program.
- `[=fill_expression]` - optional and specifies a byte value to fill the gapps in between sections or at the end to reach a certain alignment.

### `KEEP` directive
This directive ensures that specific symbols or sections are not removed by the linker during optimization, even the linker thinks it is unoptimized or unused. Crucial for vector tables and initialization functions that must be present in binary.

#### Syntax
```ld
KEEP(section)
```


### `>region` directive
Tells the linker to place the particular section to specific region.

#### Syntax
```ld
section >region
```

### `ALIGN` directive
Adjust the location counter to align with specified boundaries. The counter tracks the current memry address allocated by linker for placing sections or parts of the output file during linking. It is also a builtin varbile where liker is placing sections or parts of the output file during the linking process and it is denoted by a dot `(.)` in linker scripts.

The align directive should have a expression must be in power of two.

#### Syntax
```ld
. = ALIGN(expression);
```

