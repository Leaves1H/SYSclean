[CmdletBinding()]
param([Parameter(Mandatory)][string]$Installer, [Parameter(Mandatory)][string]$Version)

$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true') { throw 'Run installation tests only on a dedicated GitHub Actions test runner.' }
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\SYSClean'
$desktop = Join-Path ([Environment]::GetFolderPath('DesktopDirectory', 'DoNotVerify')) 'SYSClean.lnk'
$startMenu = Join-Path ([Environment]::GetFolderPath('Programs', 'DoNotVerify')) 'SYSClean\SYSClean.lnk'
foreach ($path in $key, $desktop, $startMenu) {
    if (Test-Path -LiteralPath $path) { throw "Existing SYSClean registration or shortcut: $path" }
}
$target = Join-Path $env:RUNNER_TEMP ('SYSClean-install-test-' + [guid]::NewGuid().ToString('N'))
$app = Join-Path $target 'SYSClean.exe'
$uninstaller = Join-Path $target 'Uninstall.exe'
$installerPath = (Get-Item -LiteralPath $Installer).FullName

foreach ($attempt in 1,2) {
    $p = Start-Process -FilePath $installerPath -ArgumentList "/S /D=$target" -WindowStyle Hidden -Wait -PassThru
    if ($p.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $app -PathType Leaf)) {
        throw "Installation attempt $attempt failed ($($p.ExitCode))."
    }
}
$registration = Get-ItemProperty -LiteralPath $key
if ($registration.InstallLocation -ne $target -or $registration.DisplayVersion -ne $Version) { throw 'Uninstall registration mismatch.' }
if ([Diagnostics.FileVersionInfo]::GetVersionInfo($app).ProductVersion -ne $Version) { throw 'Installed executable version mismatch.' }
$shell = New-Object -ComObject WScript.Shell
foreach ($link in $desktop, $startMenu) {
    if (-not (Test-Path -LiteralPath $link -PathType Leaf) -or $shell.CreateShortcut($link).TargetPath -ne $app) {
        throw "Unexpected shortcut: $link"
    }
}
$p = Start-Process -FilePath $app -ArgumentList '--smoke-test' -WindowStyle Hidden -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "Installed application failed its startup check ($($p.ExitCode))." }
$sentinel = Join-Path $target 'keep.txt'
[IO.File]::WriteAllText($sentinel, 'This file was not installed by SYSClean.')
$p = Start-Process -FilePath $uninstaller -ArgumentList '/S' -WindowStyle Hidden -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "Uninstall failed ($($p.ExitCode))." }
foreach ($path in $key, $desktop, $startMenu, $app, $uninstaller) {
    if (Test-Path -LiteralPath $path) { throw "Uninstall left behind $path" }
}
if (-not (Test-Path -LiteralPath $sentinel -PathType Leaf)) { throw 'Uninstall removed a file it did not install.' }
[IO.File]::Delete($sentinel)
[IO.Directory]::Delete($target)
'Installation, repeat installation, shortcuts, startup, and uninstall verified.'
