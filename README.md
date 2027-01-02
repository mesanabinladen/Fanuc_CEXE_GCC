# GCC toolchain for FANUC C-Executor #

This repository provides an unofficial Windows-based toolchain, enabling you to compile C programs for CNC FANUC 30i series controllers (and potentially other compatible PowerPC-based models). This project is not affiliated with or officially endorsed by FANUC. Instead of relying on commercial compilers like Diab-Compiler, this repository provides an `NMAKE` build system for Windows that leverages the open-source PowerPC GCC toolchain and GNU binutils (`objcopy`, `objdump`, `gawk`) to build and package C-EXE `.mem` executables.

## Prerequisites ##

1. **Windows OS** (tested on Windows 11)
2. **nmake.exe** (provided, or installed with Visual Studio / [Build Tools for Visual Studio](https://microsoft.com))
3. **[.NET Framework 3.5](https://microsoft.com)** 
   * *Tip for Windows 10/11:* You can quickly enable it via Command Prompt or PowerShell (run as Administrator) without downloading an installer:
     ```powershell
     DISM /Online /Enable-Feature /FeatureName:NetFx3 /All
     ```
4. **PowerPC EABI Toolchain:** Before using this Makefile, you must install the required GCC toolchain for PowerPC. You can download it from [SysGCC PowerPC EABI Toolchain](https://gnutoolchains.com).

Tested with version 4.9. Remember to add the `bin` folder to your `PATH` using PowerShell:  
```powershell
$env:PATH = "C:\SysGCC\powerpc-eabi\bin;" + $env:PATH
```

## Features ##

* **100% Open-Source Build Pipeline:** Uses `powerpc-eabi-gcc`, `powerpc-eabi-ld`, `powerpc-eabi-objcopy`, `powerpc-eabi-objdump`, and `gawk` for compilation, linking, and byte-accurate binary extraction (no proprietary `elf2bin.exe` required).
* **Modular Per-Task Folder Structure:** Automatically compiles and links all `.c` and `.h` files placed inside dedicated `task1_src/` through `task6_src/` folders without needing to manually edit the `Makefile`.
* **Memory Configuration:** Supports various F-ROM, S-RAM, E-DRAM, and multi-application (`APL_ID`) configurations for FANUC 30i-A / 30i-B CNCs.
* **F-ROM Overflow Inspection (`cexe_error.mem`):** If the compiled application exceeds the configured `FROMSIZE`, the build still completes and generates `cexe_error.mem` for memory map and binary inspection.

## Project Structure ##

* `task1_src/` – Main task sources (entry point in `tsk1main.c` + any additional `.c`/`.h` modules)
* `task2_src/` – Communication task sources (`tsk2main.c` + additional modules)
* `task3_src/` – Alarm task sources (`tsk3main.c` + additional modules)
* `task4_src/` – Window task sources (`tsk4main.c` + additional modules)
* `task5_src/` – High-Level task sources (`tsk5main.c` + additional modules)
* `task6_src/` – Middle-Level task sources (`tsk6main.c` + additional modules)
* `sramver.c`, `dramver.c`, `VERSION.c` – Optional root-level version/memory descriptor files
* `FANUCLIB/` – Required FANUC C-Executor headers, libraries, linker templates, and packaging utilities (`MAKE_SYS.AWK`, `MAKE_ADR.AWK`, etc.)

## Build Architecture & Memory Flow ##

Because FANUC C-Executor runs directly from F-ROM (`0x50000000+`) without a standard `crt0` startup routine to zero-out `.bss` RAM at boot, the build system uses `-fno-zero-initialized-in-bss` so that zero-initialized variables (e.g., `int x = 0;`) are placed in `.data`/`.sdata` and explicitly written as `0x00` bytes into the final `.mem` image instead of `0xFF`. Unused functions and variables are stripped via `--gc-sections`.

```text
================================================================================
 1. COMPILATION STAGE (C Source -> Object Files .O)
    Tool: powerpc-eabi-gcc (-ffunction-sections -fdata-sections
                            -fno-zero-initialized-in-bss)
================================================================================

  [ tsk1main.c .. tsk6main.c / VERSION.c ]
        |
        +---> Functions (e.g., task_start) ------> .text.task_start
        |
        +---> String literals ("page") ----------> .rodata.str1.4
        |
        +---> Non-zero variables (int a = 1;) ---> .sdata.a  (or .data.a)
        |
        +---> Zero-init variables (int b = 0;) --> .sdata.b  (or .data.b)
        |     (-fno-zero-initialized-in-bss prevents placement in .sbss/.bss)
        |
        +---> Uninitialized variables (int c;) --> COMMON / .sbss.c
        |     (no bytes written to ROM; will read as 0xFFFFFFFF if not initialized)
        |
        v
  [ tsk1main.o .. tsk6main.o, VERSION.o, ... ]


================================================================================
 2. STEP 1: SIZE CALCULATION (Preliminary Link)
    Tool: SELECTXT + SED + powerpc-eabi-ld (--gc-sections) + GAWK
================================================================================

  [ STEP1_adr.LNK ] + [ .O files + FANUCLIB objects ]
        |
        +---> Linker (--gc-sections) strips unused functions and variables
        |     (listed under "Discarded input sections" in .MAP files)
        |
        +---> Generates temporary executables (STEP1_1.ELF .. STEP1_6.ELF)
        |     and preliminary memory maps (STEP1_1.MAP .. STEP1_6.MAP)
        |
        +---> CHK_LEN1.AWK + CHK_LEN2.AWK parse sizes and compute exact
              F-ROM offsets for every active task (TASK1_TOP, etc.)
        |
        v
  [ TASKALEN.DAT ] (address & length substitution script)


================================================================================
 3. STEP 2: FINAL LINKING & ADDRESS RELOCATION
    Tool: SELECTXT + SED + powerpc-eabi-ld (--gc-sections)
================================================================================

  [ STEP2_adr.LNK ] + [ TASKALEN.DAT ] ---> [ TASK1.LNK .. TASK6.LNK ]
                                                   |
  [ .O files + FANUCLIB objects ] -----------------+
        |
        v
  powerpc-eabi-ld relocates all sections to physical F-ROM addresses (0x50000000+):
   - 0x50000000 : .romheada1 (FANUC system header)
   - 0x5000014C : .ver_data  (VERSION.c)
   - 0x50000160 : .romhead1..6 (task_start entry vectors)
   - 0x50000224 : .text, .rodata, .data, .sdata, .bss, .sbss (Task 1..6)
   - 0x50001384 : .cexe_env, .jmp_table (FOCAS & FANUC system calls)
        |
        +---> Generates [ TASK1.ELF .. TASK6.ELF ]
        +---> Generates [ map\task1.map .. map\task6.map ]
              (exact symbol addresses and section layout)


================================================================================
 4. STEP 3: MEMORY CHECK & BINARY PACKAGING
    Tool: SIZE_CHK.BAT + objcopy + binmerge + SET_MULT + CRC_CEXE
================================================================================

  [ TASKALEN.DAT ] ---> SIZE_CHK.BAT (verifies total size <= FROMSIZE)
        |
        v
  powerpc-eabi-objcopy -O binary --gap-fill=0xFF:
   - Extracts raw binary images (.bn1) from TASK1.ELF .. TASK6.ELF
   - .text, .rodata, .data, .sdata ---> written with exact bytes (e.g., 0x00)
   - .bss, .sbss (empty/alloc) ------> filled with 0xFF (--gap-fill=0xFF)
   - Unused F-ROM up to FROMSIZE ----> padded with 0xFF (--pad-to)
        |
        v
  binmerge + rom_head.bin + SET_MULT + CRC_CEXE:
   - Prepends 0x300-byte header, merges tasks at offsets, sets APL_ID & CRC
        |
        v
  [ CEXEC.MEM ]  <--- Ready to load into FANUC CNC F-ROM
```

## Usage ##

1. Clone this repository:
```bash
git clone https://github.com
cd Fanuc_CEXE_GCC
```

2. Install the PowerPC EABI toolchain from the link above and ensure its `bin` folder is added to your system's `PATH`.

3. Configure memory settings (`FROMSIZE`, `SRAM_LEN`, `EXP_DRAMSIZE`, `SYS_TYPE`, `PMCMEM_D`, `APL_ID`) at the top of the `Makefile` as needed.

4. Add or modify your C source and header files inside the corresponding task directories:
   * `task1_src/` (`tsk1main.c`, etc.)
   * `task2_src/` (`tsk2main.c`, etc.)
   * `task3_src/` (`tsk3main.c`, etc.)
   * `task4_src/` (`tsk4main.c`, etc.)
   * `task5_src/` (`tsk5main.c`, etc.)
   * `task6_src/` (`tsk6main.c`, etc.)

   Any `.c` file placed inside `taskX_src/` is automatically discovered, compiled, and linked into `TASKX.ELF`.

   **IMPORTANT:** Each task entry point in C-Executor is defined according to the FANUC C-Executor specification (e.g., `task_start()`), not standard `main()`.

5. Run the build script from the repository root:
```powershell
.\compile.bat
```
* Upon successful compilation within F-ROM limits, **`cexec.mem`** (or `cexe2.mem` / `cexe3.mem` depending on `APL_ID`) is generated in the root directory.
* If the application exceeds the configured `FROMSIZE`, a warning is displayed and **`cexe_error.mem`** is generated so you can inspect the resulting binary and `.map` files in `.\map\`.

## Notes ##

* This project is intended for educational and non-commercial use.
* Always verify FANUC CNC compatibility (and test on CNC Guide when possible) before deploying generated `.mem` binaries to a physical machine.

## Disclaimer ##

This project is not affiliated with, endorsed by, or associated with FANUC. Use at your own risk.

## License ##

See the LICENSE file for license details.

## Contributing ##

Contributions are welcome! Please feel free to submit a Pull Request.
