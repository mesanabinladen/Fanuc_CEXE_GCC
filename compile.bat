@echo off

REM Deleting all files in the map, step1, step2, and step3 directories.

if not exist .\map\NUL   mkdir map
if not exist .\step1\NUL mkdir step1
if not exist .\step2\NUL mkdir step2
if not exist .\step3\NUL mkdir step3

if exist .\map\*.map   del .\map\*.map   > NUL
if exist .\step1\*.dat del .\step1\*.dat > NUL
if exist .\step1\*.elf del .\step1\*.elf > NUL
if exist .\step1\*.lnk del .\step1\*.lnk > NUL
if exist .\step1\*.map del .\step1\*.map > NUL
if exist .\step2\*.dat del .\step2\*.dat > NUL
if exist .\step2\*.lnk del .\step2\*.lnk > NUL
if exist .\step3\*.dat del .\step3\*.dat > NUL
if exist .\step3\*.bat del .\step3\*.bat > NUL
if exist .\step3\*.bn1 del .\step3\*.bn1 > NUL
if exist .\step3\*.bn2 del .\step3\*.bn2 > NUL
if exist .\step3\*.crc del .\step3\*.crc > NUL
if exist *.o           del *.o           > NUL
if exist .\task1_src\*.o           del .\task1_src\*.o           > NUL
if exist .\task2_src\*.o           del .\task2_src\*.o           > NUL
if exist .\task3_src\*.o           del .\task3_src\*.o           > NUL
if exist .\task4_src\*.o           del .\task4_src\*.o           > NUL
if exist .\task5_src\*.o           del .\task5_src\*.o           > NUL
if exist .\task6_src\*.o           del .\task6_src\*.o           > NUL

if exist *.elf         del *.elf         > NUL
if exist *.mem         del *.mem         > NUL
if exist *.tmp         del *.tmp         > NUL

set T1_EXTRA=
for %%f in (task1_src\*.c) do call set T1_EXTRA=%%T1_EXTRA%% task1_src\%%~nf.o

set T2_EXTRA=
for %%f in (task2_src\*.c) do call set T2_EXTRA=%%T2_EXTRA%% task2_src\%%~nf.o

set T3_EXTRA=
for %%f in (task3_src\*.c) do call set T3_EXTRA=%%T3_EXTRA%% task3_src\%%~nf.o

set T4_EXTRA=
for %%f in (task4_src\*.c) do call set T4_EXTRA=%%T4_EXTRA%% task4_src\%%~nf.o

set T5_EXTRA=
for %%f in (task5_src\*.c) do call set T5_EXTRA=%%T5_EXTRA%% task5_src\%%~nf.o

set T6_EXTRA=
for %%f in (task6_src\*.c) do call set T6_EXTRA=%%T6_EXTRA%% task6_src\%%~nf.o

REM Compile the source code.
.\FANUCLIB\Tool\nmake.exe

IF %ERRORLEVEL% GTR 0 GOTO ERR

exit
:ERR
REM Pause the batch file in case of an error.
Pause

