@echo off
setlocal EnableDelayedExpansion

echo Terminal failed to run!
echo Checking Wi-Fi IP...

:: generic exe path 
for /f "tokens=2,*" %%a in ('sc qc genericDriverJsonETH ^| findstr "BINARY_PATH_NAME"') do set "exePath=%%b"

echo exe path is !exePath!
pause


:: -ip from the generic exe launch arguments
set "flag="
for %%x in (!exePath!) do (
    if "%%x"=="-ip" (
        set "flag=1"
    ) else if defined flag (
        set "ipAddr=%%x"
        set "flag="
    )
)

echo IP address: !ipAddr!
ping -n 20 !ipAddr!
endlocal
pause