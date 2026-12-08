# GCC toolchain for FANUC C-Executor #

This repository provides an unofficial Windows based toolchain, enabling you to compile C programs for CNC FANUC 30i series controllers (and maybe some other old model too). This project is not affiliated with or officially endorsed by FANUC. Instead of relying on commercial compilers like Diab-Compiler, this repository contains a Makefile for NMAKE in Windows that leverages the GCC toolchain to build and generate C-EXE executables.

## Prerequisites ##

1. **Windows OS** (tested on Windows 11)
2. **nmake.exe** (provided, or installed with Visual Studio or as a [standalone tool](https://visualstudio.microsoft.com/it/downloads/#build-tools-for-visual-studio-2022))
3. **[.NET Framework 3.5](https://www.microsoft.com/it-it/download/details.aspx?id=21)** 
   * *Tip for Windows 10/11:* You can quickly enable it via Command Prompt or PowerShell (run as Administrator) without downloading an installer:
     ```powershell
     DISM /Online /Enable-Feature /FeatureName:NetFx3 /All
     ```
4. **PowerPC EABI Toolchain:** Before using this Makefile, you must install the required GCC toolchain for PowerPC. You can download it from the following link: [PowerPC EABI Toolchain](https://gnutoolchains.com/powerpc-eabi/)

Tested with version 4.9. Remember to add the `bin` folder to your PATH using PowerShell:  
```powershell
$env:PATH = "C:\SysGCC\powerpc-eabi\bin;" + $env:PATH
```

## Features ##

* **Cross-compilation:** Utilizes GCC for PowerPC targets.
* **Memory configuration:** Supports various memory configurations for the CNC FANUC 30i series.
* **Customizable:** Easily adapt the Makefile for your specific needs.

## Usage ##

1. Clone this repository:
```bash
git clone https://github.com/mesanabinladen/Fanuc_CEXE_GCC.git
cd Fanuc_CEXE_GCC
```

2. Install the PowerPC EABI toolchain from the link above and ensure it is added to your system's PATH.

3. You can define custom configurations for memory management or other specific requirements. Refer to the `Makefile` for existing examples and modify as needed.

4. Add or modify your code in:
	
	tsk1main.c
	tsk2main.c
	tsk3main.c
	tsk4main.c
	tsk5main.c
	tsk6main.c
	sramver.c
	dramver.c
	VERSION.c

	**IMPORTANT:** The program entry point is not `main()` but `task_start()`.

5. Run the following command:
```powershell
.\compile.bat
```
Upon successful compilation, `cexec.mem` will be created in the root directory, along with all temporary files generated during the build process.

## Notes ##

* This project is intended for educational and non-commercial use.
* Verify FANUC CNC compatibility before deploying generated binaries.

## Disclaimer ##

This project is not affiliated with, endorsed by, or associated with FANUC. Use at your own risk.

## License ##

See the LICENSE file for license details.

## Contributing ##

Contributions are welcome! Please feel free to submit a Pull Request.
