#[]

set BIN_PATH=.\step3
set OBJCOPY=powerpc-eabi-objcopy
set OBJDUMP=powerpc-eabi-objdump
set GAWK=..\%TOOLPATH%\GAWK
set BMG=..\%TOOLPATH%\binmerge
set MLT=.\%TOOLPATH%\SET_MULT
set CRC=.\%TOOLPATH%\CRC_CEXE
set WR_HEAD=.\%TOOLPATH%\wr_head
set PRT=.\%TOOLPATH%\cex_prot

@rem pushd %BIN_PATH%
cd %BIN_PATH%

if exist *.bn1 del *.bn1 > NUL
if exist *.bn2 del *.bn2 > NUL

set BASE_ELF=..\task1.elf
if not exist "%BASE_ELF%" set BASE_ELF=..\task2.elf
if not exist "%BASE_ELF%" set BASE_ELF=..\task3.elf
if not exist "%BASE_ELF%" set BASE_ELF=..\task4.elf
if not exist "%BASE_ELF%" set BASE_ELF=..\task5.elf
if not exist "%BASE_ELF%" set BASE_ELF=..\task6.elf

set PAD_ADDR=0x50100000
set BIN_OFF=30
if exist ..\STEP3\SIZE_ERR.FLG set F_SIZE=2_0M

if "%F_SIZE%"=="0_5M" (set PAD_ADDR=0x50080000 & set BIN_OFF=20)
if "%F_SIZE%"=="1_0M" (set PAD_ADDR=0x50100000 & set BIN_OFF=30)
if "%F_SIZE%"=="2_0M" (set PAD_ADDR=0x50200000 & set BIN_OFF=40)
if "%F_SIZE%"=="3_0M" (set PAD_ADDR=0x50300000 & set BIN_OFF=50)
if "%F_SIZE%"=="4_0M" (set PAD_ADDR=0x50400000 & set BIN_OFF=60)
if "%F_SIZE%"=="5_0M" (set PAD_ADDR=0x50500000 & set BIN_OFF=70)
if "%F_SIZE%"=="6_0M" (set PAD_ADDR=0x50600000 & set BIN_OFF=80)
if "%F_SIZE%"=="1_5M" (set PAD_ADDR=0x50180000 & set BIN_OFF=90)
if "%F_SIZE%"=="2_5M" (set PAD_ADDR=0x50280000 & set BIN_OFF=A0)
if "%F_SIZE%"=="3_5M" (set PAD_ADDR=0x50380000 & set BIN_OFF=B0)
if "%F_SIZE%"=="7_0M" (set PAD_ADDR=0x50700000 & set BIN_OFF=C0)
if "%F_SIZE%"=="8_0M" (set PAD_ADDR=0x50800000 & set BIN_OFF=D0)
if "%F_SIZE%"=="9_0M" (set PAD_ADDR=0x50900000 & set BIN_OFF=E0)
if "%F_SIZE%"=="A_0M" (set PAD_ADDR=0x50A00000 & set BIN_OFF=F0)
if "%F_SIZE%"=="B_0M" (set PAD_ADDR=0x50B00000 & set BIN_OFF=100)
if "%F_SIZE%"=="C_0M" (set PAD_ADDR=0x50C00000 & set BIN_OFF=110)
if "%F_SIZE%"=="D_0M" (set PAD_ADDR=0x50D00000 & set BIN_OFF=120)
if "%F_SIZE%"=="E_0M" (set PAD_ADDR=0x50E00000 & set BIN_OFF=130)
if "%F_SIZE%"=="F_0M" (set PAD_ADDR=0x50F00000 & set BIN_OFF=140)
if "%F_SIZE%"=="16MB" (set PAD_ADDR=0x51000000 & set BIN_OFF=150)
if "%F_SIZE%"=="AUTO" (set PAD_ADDR=0x5FROM_END & set BIN_OFF=FROM_NAME)

%OBJCOPY% -O binary --gap-fill=0xff --pad-to=%PAD_ADDR% --only-section=.romheada1 %BASE_ELF% cexe.bn1
%BMG% cexe.bn1 100 ..\%TOOLPATH%\bindata.dat %BIN_OFF% c

%BMG% cexe.bn1 160 ..\%TOOLPATH%\bindata.dat 0 14
copy /b ..\%TOOLPATH%\rom_head.bin cexe.bn2 > NUL

%OBJDUMP% -h %BASE_ELF% | %GAWK% -f ..\%TOOLPATH%\MAKE_SYS.AWK > merge_sys.bat
call merge_sys.bat

