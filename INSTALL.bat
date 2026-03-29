@echo off
rem check for women rights
openfiles >nul 2>nul
if '%errorlevel%' neq '0' (
    echo We really need admin rights here. Ima restart the script with admin rights...
    C:/WINDOWS/System32/WindowsPowerShell/v1.0/powershell.exe -Command "Start-Process '%0' -Verb RunAs"
    exit /b
)

echo Starting the deployment...
pause
cls

setlocal enabledelayedexpansion

goto Thunder
:Thunder
rem if %ThunderbirdInstalled%=="True" goto Chrome
echo Installing Thunderbird...
msiexec /i %~dp0Thunderbird.msi /qn
if %ERRORLEVEL% neq 0 goto ThunderERR
echo Thunderbird has been installed
echo.
goto Chrome

:ThunderERR
echo Can't install Thunderbird! Error code  %ERRORLEVEL%
echo.
goto Chrome

:Chrome
rem if %ChromeInstalled%=="True" goto Office
echo Installing Chrome...
msiexec /i %~dp0Chrome.msi /qn
if %ERRORLEVEL% neq 0 goto ChromeERR
reg add "HKLM\Software\Wow6432Node\Google\Chrome\Extensions\gighmmpiobklfepjocnamgkkbiglidom" /v update_url /t REG_SZ /d "https://clients2.google.com/service/update2/crx" /f
echo Chrome has been installed
echo.
goto Office

:ChromeERR
echo Can't install Chrome! Error code  %ERRORLEVEL%
echo.
goto Office

:Office
rem if %OfficeInstalled%=="True" goto Vpn
echo Installing OnlyFans

ping 127.0.0.1 -n 3 -w 1000 > NUL

echo Just kidding. Installing OnlyOffice
msiexec /i %~dp0OnlyOffice.msi /qn
if %ERRORLEVEL% neq 0 goto OfficeERR
echo OnlyOffice has been installed
echo.
goto Vpn

:OfficeERR
echo Can't install OnlyOffice! Error code  %ERRORLEVEL%
echo.
goto Vpn

:Vpn
set choice=
set /p choice=Install the old OpenVPN version? [Y/N]: 
if not "!choice!"=="" set choice=!choice:~0,1!
if /i "!choice!"=="Y" goto OldVPN
rem if %VPNInstalled%=="True" goto Winrar
echo Installing New OpenVPN...
msiexec /i %~dp0OpenVPN-New.msi /qn
if %ERRORLEVEL% neq 0 goto VpnERR
echo OpenVPN has been installed
echo.
goto Winrar

:OldVPN
echo Installing Old OpenVPN...
msiexec /i %~dp0OpenVPN-Old.msi /qn
if %ERRORLEVEL% neq 0 goto VpnERR
echo OpenVPN has been installed
echo.
goto Winrar

:VpnERR
echo Can't install OpenVPN! Error code  %ERRORLEVEL%
echo.
goto Winrar

:Winrar
rem if %WinRARInstalled%=="True" goto Anydesk
echo Installing WinRAR...
C:/WINDOWS/System32/WindowsPowerShell/v1.0/powershell.exe -ExecutionPolicy Bypass -File %~dp0WinRAR.ps1
if %ERRORLEVEL% neq 0 goto WinrarERR
echo WinRAR has been installed
echo.
goto Anydesk

:WinrarERR
echo Can't install WinRAR! Error code  %ERRORLEVEL%
echo.
goto Anydesk

:Anydesk
rem if %AnydeskInstalled%=="True" goto Smanager
echo Installing Anydesk...
start %~dp0\Anydesk.exe --install "C:\Program Files\Anydesk" --silent --create-desktop-icon --start-with-win
echo Anydesk has been installed (Probably. Double-check that)
echo.
goto Smanager

:Smanager
echo Opening SIMManager...
start /wait %~dp0SIMManager.exe | start notepad %~dp0SMANAGER_REGISTRATION.txt
echo.
goto Seditor

