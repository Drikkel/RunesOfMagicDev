@echo off
rem 32-bit helper; the result is embedded into ServerInstall.exe by Build.ps1
setlocal
cd /d "%~dp0"
for /f "delims=" %%i in ('"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath') do set VS=%%i
call "%VS%\VC\Auxiliary\Build\vcvarsall.bat" x86 >nul
set Z=..\..\..\Libraries\assimp\assimp-6.0.6\contrib\zlib
if not exist obj mkdir obj
if not exist obj\zconf.h if exist "%Z%\zconf.h.in" copy /y "%Z%\zconf.h.in" obj\zconf.h >nul
cl /nologo /O2 /MT /Brepro /DWIN32 /D_CRT_SECURE_NO_WARNINGS /D_CRT_NONSTDC_NO_WARNINGS /Foobj\ /Iobj /I"%Z%" imagehost.c "%Z%\deflate.c" "%Z%\trees.c" "%Z%\zutil.c" "%Z%\adler32.c" "%Z%\crc32.c" /Fe:imagehost.exe /link /Brepro