#[1]
%OBJCOPY% -O binary --gap-fill=0xff --only-section=.text --only-section=.rodata --only-section=.data --only-section=.sdata --only-section=.cexe_code ..\task1.elf task1.bn1
%BMG% cexe.bn1 TASK1_TOP task1.bn1 0 TASK1_LEN
%GAWK% -f ..\%TOOLPATH%\MAKE_ADR.AWK TASK1_TOP > adr1.bn1
%BMG% cexe.bn1 160 adr1.bn1 0 4
#[2]
%OBJCOPY% -O binary --gap-fill=0xff --only-section=.text --only-section=.rodata --only-section=.data --only-section=.sdata --only-section=.cexe_code ..\task2.elf task2.bn1
%BMG% cexe.bn1 TASK2_TOP task2.bn1 0 TASK2_LEN
%GAWK% -f ..\%TOOLPATH%\MAKE_ADR.AWK TASK2_TOP > adr2.bn1
%BMG% cexe.bn1 164 adr2.bn1 0 4
#[3]
%OBJCOPY% -O binary --gap-fill=0xff --only-section=.text --only-section=.rodata --only-section=.data --only-section=.sdata --only-section=.cexe_code ..\task3.elf task3.bn1
%BMG% cexe.bn1 TASK3_TOP task3.bn1 0 TASK3_LEN
%GAWK% -f ..\%TOOLPATH%\MAKE_ADR.AWK TASK3_TOP > adr3.bn1
%BMG% cexe.bn1 168 adr3.bn1 0 4
#[4]
%OBJCOPY% -O binary --gap-fill=0xff --only-section=.text --only-section=.rodata --only-section=.data --only-section=.sdata --only-section=.cexe_code ..\task4.elf task4.bn1
%BMG% cexe.bn1 TASK4_TOP task4.bn1 0 TASK4_LEN
%GAWK% -f ..\%TOOLPATH%\MAKE_ADR.AWK TASK4_TOP > adr4.bn1
%BMG% cexe.bn1 16c adr4.bn1 0 4
#[5]
%OBJCOPY% -O binary --gap-fill=0xff --only-section=.text --only-section=.rodata --only-section=.data --only-section=.sdata --only-section=.cexe_code ..\task5.elf task5.bn1
%BMG% cexe.bn1 TASK5_TOP task5.bn1 0 TASK5_LEN
%GAWK% -f ..\%TOOLPATH%\MAKE_ADR.AWK TASK5_TOP > adr5.bn1
%BMG% cexe.bn1 170 adr5.bn1 0 4
#[6]
%OBJCOPY% -O binary --gap-fill=0xff --only-section=.text --only-section=.rodata --only-section=.data --only-section=.sdata --only-section=.cexe_code ..\task6.elf task6.bn1
%BMG% cexe.bn1 TASK6_TOP task6.bn1 0 TASK6_LEN
%GAWK% -f ..\%TOOLPATH%\MAKE_ADR.AWK TASK6_TOP > adr6.bn1
%BMG% cexe.bn1 174 adr6.bn1 0 4
#[]

copy /b cexe.bn2 + cexe.bn1 > NUL
@rem popd
cd ..

if not defined APL_ID set APL_ID="1"

:l_apl1
if not %APL_ID%=="1" goto l_apl2
set NEWMEMFILE=cexec.mem
goto l_generate

:l_apl2
if not %APL_ID%=="2" goto l_apl3
set NEWMEMFILE=cexe2.mem
goto l_generate

:l_apl3
if not %APL_ID%=="3" goto l_generate
set NEWMEMFILE=cexe3.mem
goto l_generate

:l_generate
if exist %NEWMEMFILE% del %NEWMEMFILE% > NUL

copy %BIN_PATH%\cexe.bn2 %NEWMEMFILE% > NUL

if not "%F_SIZE%"=="AUTO" goto l_edram
%WR_HEAD% %NEWMEMFILE% 18A UNIT_SIZE 2 > NUL

:l_edram
if not "%E_DRAM%"=="ON" goto l_prot
%WR_HEAD% %NEWMEMFILE% 1AE 1 1 > NUL

:l_prot
if not "%M_PROT%"=="ON" goto l_sram
%PRT% %NEWMEMFILE%

:l_sram
%WR_HEAD% %NEWMEMFILE% 248 SRAM_TOP 4 > NUL
%WR_HEAD% %NEWMEMFILE% 24C SRAM_ALEN 4 > NUL

:l_aplchg

if exist %BIN_PATH%\cexec.apl del %BIN_PATH%\cexec.apl > NUL

REM Check if .NET Framework 3.5 is installed
reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v3.5" /s >nul 2>&1
if %errorlevel% neq 0 (
    echo .NET Framework 3.5 not installed. Install before proceeding!.
    exit /b 1
)

REM Print on command line
echo %MLT% %NEWMEMFILE% %BIN_PATH%\cexec.apl %APL_ID% -c

REM Executed without NUL redirection
%MLT% %NEWMEMFILE% %BIN_PATH%\cexec.apl %APL_ID% -c

%CRC% -i%BIN_PATH%\cexec.apl -o%BIN_PATH%\cexec.crc > NUL
copy %BIN_PATH%\cexec.crc %NEWMEMFILE% > NUL

if exist .\STEP3\SIZE_ERR.FLG (
    if exist cexe_error.mem del cexe_error.mem > NUL
    move /y %NEWMEMFILE% cexe_error.mem > NUL
    echo [WARNING] F-ROM size exceeded! Generated cexe_error.mem for inspection.
)

exit /b 0
