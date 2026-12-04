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
$stroke = [Drawing.Pen]::new([Drawing.Color]::FromArgb(86, 125, 240), 1.65)
$outline = [Drawing.Drawing2D.GraphicsPath]::new()
try {
    $graphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.ScaleTransform(64.0 / 24, 64.0 / 24)
    $stroke.StartCap = [Drawing.Drawing2D.LineCap]::Round
    $stroke.EndCap = [Drawing.Drawing2D.LineCap]::Round
    $stroke.LineJoin = [Drawing.Drawing2D.LineJoin]::Round
    # SYSClean shield from the Figma title bar, drawn in its original 24 px coordinate space.
    $outline.AddLines([Drawing.Point[]]@(
        [Drawing.Point]::new(12, 3), [Drawing.Point]::new(20, 6), [Drawing.Point]::new(20, 12)
    ))
    $outline.AddBezier(20, 12, 20, 17, 12, 21, 12, 21)
    $outline.AddBezier(12, 21, 12, 21, 4, 17, 4, 12)
    $outline.AddLine(4, 12, 4, 6)
    $outline.CloseFigure()
    $graphics.DrawPath($stroke, $outline)
    $graphics.DrawLines($stroke, [Drawing.Point[]]@(
        [Drawing.Point]::new(8, 12), [Drawing.Point]::new(11, 15), [Drawing.Point]::new(16, 9)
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
    $outline.Dispose()
    $stroke.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
    if ([IO.File]::Exists($iconPath)) { [IO.File]::Delete($iconPath) }
}
