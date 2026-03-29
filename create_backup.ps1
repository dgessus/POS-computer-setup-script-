$appdata = $env:APPDATA
$localdata = $env:LOCALAPPDATA
$destPath = Join-Path $env:USERPROFILE "backup"
$MAX_SIZE = 1


$folders = @{(Join-Path $localdata "Google\Chrome") =        $false
            (Join-Path $appdata "thunderbird") =             $false
            (Join-Path $env:ProgramFiles "OpenVPN\config") = $false
            (Join-Path $env:USERPROFILE "Desktop") =         $false
            (Join-Path $env:USERPROFILE "Documents") =       $false
            (Join-Path $env:USERPROFILE "Downloads") =       $false
            }


function eval_folder_size {
    foreach ($folder in @($folders.Keys))
        {
        if (-not(Test-Path $folder)) {continue}

        $folderlength = (Get-ChildItem -Path $folder -Recurse -File | Measure-Object -Property Length -Sum).Sum / 1MB
        if ($folderlength -le $MAX_SIZE)
            {
            $folders[$folder] = $true
            }
        else {
                $folders[$folder] = $false
             }
        }
    }


function archive {
    if (-not(Test-Path $destPath)){
        New-Item -Path $destPath -ItemType Directory -Force
        }

    foreach ($folder in $($folders.keys)) {
        if ($folders[$folder] -eq $true) {
            Compress-Archive -Path $folder -DestinationPath (Join-Path $destPath ("$(Split-Path $folder -Leaf).zip")) -Force

            }
        }
    }

eval_folder_size
archive
