@echo off
call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
cd /d %~dp0
cl /nologo /c /O2 /MT /W0 /Iminhook\include minhook\src\buffer.c minhook\src\hook.c minhook\src\trampoline.c minhook\src\hde\hde64.c minhook\src\hde\hde32.c || exit /b 1
cl /nologo /c /O2 /MT /EHa /W0 /std:c++20 /D_CRT_SECURE_NO_WARNINGS /DLUTDWM_EXPORTS /D_WINDOWS /DNDEBUG /D_USRDLL /D_WINDLL /DUNICODE /D_UNICODE /Iminhook\include /I. dllmain.cpp || exit /b 1
link /nologo /DLL /OUT:dwm_lut.dll dllmain.obj buffer.obj hook.obj trampoline.obj hde64.obj hde32.obj d3d11.lib d3dcompiler.lib dxgi.lib psapi.lib user32.lib kernel32.lib advapi32.lib || exit /b 1
echo BUILD-OK
