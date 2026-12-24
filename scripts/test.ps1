# Installs Kap GPUI with Scoop, tries it and removes it again. For CI: it installs Scoop too.
$ErrorActionPreference = 'Stop'
function Confirm-That($what, $ok) { if (-not $ok) { throw "Failed: $what" }; Write-Host "OK: $what" }

$manifest = Join-Path $PSScriptRoot '..\bucket\kap-gpui.json' | Resolve-Path | ForEach-Object Path
$version = (Get-Content $manifest -Raw | ConvertFrom-Json).version

$env:SCOOP = Join-Path $env:USERPROFILE 'scoop'
$installer = Join-Path $env:TEMP 'install-scoop.ps1'
Invoke-WebRequest -UseBasicParsing https://get.scoop.sh -OutFile $installer
& $installer -RunAsAdmin
$env:PATH = "$env:SCOOP\shims;$env:PATH"

$app = "$env:SCOOP\apps\kap-gpui"
$shortcut = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Scoop Apps\Kap.lnk"
scoop install $manifest
Confirm-That "version $version is installed" (Test-Path "$app\$version\Kap.exe")
Confirm-That 'the Start menu has Kap' (Test-Path $shortcut)
foreach ($tool in 'ffmpeg', 'ffprobe') {
    # All of the output first: Select-Object -First would stop the program early.
    $output = & "$app\current\$tool.exe" -hide_banner -version
    Confirm-That "$tool runs: $($output[0])" ($LASTEXITCODE -eq 0)
}

# Scoop's own way to find a new version, for people who copy the manifest.
& "$env:SCOOP\apps\scoop\current\bin\checkver.ps1" -App kap-gpui -Dir (Split-Path $manifest)

$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
Set-ItemProperty $run -Name Kap -Value "`"$app\current\Kap.exe`""
scoop uninstall kap-gpui
Confirm-That 'Kap is removed' (-not (Test-Path $app))
Confirm-That 'the Start menu entry is removed' (-not (Test-Path $shortcut))
Confirm-That 'Kap no longer starts at login' ($null -eq (Get-ItemProperty $run).Kap)
Write-Host "Version $version works"
exit 0
