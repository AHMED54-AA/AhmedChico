$ErrorActionPreference = 'Stop'
$here = $args[0]
$installed = $false
Write-Host ""
Write-Host "  KingSlayer installer" -ForegroundColor Cyan
Write-Host "  ---------------------" -ForegroundColor Cyan
try {

function Find-BotFolder($here) {
    $p = Get-Process KingSlayer -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($p) { try { if ($p.Path) { return (Split-Path $p.Path) } } catch {} }
    if ($here -and (Test-Path (Join-Path $here 'KingSlayer.exe'))) { return $here }
    # the places the bot is normally kept, the user's own Desktop first -- the .bat has
    # searched these since 2026-12-12 and the browser will not offer to save the .bat for
    # every user, so this script has to find the folder on its own too.
    $cand = @(
        (Join-Path $env:USERPROFILE 'Desktop\KingSlayer'),
        (Join-Path $env:USERPROFILE 'OneDrive\Desktop\KingSlayer'),
        (Join-Path $env:PUBLIC 'Desktop\KingSlayer'),
        'C:\KingSlayer','D:\KingSlayer','C:\Program Files\KingSlayer')
    foreach ($d in $cand) {
        if ($d -and (Test-Path (Join-Path $d 'KingSlayer.exe'))) { return $d }
    }
    # still nothing: look for it under this user's folder, then on the whole of C:
    foreach ($root in @($env:USERPROFILE, 'C:\')) {
        try {
            $hit = Get-ChildItem -Path $root -Filter 'KingSlayer.exe' -Recurse -File -ErrorAction SilentlyContinue |
                   Select-Object -First 1
            if ($hit) { return $hit.DirectoryName }
        } catch { }
    }
    foreach ($d in @()) {
        if (Test-Path (Join-Path $d 'KingSlayer.exe')) { return $d }
    }
    return $null
}

$dir = Find-BotFolder $here
$tries = 0
while (-not $dir -or -not (Test-Path (Join-Path $dir 'KingSlayer.exe'))) {
    $tries++
    if ($tries -gt 3) { throw "the KingSlayer folder was not given" }
    Write-Host ""
    Write-Host "The KingSlayer folder was not found by itself." -ForegroundColor Yellow
    Write-Host "Open the folder that holds KingSlayer.exe, click its address bar, copy the path, and paste it here."
    $dir = Read-Host "Folder"
    if ($dir) { $dir = $dir.Trim('"').Trim() }
}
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

# A process that will not die must not stop the install: Windows lets a RUNNING exe be
# renamed aside, so the swap below still works. (2026-12-12: Stop-Process threw
# "Access is denied" on one instance and the whole install died with it.)
foreach ($p in @(Get-Process KingSlayer -ErrorAction SilentlyContinue)) {
    try { $p.Kill(); [void]$p.WaitForExit(5000) }
    catch { Write-Host ("KingSlayer (" + $p.Id + ") would not close -- carrying on") -ForegroundColor Yellow }
}
Start-Sleep -Seconds 2
$exe = Join-Path $dir 'KingSlayer.exe'
$aside = $exe + '.old-' + (Get-Date -Format 'yyyyMMddHHmmss')
Move-Item -LiteralPath $exe -Destination $aside -Force
Expand-Archive -LiteralPath $zip -DestinationPath $dir -Force
if (-not (Test-Path $exe)) { Move-Item -LiteralPath $aside -Destination $exe -Force; throw "the new KingSlayer.exe did not arrive -- the old one is back" }
$note = Join-Path $dir 'BotInfo\update_pending.txt'
if (Test-Path $note) { Remove-Item -LiteralPath $note -Force }
Write-Host ("Installed build " + $build + " is in place") -ForegroundColor Green
$installed = $true
try { Start-Process -FilePath $exe -WorkingDirectory $dir; Write-Host "Starting it ..." -ForegroundColor Green }
catch { Write-Host ("It is installed, but it could not be started from here: " + $_.Exception.Message) -ForegroundColor Yellow
        Write-Host "Open KingSlayer yourself and check the build in its title bar." -ForegroundColor Yellow }
}
catch {
    Write-Host ""
    if ($installed) { Write-Host ("Installed, but something after it failed: " + $_.Exception.Message) -ForegroundColor Yellow }
    else { Write-Host ("IT DID NOT INSTALL: " + $_.Exception.Message) -ForegroundColor Red }
}
Write-Host ""
[void](Read-Host "Press Enter to close this window")