:Seditor
echo Copying MySIMEditor folder to temp folder...
xcopy "%~dp0\MySIMEditor\*" "C:\Windows\Temp\MySIMEditor\" /E /H /C /I /Y
if %ERRORLEVEL% neq 0 echo Failed to copy MySIMEditor files to temp folder!
echo.
echo Opening MySIMEditor...
echo.
reg add "HKLM\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" /v "C:\Windows\Temp\MySIMEditor\Install\Setup.exe" /d "WINXPSP3"
start notepad %~dp0MySIMEditor\Install\Setup-Inf.txt > NUL | start /wait C:\Windows\Temp\MySIMEditor\Install\Setup.exe

goto Sam4

:Sam4
echo Opening SAM4Driver...
echo.
start /wait %~dp0SAM4.exe
if %ERRORLEVEL% neq 0 goto Sam4ERR
goto checklang

:Sam4ERR
echo Can't install SAM4Driver! Error code  %ERRORLEVEL%
echo.
goto checklang

rem Check if ukrainian lang pack is installed
:checklang
for /f %%L in ('C:/WINDOWS/System32/WindowsPowerShell/v1.0/powershell.exe -command "(Get-InstalledLanguage).LanguageTag -contains ''uk-UA''"') do (
    if not "%%L"=="" set isLang=%%L
)

if "!isLang!" == "False" goto noUA
echo Ukrainian language pack detected. Proceeding. . .
goto shortcut

:noUA
set choice=
set /p choice=You don't have the Ukrainian language pack installed. Wish to install it? [Y/N]: 
if not "!choice!"=="" set choice=!choice:~0,1!
if /i "!choice!"=="Y" goto instUa
goto shortcut

:instUa
C:/WINDOWS/System32/WindowsPowerShell/v1.0/powershell.exe -command Install-Language uk-UA -CopyToSettings
if %ERRORLEVEL% neq 0 goto instUaERR
goto shortcut

:instUaERR
echo Error while installing Ukrainian language pack! Exit code: %ERRORLEVEL%
goto shortcut

:shortcut
echo copying 1C shortcuts. . .
xcopy "%~dp0\1C.rdp" "C:\\Users\%USERNAME%\Desktop\" /E /H /C /I /Y
xcopy "%~dp0\1C-clearCache.rdp" "C:\\Users\%USERNAME%\Desktop\" /E /H /C /I /Y
goto instGenericPrompt

:instGenericPrompt
set choice=
set /p choice=Install genericDriverJson?? [Y/N]: 
if not "!choice!"=="" set choice=!choice:~0,1!
if /i "!choice!"=="Y" goto instGeneric
goto machineName

:instGeneric
call %~dp0\generic-improved.bat
goto machineName

:machineName
set /p name=Type your desired non-funny machine hostname:
powershell.exe -NoProfile -Command "Rename-Computer -NewName '%name%' -Force"
if %errorlevel% neq 0 goto machineNameErr
goto end

:machineNameErr
echo Failed to change computer hostname [error '%errorlevel%']. No funny names, told ya
goto end

:end
rem disable usb timeout
powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0

rem disable screen timeout
powercfg -setacvalueindex SCHEME_CURRENT SUB_VIDEO VIDEOIDLE 0

rem disable sleep timeout
powercfg -setacvalueindex SCHEME_CURRENT SUB_SLEEP STANDBYIDLE 0

rem apply powerplan changes
powercfg -setactive SCHEME_CURRENT

rem create user
net user Admin Fdhffv_175 /add

rem make him an admin
net localgroup Administrators Admin /add

rem create "This PC" shortcut on the desktop
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" ^
/v "{20D04FE0-3AEA-1069-A2D8-08002B30309D}" /t REG_DWORD /d 0 /f
taskkill /f /im explorer.exe
start explorer.exe

rem remove temp files
rd /S /Q "C:\Windows\Temp\MySIMEditor"

pause
echo seeya sucker
