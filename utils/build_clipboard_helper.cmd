@echo off
REM 编译 clipboard_helper.exe，使用系统自带的 .NET Framework 编译器，无需安装额外工具。
setlocal

set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" (
    echo [ERROR] csc.exe not found. Please install .NET Framework 4.x
    exit /b 1
)

"%CSC%" -nologo -optimize -target:winexe -platform:anycpu ^
    -out:"%~dp0clipboard_helper.exe" ^
    -r:System.Drawing.dll -r:System.Windows.Forms.dll ^
    "%~dp0clipboard_helper.cs"

if errorlevel 1 (
    echo [ERROR] build failed
    exit /b 1
)

echo [OK] %~dp0clipboard_helper.exe
