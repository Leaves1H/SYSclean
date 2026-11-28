[CmdletBinding()]
param([ValidatePattern('^[\w.-]+\.exe$')][string]$OutputName = 'SYSClean.exe')

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop') {
    throw 'Run this build script with Windows PowerShell 5.1 (powershell.exe).'
}

$compiler = Join-Path $env:windir 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $compiler -PathType Leaf)) {
    $compiler = Join-Path $env:windir 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
}
$automation = [psobject].Assembly.Location
$iconPath = Join-Path ([IO.Path]::GetTempPath()) ('SYSClean-' + [guid]::NewGuid() + '.ico')
Add-Type -AssemblyName System.Drawing
$bitmap = [Drawing.Bitmap]::new(64, 64)
$graphics = [Drawing.Graphics]::FromImage($bitmap)
$checkmark = [Drawing.Pen]::new([Drawing.Color]::FromArgb(87, 51, 148), 6)
$background = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(230, 211, 253))
try {
    $graphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.FillEllipse($background, 2, 2, 60, 60)
    $checkmark.StartCap = [Drawing.Drawing2D.LineCap]::Round
    $checkmark.EndCap = [Drawing.Drawing2D.LineCap]::Round
    $graphics.DrawLines($checkmark, [Drawing.Point[]]@(
        [Drawing.Point]::new(18, 33), [Drawing.Point]::new(28, 43), [Drawing.Point]::new(46, 22)
    ))
    $icon = [Drawing.Icon]::FromHandle($bitmap.GetHicon())
    $file = [IO.File]::Create($iconPath)
    try { $icon.Save($file) } finally { $file.Dispose(); $icon.Dispose() }

    $compilerArguments = @(
        '/nologo', '/target:winexe', '/optimize+'
        "/out:$PSScriptRoot\$OutputName"
        "/win32icon:$iconPath"
        "/reference:$automation"
        '/reference:System.Windows.Forms.dll'
        "/resource:$PSScriptRoot\SYSClean.ps1,SYSClean.ps1"
        "/resource:$PSScriptRoot\src\SYSClean.Core.psm1,SYSClean.Core.psm1"
        "$PSScriptRoot\src\SYSClean.Launcher.cs"
    )
    & $compiler @compilerArguments
    if ($LASTEXITCODE -ne 0) { throw "Compilation failed (exit code $LASTEXITCODE)." }
} finally {
    $checkmark.Dispose()
    $background.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
    if ([IO.File]::Exists($iconPath)) { [IO.File]::Delete($iconPath) }
}
