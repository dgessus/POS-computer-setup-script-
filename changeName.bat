:machineName
set /p name=Type your desired non-funny machine hostname:
powershell.exe -NoProfile -Command "Rename-Computer -NewName '%name%' -Force"
if %errorlevel% neq 0 goto machineNameErr
goto end

:machineNameErr
echo Failed to change computer hostname. No funny names, told ya
goto end