@echo off
chcp 65001 > nul

:adminCheck
openfiles >nul 2>nul
if '%errorlevel%' neq '0' (
    echo We really need admin rights here. Ima restart the script with admin rights...
    C:/WINDOWS/System32/WindowsPowerShell/v1.0/powershell.exe -Command "Start-Process '%0' -Verb RunAs"
    exit /b)
)


echo Starting the terminal service deployment...
pause
cls


setlocal EnableDelayedExpansion
:alreadyInstalledPrompt
sc query genericDriverJsonETH >nul 2>&1
if %errorlevel%==0 (
set /p answer=The terminal service is already installed. do you wish to remove it? [Y/N]:  
set answer=!answer:~0,1!
set answer=!answer:a=A!
set answer=!answer:A=a!

if /i "!answer!"=="y" goto uninstallService
if /i "!answer!"=="н" goto uninstallService
if /i "!answer!"=="n" goto :EOF
if /i "!answer!"=="т" goto :EOF

echo invalid input
goto alreadyInstalledPrompt
)



:setup
xcopy "%~dp0\genericDriverJsonETH.exe" "C:\" /C /I /Y >nul 2>&1
xcopy "%~dp0\genericDriverJsonETH.exe" "C:\users\%USERNAME%\generic-failback\" /C /I /Y >nul 2>&1
xcopy "%~dp0\generic-improved.bat" "C:\users\%USERNAME%\generic-failback\" /C /I /Y >nul 2>&1
xcopy "%~dp0\generic-failback.bat" "C:\users\%USERNAME%\generic-failback\" /C /I /Y >nul 2>&1
set /p ip=Enter the last octet from the terminal ip addr [0-254]: 
set fullip=192.168.50.%ip%


:sprompt
set /p answer=The terminal ip addr is set to %fullip% Is that correct? [Y/N]: 
set answer=!answer:~0,1!
set answer=!answer:a=A!
set answer=!answer:A=a!

if /i "!answer!"=="y" goto installservice
if /i "!answer!"=="n" goto setup
echo invalid input
goto sprompt


:installService
setlocal EnableDelayedExpansion
for /f "usebackq delims=" %%M in (`
    C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -NoLogo -ExecutionPolicy Bypass -Command "Test-Path $PROFILE"
`) do (
    set "profile=%%M"
)
echo profile %profile%

for /f "usebackq delims=" %%M in (`
    C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -NoLogo -ExecutionPolicy Bypass -Command "Test-Path $PROFILE.profileAllHosts"

`) do (
    set "profileAllHosts=%%M"
)
echo profileAllHosts %profileAllHosts%

for /f "usebackq delims=" %%M in (`
    C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -NoLogo -ExecutionPolicy Bypass -Command "Test-Path $PROFILE.AllUsersCurrentHost"

`) do (
    set "AllUsersCurrentHost=%%M"
)
echo AllUsersCurrentHost %AllUsersCurrentHost%

for /f "usebackq delims=" %%M in (`
    C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -NoLogo -ExecutionPolicy Bypass -Command "Test-Path $PROFILE.AllUsersAllHosts"

`) do (
    set "AllUsersAllHosts=%%M"
)
echo AllUsersAllHosts %AllUsersAllHosts%

for /f "usebackq delims=" %%M in (`
    powershell.exe -NoProfile -NoLogo -ExecutionPolicy Bypass -Command "& '%~dp0find_mac.ps1' -IP %fullip%"
`) do (
    set "MAC=%%M"
)

echo IP:  %fullip%
echo MAC: %MAC%
echo %MAC% > C:\Users\%USERNAME%\generic-failback\mac.txt

sc create genericDriverJsonETH binPath= "c:\genericDriverJsonETH -ip %fullip% -wsp 3000" DisplayName= "genericDriverJsonETH" type= own start= auto
sc failure genericDriverJsonETH reset= 60000 actions= restart/10000/restart/10000/run/10000
sc failureflag genericDriverJsonETH 1
sc failure "genericDriverJsonETH" command= "cmd.exe /k C:\users\%USERNAME%\generic-failback\generic-failback.bat"
if '%errorlevel%' neq '0' goto installerror
echo Service installed successfully!
goto :firewall


:firewall
netsh advfirewall firewall add rule name="Allow Port 3000" ^
    dir=in action=allow protocol=TCP localport=3000 > NUL
netsh advfirewall firewall add rule name="Allow Port 3000" ^
    dir=out action=allow protocol=TCP localport=3000 > NUL
echo port 3000 is open in firewall
pause
goto :EOF


:installError
echo AN ERROR OCCURED WHILE INSTALLING SERVICE: %errorlevel%
pause
goto :EOF


:uninstallService
sc delete genericDriverJsonETH
if '%errorlevel%' neq '0' goto uninstallerror
echo Service uninstalled successfully!
sc stop genericDriverJsonETH
netsh advfirewall firewall delete rule protocol=TCP name="Allow Port 3000"
netsh advfirewall firewall delete rule protocol=UDP name="Allow Port 3000"
echo Removed firewall rules associated with genericDriverJsonETH!
pause
goto :EOF


:uninstallError
echo AN ERROR OCCURED WHILE UNINSTALLING SERVICE: %errorlevel%
pause
goto :EOF
