[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version,
    [string]$MakensisPath
)

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'Run with Windows PowerShell 5.1 (powershell.exe).' }
$parsedVersion = [version]::Parse($Version)
$parts = @($parsedVersion.Major, $parsedVersion.Minor, $parsedVersion.Build)
if ($Version -ne $parsedVersion.ToString() -or @($parts | Where-Object { $_ -gt 65535 }).Count -gt 0) {
    throw 'Version must contain three canonical components between 0 and 65535.'
}

$buildId = [guid]::NewGuid().ToString('N')
$tempParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
$tempName = 'SYSClean-installer-' + $buildId
$temp = Join-Path $tempParent $tempName
$appName = "SYSClean-install-$buildId.exe"
$app = Join-Path $PSScriptRoot $appName
$outDir = Join-Path $PSScriptRoot 'dist'
$stage = Join-Path $temp 'SYSClean-Setup.exe'
$out = Join-Path $outDir 'SYSClean-Setup.exe'
$null = [IO.Directory]::CreateDirectory($temp)
try {
    if (-not $MakensisPath) {
        $sha256 = 'BA63DFFC4410EE89193E1CB5A41989991BD77C61068DA17E3156D136B7B0B3D8'
        $archive = Join-Path $temp 'nsis.zip'
        $downloaded = $false
        foreach ($mirror in 'downloads.sourceforge.net', 'master.dl.sourceforge.net', 'pilotfiber.dl.sourceforge.net') {
            $url = "https://$mirror/project/nsis/NSIS%203/3.13/nsis-3.13.zip"
            & curl.exe --fail --silent --show-error --location --connect-timeout 12 --max-time 110 --output $archive $url
            if ($LASTEXITCODE -ne 0) { continue }
            $downloaded = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -eq $sha256
            if ($downloaded) { break }
        }
        if (-not $downloaded) { throw 'Could not verify the NSIS 3.13 archive. Use -MakensisPath to supply a local compiler.' }
        Expand-Archive -LiteralPath $archive -DestinationPath $temp
        $MakensisPath = Join-Path $temp 'nsis-3.13\makensis.exe'
    }
    $compiler = (Get-Item -LiteralPath $MakensisPath -ErrorAction Stop).FullName

    & (Join-Path $PSScriptRoot 'Build-SYSClean.ps1') -OutputName $appName -Version $Version
    Add-Type -AssemblyName System.Drawing
    $icon = [Drawing.Icon]::ExtractAssociatedIcon($app)
    $iconPath = Join-Path $temp 'SYSClean.ico'
    $stream = [IO.File]::Create($iconPath)
    try { $icon.Save($stream) } finally { $stream.Dispose(); $icon.Dispose() }

    $arguments = @('/V3', '/INPUTCHARSET', 'UTF8', "/DAPP_VERSION=$Version", "/DAPP_BINARY=$app",
        "/DAPP_ICON=$iconPath", "/DSETUP_OUTPUT=$stage", (Join-Path $PSScriptRoot 'installer\SYSClean.nsi'))
    & $compiler @arguments
    if ($LASTEXITCODE -ne 0 -or -not [IO.File]::Exists($stage)) { throw "NSIS build failed ($LASTEXITCODE)." }
    $null = [IO.Directory]::CreateDirectory($outDir)
    [IO.File]::Copy($stage, $out, $true)
    Write-Output "Built $out (version $Version)."
} finally {
    if ([IO.File]::Exists($app)) { [IO.File]::Delete($app) }
    if ([IO.Path]::GetDirectoryName($temp) -eq $tempParent -and [IO.Path]::GetFileName($temp) -eq $tempName) {
        [IO.Directory]::Delete($temp, $true)
    }
}
