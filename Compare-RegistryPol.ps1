param(
    [string[]]$Servers = @("Server1","Server2"),
    [string]$LGPOPath = "C:\Tools\LGPO.exe",
    [string]$OutputDir = "C:\GPO_Diff"
)

# ?•Û?o–Ú?‘¶İ
if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

foreach ($server in $Servers) {
    Write-Host "Processing $server ..." -ForegroundColor Cyan

    # ?’ö˜HŒa
    $machinePol = "\\$server\C$\Windows\System32\GroupPolicy\Machine\Registry.pol"
    $userPol    = "\\$server\C$\Windows\System32\GroupPolicy\User\Registry.pol"

    $serverDir = Join-Path $OutputDir $server
    if (-not (Test-Path $serverDir)) {
        New-Item -ItemType Directory -Path $serverDir | Out-Null
    }

    # ?o•¶Œ
    $machineTxt = Join-Path $serverDir "Machine_Reg.txt"
    $userTxt    = Join-Path $serverDir "User_Reg.txt"

    # ”@‰Ê•¶Œ‘¶İ???
    if (Test-Path $machinePol) {
        & $LGPOPath /parse /m $machinePol > $machineTxt
    } else {
        "No Machine Registry.pol found" | Out-File $machineTxt
    }

    if (Test-Path $userPol) {
        & $LGPOPath /parse /u $userPol > $userTxt
    } else {
        "No User Registry.pol found" | Out-File $userTxt
    }
}

Write-Host "?oŠ®¬B?‰Êİ $OutputDir"

# --- ·??”ä¦—á ---
# ˜ï?‘ü?”ä‘O?‘ä•?Ší
if ($Servers.Count -ge 2) {
    $s1 = Join-Path $OutputDir $Servers[0] "Machine_Reg.txt"
    $s2 = Join-Path $OutputDir $Servers[1] "Machine_Reg.txt"

    Write-Host "”ä? $s1 ˜a $s2 ·? ..." -ForegroundColor Yellow
    fc $s1 $s2
}
