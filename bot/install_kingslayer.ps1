$ErrorActionPreference = 'Stop'
$here = $args[0]
Write-Host "KingSlayer installer" -ForegroundColor Cyan

function Find-BotFolder($here) {
    $p = Get-Process KingSlayer -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($p) { try { if ($p.Path) { return (Split-Path $p.Path) } } catch {} }
    if ($here -and (Test-Path (Join-Path $here 'KingSlayer.exe'))) { return $here }
    foreach ($d in @('C:\KingSlayer','D:\KingSlayer','C:\Program Files\KingSlayer')) {
        if (Test-Path (Join-Path $d 'KingSlayer.exe')) { return $d }
    }
    return $null
}

$dir = Find-BotFolder $here
if (-not $dir) {
    Write-Host "The KingSlayer folder was not found."
    $dir = Read-Host "Paste the full path of the folder that holds KingSlayer.exe"
}
$dir = $dir.Trim('"').Trim()
if (-not (Test-Path (Join-Path $dir 'KingSlayer.exe'))) { throw "KingSlayer.exe is not in $dir" }
Write-Host "Folder: $dir"

$base = 'https://raw.githubusercontent.com/AHMED54-AA/AhmedChico/main/bot/'
$ver = (Invoke-WebRequest -UseBasicParsing ($base + 'version.txt?nc=' + (Get-Random))).Content
$build = ([regex]::Match($ver,'ks_build=(\d+)')).Groups[1].Value
$url   = ([regex]::Match($ver,'ks_url=(\S+)')).Groups[1].Value
$want  = ([regex]::Match($ver,'ks_sha256=([0-9a-fA-F]+)')).Groups[1].Value
if (-not $build -or -not $url) { throw "version.txt could not be read" }
Write-Host "Newest build: $build"

$zip = Join-Path $env:TEMP ("KingSlayer_" + $build + ".zip")
Write-Host "Downloading ..."
Invoke-WebRequest -UseBasicParsing $url -OutFile $zip
$got = (Get-FileHash $zip -Algorithm SHA256).Hash
if ($got -ne $want.ToUpper()) { throw "the download does not match its checksum ($got)" }
Write-Host "Checksum OK"

Get-Process KingSlayer -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2
$exe = Join-Path $dir 'KingSlayer.exe'
$aside = $exe + '.old-' + (Get-Date -Format 'yyyyMMddHHmmss')
Move-Item -LiteralPath $exe -Destination $aside -Force
Expand-Archive -LiteralPath $zip -DestinationPath $dir -Force
if (-not (Test-Path $exe)) { Move-Item -LiteralPath $aside -Destination $exe -Force; throw "the new KingSlayer.exe did not arrive -- the old one is back" }
$note = Join-Path $dir 'BotInfo\update_pending.txt'
if (Test-Path $note) { Remove-Item -LiteralPath $note -Force }
Write-Host ("Installed build " + $build + " -- starting it") -ForegroundColor Green
Start-Process -FilePath $exe -WorkingDirectory $dir
