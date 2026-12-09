Set-StrictMode -Version Latest

function ConvertTo-SizeText {
    param([long]$Bytes)
    if ($Bytes -ge 1TB) { return '{0:N2} TB' -f ($Bytes / 1TB) }
    if ($Bytes -ge 1GB) { return '{0:N2} GB' -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return '{0:N1} MB' -f ($Bytes / 1MB) }
    if ($Bytes -ge 1KB) { return '{0:N1} KB' -f ($Bytes / 1KB) }
    return "$Bytes B"
}

function Get-OptionalProperty {
    param([Parameter(Mandatory)]$InputObject, [Parameter(Mandatory)][string]$Name, $Default = $null)
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property -or $null -eq $property.Value) { return $Default }
    $property.Value
}

function Get-SCDriveInfo {
    [System.IO.DriveInfo]::GetDrives() |
        Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady } |
        ForEach-Object {
            [pscustomobject]@{
                Name       = $_.Name
                Label      = $_.VolumeLabel
                TotalBytes = $_.TotalSize
                FreeBytes  = $_.AvailableFreeSpace
                UsedBytes  = $_.TotalSize - $_.AvailableFreeSpace
                IsSystem   = ($_.Name.Substring(0, 1) -ieq $env:SystemDrive.Substring(0, 1))
                TotalText  = ConvertTo-SizeText $_.TotalSize
                FreeText   = ConvertTo-SizeText $_.AvailableFreeSpace
            }
        }
}

function Get-DirectoryStats {
    param(
        [Parameter(Mandatory)][string]$Path,
        [int]$MinimumAgeDays = 0
    )
    $cutoff = (Get-Date).AddDays(-$MinimumAgeDays)
    $bytes = [long]0
    $count = 0
    if (-not (Test-Path -LiteralPath $Path)) {
        return [pscustomobject]@{ Bytes = 0L; Count = 0 }
    }
    Get-ChildItem -LiteralPath $Path -File -Force -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $MinimumAgeDays -eq 0 -or $_.LastWriteTime -lt $cutoff } |
        ForEach-Object { $bytes += $_.Length; $count++ }
    [pscustomobject]@{ Bytes = $bytes; Count = $count }
}

function Get-CleanupRules {
    param([string]$Root)
    $isSystem = $Root.StartsWith($env:SystemDrive, [StringComparison]::OrdinalIgnoreCase)
    $rules = @(
        @{ Category = '回收站'; Path = (Join-Path $Root '$RECYCLE.BIN'); Kind = 'RecycleBin'; Risk = 'Caution'; Note = '清空后无法从回收站还原'; Days = 0 }
        @{ Category = '系统卷信息'; Path = (Join-Path $Root 'System Volume Information'); Risk = 'Blocked'; Note = '由 Windows 管理' }
    )
    if ($isSystem) {
        $rules += @(
            @{ Category = '当前用户临时文件'; Path = (Join-Path $env:LOCALAPPDATA 'Temp'); Risk = 'Safe'; Days = 2 }
            @{ Category = 'Windows 临时文件'; Path = (Join-Path $env:windir 'Temp'); Risk = 'Safe'; Days = 2; Admin = $true }
            @{ Category = 'Windows 更新下载缓存'; Path = (Join-Path $env:windir 'SoftwareDistribution\Download'); Risk = 'Caution'; Days = 7; Admin = $true; Note = '更新文件可能需要重新下载' }
            @{ Category = '缩略图缓存'; Path = (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Explorer'); Risk = 'Safe'; Days = 7; Filter = 'thumbcache_*.db' }
            @{ Category = 'Edge 浏览器缓存'; Path = (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\User Data\Default\Cache'); Risk = 'Safe'; Days = 2 }
            @{ Category = 'Chrome 浏览器缓存'; Path = (Join-Path $env:LOCALAPPDATA 'Google\Chrome\User Data\Default\Cache'); Risk = 'Safe'; Days = 2 }
            @{ Category = 'Windows 组件存储'; Path = (Join-Path $env:windir 'WinSxS'); Risk = 'Blocked'; Note = '用于系统维护和修复' }
        )
    } else {
        foreach ($name in 'Temp','Tmp') {
            $rules += @{ Category = "磁盘临时目录 $name"; Path = (Join-Path $Root $name); Risk = 'Caution'; Days = 7; Note = '可能含手动存放的文件' }
        }
    }
    $rules
}

function Test-CleanupAdministrator {
    $principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-CleanupDirectory {
    param([string]$Path, [Collections.Generic.List[string]]$ReadErrors)
    try {
        $directory = [IO.DirectoryInfo]::new($Path)
        while ($null -ne $directory) {
            $attributes = [IO.File]::GetAttributes($directory.FullName)
            if (($attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
                ($attributes -band [IO.FileAttributes]::Directory) -eq 0) {
                return $false
            }
            $directory = $directory.Parent
        }
    } catch {
        if ($null -ne $ReadErrors) { $ReadErrors.Add("$($Path)：$($_.Exception.Message)") }
        return $false
    }
    return $true
}

function Get-CleanupFiles {
    param([string]$Path, [int]$Days, [string]$Filter = '*', [Collections.Generic.List[string]]$ReadErrors)
    $cutoff = [DateTime]::Now.AddDays(-$Days)
    $directories = [Collections.Generic.Stack[string]]::new()
    $directories.Push($Path)
    while ($directories.Count -gt 0) {
        $directory = $directories.Pop()
        if (-not (Test-CleanupDirectory $directory -ReadErrors $ReadErrors)) { continue }
        $directoryErrors = @()
        try {
            Get-ChildItem -LiteralPath $directory -Force -ErrorAction SilentlyContinue -ErrorVariable +directoryErrors | ForEach-Object {
                if ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) { return }
                if ($_.PSIsContainer) {
                    $directories.Push($_.FullName)
                } elseif ($_.Name -like $Filter -and ($Days -eq 0 -or $_.LastWriteTime -lt $cutoff)) {
                    $_
                }
            }
        } catch [IO.PathTooLongException] {
            if ($directoryErrors.Count -eq 0) { $directoryErrors = @($_) }
        }
        if ($null -ne $ReadErrors) {
            foreach ($failure in $directoryErrors) { $ReadErrors.Add("$($directory)：$($failure.Exception.Message)") }
        }
    }
}

function Get-CleanupDriveRoot {
    param([string]$DriveRoot)
    if ($DriveRoot -notmatch '^[a-zA-Z]:\\?$') { throw '无效的磁盘根路径。' }
    $DriveRoot.Substring(0, 2).ToUpperInvariant() + '\'
}

function Get-CleanupRuleAvailability {
    param($Rule)
    if ($Rule.Risk -eq 'Blocked') { return $Rule.Note }
    if ($Rule['Admin'] -and -not (Test-CleanupAdministrator)) { return '需要管理员权限' }
    if (-not (Test-CleanupDirectory $Rule.Path)) { return '目录无法读取或包含链接' }
    return ''
}

function Get-SCCleanupTargets {
    param([Parameter(Mandatory)][string]$DriveRoot)
    $root = Get-CleanupDriveRoot $DriveRoot
    foreach ($rule in Get-CleanupRules $root) {
        $kind = if ($rule['Kind']) { $rule.Kind } else { 'DirectoryContents' }
        if ($rule.Risk -ne 'Blocked' -and -not (Test-Path -LiteralPath $rule.Path -PathType Container -ErrorAction SilentlyContinue)) { continue }
        $blockedReason = Get-CleanupRuleAvailability $rule
        $risk = if ($blockedReason) { 'Blocked' } else { $rule.Risk }
        $note = if ($blockedReason) { $blockedReason } else { $rule['Note'] }
        $bytes = 0L
        $count = 0
        $samples = [Collections.Generic.List[string]]::new(3)
        $readErrors = [Collections.Generic.List[string]]::new()
        if ($risk -ne 'Blocked') {
            $filter = if ($rule['Filter']) { $rule.Filter } else { '*' }
            Get-CleanupFiles -Path $rule.Path -Days $rule.Days -Filter $filter -ReadErrors $readErrors | ForEach-Object {
                $bytes += $_.Length
                $count++
                if ($kind -ne 'RecycleBin' -and $samples.Count -lt 3) { $samples.Add($_.Name) }
            }
        }
        if ($readErrors.Count) {
            $note = ("$note 已跳过 $($readErrors.Count) 处无法读取的位置，容量仅统计可读取的文件。").Trim()
        }
        [pscustomobject]@{
            Selected  = $risk -eq 'Safe'
            CanClean  = $risk -ne 'Blocked'
            Risk      = $risk
            RiskLabel = @{ Safe = '安全清理'; Caution = '谨慎清理'; Blocked = '不可清理' }[$risk]
            Note      = [string]$note
            LocationDetail = if ($note) { $note } else { $rule.Path }
            Drive     = $root.Substring(0, 1)
            Category  = $rule.Category
            Path      = $rule.Path
            Kind      = $kind
            FileCount = if ($risk -eq 'Blocked') { '—' } else { $count }
            SampleNames = $samples.ToArray()
            SkippedCount = $readErrors.Count
            SkippedDetails = ($readErrors | Select-Object -First 3) -join [Environment]::NewLine
            Bytes     = $bytes
            SizeText  = if ($risk -eq 'Blocked') { '—' } else { ConvertTo-SizeText $bytes }
        }
    }
}

function Find-CleanupRule {
    param($Target)
    $drive = [string](Get-OptionalProperty $Target 'Drive' '')
    if ($drive -notmatch '^[a-zA-Z]$') { return }
    $ruleRoot = Get-CleanupDriveRoot ($drive + ':')
    Get-CleanupRules $ruleRoot | Where-Object {
        $kind = if ($_['Kind']) { $_.Kind } else { 'DirectoryContents' }
        $_.Path -ieq $Target.Path -and $kind -eq $Target.Kind
    } | Select-Object -First 1
}

function Test-SafeCleanupTarget {
    param([Parameter(Mandatory)]$Target)
    if ((Get-OptionalProperty $Target 'Risk' '') -eq 'Blocked') { return $false }
    $rule = Find-CleanupRule $Target
    return ($null -ne $rule -and -not (Get-CleanupRuleAvailability $rule))
}

function Clear-SCCleanupTarget {
    param([Parameter(Mandatory)]$Target, [switch]$Confirmed)
    if (-not (Test-SafeCleanupTarget $Target)) { throw "安全检查拒绝清理路径：$($Target.Path)" }
    $rule = Find-CleanupRule $Target
    if ($rule.Risk -eq 'Caution' -and -not $Confirmed) { throw '谨慎清理项目需要用户确认。' }
    $errors = [System.Collections.Generic.List[string]]::new()
    $removedBytes = [long]0
    $removedCount = 0

    if ($Target.Kind -eq 'RecycleBin') {
        try {
            Clear-RecycleBin -DriveLetter $Target.Drive -Force -ErrorAction Stop
            $removedBytes = [long]$Target.Bytes
            $removedCount = [int]$Target.FileCount
        } catch { $errors.Add($_.Exception.Message) }
    } else {
        $filter = if ($rule['Filter']) { $rule.Filter } else { '*' }
        Get-CleanupFiles -Path $rule.Path -Days $rule.Days -Filter $filter -ReadErrors $errors |
            ForEach-Object {
                try {
                    if (([IO.File]::GetAttributes($_.FullName) -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                        return
                    }
                    $length = $_.Length
                    Remove-Item -LiteralPath $_.FullName -Force -ErrorAction Stop
                    $removedBytes += $length
                    $removedCount++
                } catch { $errors.Add("$($_.FullName): $($_.Exception.Message)") }
            }
    }
    [pscustomobject]@{
        RemovedBytes = $removedBytes
        RemovedCount = $removedCount
        Errors       = @($errors)
    }
}

function Get-SCCleanupPreview {
    param([Parameter(Mandatory)]$Target, [ValidateRange(1, 100)][int]$Limit = 30)
    $rule = Find-CleanupRule $Target
    if ($null -eq $rule) { throw '没有找到该项目的清理规则。' }
    $reason = Get-CleanupRuleAvailability $rule
    if ($reason) { return [pscustomobject]@{ Description = $reason; Items = @() } }
    if ($rule['Kind'] -eq 'RecycleBin') {
        return [pscustomobject]@{
            Description = '将清空当前磁盘的回收站。清理前可在回收站中查看和还原文件。'
            Items = @()
        }
    }
    $filter = if ($rule['Filter']) { $rule.Filter } else { '*' }
    $readErrors = [Collections.Generic.List[string]]::new()
    $sample = @(Get-CleanupFiles -Path $rule.Path -Days $rule.Days -Filter $filter -ReadErrors $readErrors |
        Select-Object -First ($Limit + 1))
    $files = @($sample | Select-Object -First $Limit | ForEach-Object {
        [pscustomobject]@{ Name = $_.Name; Path = $_.FullName; SizeText = ConvertTo-SizeText $_.Length; Modified = $_.LastWriteTime.ToString('yyyy-MM-dd HH:mm') }
    })
    $description = "仅处理上次修改时间超过 $($rule.Days) 天的文件。"
    if ($rule['Filter']) { $description += " 文件名匹配 $($rule.Filter)。" }
    if ($sample.Count -gt $Limit) { $description += " 此处显示前 $Limit 个文件。" }
    elseif ($files.Count -eq 0) { $description += ' 当前没有可处理的文件。' }
    if ($rule['Note']) { $description += " $($rule.Note)。" }
    if ($readErrors.Count) { $description += " 预览跳过了 $($readErrors.Count) 处无法读取的位置。" }
    [pscustomobject]@{ Description = $description; Items = $files }
}

function Get-SCInstalledApplication {
    param([switch]$RequireAppx)

    $locations = @(
        @{ Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'; Scope = '所有用户'; Arch = '64 位' },
        @{ Path = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'; Scope = '所有用户'; Arch = '32 位' },
        @{ Path = 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'; Scope = '当前用户'; Arch = '当前用户' }
    )
    $seen = @{}
    $apps = foreach ($location in $locations) {
        Get-ItemProperty -Path $location.Path -ErrorAction SilentlyContinue | ForEach-Object {
            $displayName = [string](Get-OptionalProperty $_ 'DisplayName' '')
            $displayVersion = [string](Get-OptionalProperty $_ 'DisplayVersion' '')
            $publisher = [string](Get-OptionalProperty $_ 'Publisher' '')
            $systemComponent = Get-OptionalProperty $_ 'SystemComponent' 0
            $parentKeyName = [string](Get-OptionalProperty $_ 'ParentKeyName' '')
            if ([string]::IsNullOrWhiteSpace($displayName) -or $systemComponent -eq 1 -or $parentKeyName) { return }
            $keyName = Split-Path $_.PSPath -Leaf
            $identity = '{0}|{1}|{2}' -f $displayName, $displayVersion, $publisher
            if ($seen.ContainsKey($identity)) { return }
            $seen[$identity] = $true
            $estimatedSize = Get-OptionalProperty $_ 'EstimatedSize' 0
            [pscustomobject]@{
                Selected            = $false
                Name                = $displayName
                Version             = $displayVersion
                Publisher           = $publisher
                InstallDate         = [string](Get-OptionalProperty $_ 'InstallDate' '')
                EstimatedSizeBytes  = if ($estimatedSize) { [long]$estimatedSize * 1KB } else { 0L }
                SizeText            = if ($estimatedSize) { ConvertTo-SizeText ([long]$estimatedSize * 1KB) } else { '未知' }
                Scope               = $location.Scope
                Architecture        = $location.Arch
                InstallLocation     = [string](Get-OptionalProperty $_ 'InstallLocation' '')
                UninstallString     = [string](Get-OptionalProperty $_ 'UninstallString' '')
                QuietUninstallString= [string](Get-OptionalProperty $_ 'QuietUninstallString' '')
                RegistryKey         = $keyName
                Source              = 'Registry'
                PackageFullName     = ''
                PackageFamilyName   = ''
            }
        }
    }
    $storeApps = @()
    if (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue) {
        try {
            $storeApps = @(Get-AppxPackage -ErrorAction Stop |
                Where-Object { -not $_.IsFramework -and -not $_.NonRemovable } |
                ForEach-Object {
                    $identity = 'appx|{0}' -f $_.PackageFamilyName
                    if ($seen.ContainsKey($identity)) { return }
                    $seen[$identity] = $true
                    [pscustomobject]@{
                        Selected             = $false
                        Name                 = [string]$_.Name
                        Version              = [string]$_.Version
                        Publisher            = [string]$_.PublisherId
                        InstallDate          = ''
                        EstimatedSizeBytes   = 0L
                        SizeText             = '未知'
                        Scope                = '当前用户'
                        Architecture         = [string]$_.Architecture
                        InstallLocation      = [string]$_.InstallLocation
                        UninstallString      = 'Windows Appx'
                        QuietUninstallString = ''
                        RegistryKey          = ''
                        Source               = 'Appx'
                        PackageFullName      = [string]$_.PackageFullName
                        PackageFamilyName    = [string]$_.PackageFamilyName
                    }
                })
        } catch {
            if ($RequireAppx) { throw }
            # 某些受限账户无法读取 Appx 数据库；传统桌面软件列表仍然可用。
            $storeApps = @()
        }
    } elseif ($RequireAppx) {
        throw '当前环境无法读取 Windows 应用包列表。'
    }
    @($apps) + @($storeApps) | Sort-Object Name
}

function Split-CommandLine {
    param([Parameter(Mandatory)][string]$CommandLine)
    $value = [Environment]::ExpandEnvironmentVariables($CommandLine.Trim())
    if ($value -match '^\s*"([^"]+)"\s*(.*)$') {
        return [pscustomobject]@{ FilePath = $matches[1]; Arguments = $matches[2] }
    }
    if ($value -match '^\s*(.+?\.exe)\s*(.*)$') {
        return [pscustomobject]@{ FilePath = $matches[1]; Arguments = $matches[2] }
    }
    throw '无法解析卸载命令。'
}

function Start-SCUninstaller {
    param([Parameter(Mandatory)]$Application)
    if ((Get-OptionalProperty $Application 'Source' 'Registry') -eq 'Appx') {
        $packageFullName = [string](Get-OptionalProperty $Application 'PackageFullName' '')
        if ([string]::IsNullOrWhiteSpace($packageFullName)) { throw '缺少 Windows 应用包标识。' }
        Remove-AppxPackage -Package $packageFullName -ErrorAction Stop
        return
    }
    $command = if (-not [string]::IsNullOrWhiteSpace($Application.UninstallString)) {
        $Application.UninstallString
    } elseif (-not [string]::IsNullOrWhiteSpace($Application.QuietUninstallString)) {
        $Application.QuietUninstallString
    } else { throw '该软件没有注册卸载命令。' }

    if ($command -match '(?i)msiexec(?:\.exe)?\s+/(?:I|X)\s*({[0-9A-F-]+})') {
        return Start-Process -FilePath 'msiexec.exe' -ArgumentList "/x $($matches[1])" -PassThru -ErrorAction Stop
    }
    $parts = Split-CommandLine $command
    $startParameters = @{
        FilePath = $parts.FilePath
        PassThru = $true
        ErrorAction = 'Stop'
    }
    if (-not [string]::IsNullOrWhiteSpace($parts.Arguments)) {
        $startParameters.ArgumentList = $parts.Arguments
    }
    Start-Process @startParameters
}

function Get-AppNameCandidates {
    param([string]$Name)
    $values = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    if ([string]::IsNullOrWhiteSpace($Name)) { return @() }
    [void]$values.Add($Name.Trim())
    $clean = $Name -replace '(?i)\s*(\(?(x64|x86|64-bit|32-bit)\)?|version\s*[\d.]+|v?\d+(\.\d+)+)\s*$', ''
    $clean = $clean.Trim(' ', '-', '_')
    if ($clean.Length -ge 3) { [void]$values.Add($clean) }
    @($values)
}

function Test-SafeLeftoverPath {
    param([Parameter(Mandatory)][string]$Path)
    $full = [System.IO.Path]::GetFullPath($Path).TrimEnd('\')
    $blocked = @(
        $env:SystemDrive.TrimEnd('\'), $env:windir.TrimEnd('\'), $env:USERPROFILE.TrimEnd('\'),
        $env:ProgramFiles.TrimEnd('\'), (${env:ProgramFiles(x86)}).TrimEnd('\'), $env:ProgramData.TrimEnd('\'),
        $env:LOCALAPPDATA.TrimEnd('\'), $env:APPDATA.TrimEnd('\')
    ) | Where-Object { $_ }
    if ($blocked -contains $full) { return $false }
    $approvedRoots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramData, $env:LOCALAPPDATA, $env:APPDATA) | Where-Object { $_ }
    foreach ($approvedRoot in $approvedRoots) {
        $normalizedRoot = [System.IO.Path]::GetFullPath($approvedRoot).TrimEnd('\') + '\'
        if ($full.StartsWith($normalizedRoot, [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    return $false
}

function Get-SCApplicationLeftovers {
    param([Parameter(Mandatory)]$Application)
    $results = [System.Collections.Generic.List[object]]::new()
    $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    $candidates = @(Get-AppNameCandidates $Application.Name)

    if ((Get-OptionalProperty $Application 'Source' 'Registry') -eq 'Appx') {
        $familyName = [string](Get-OptionalProperty $Application 'PackageFamilyName' '')
        if (-not [string]::IsNullOrWhiteSpace($familyName)) {
            $appxData = Join-Path (Join-Path $env:LOCALAPPDATA 'Packages') $familyName
            if ((Test-Path -LiteralPath $appxData) -and (Test-SafeLeftoverPath $appxData)) {
                [void]$seen.Add([System.IO.Path]::GetFullPath($appxData))
            }
        }
    }

    if ((Get-OptionalProperty $Application 'Source' 'Registry') -ne 'Appx' -and $Application.InstallLocation -and (Test-Path -LiteralPath $Application.InstallLocation) -and (Test-SafeLeftoverPath $Application.InstallLocation)) {
        [void]$seen.Add([System.IO.Path]::GetFullPath($Application.InstallLocation))
    }
    $roots = @($env:LOCALAPPDATA, $env:APPDATA, $env:ProgramData, $env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }
    foreach ($root in $roots) {
        foreach ($name in $candidates) {
            $path = Join-Path $root $name
            if ((Test-Path -LiteralPath $path) -and (Test-SafeLeftoverPath $path)) { [void]$seen.Add([System.IO.Path]::GetFullPath($path)) }
        }
    }
    foreach ($path in $seen) {
        $stats = Get-DirectoryStats $path
        $results.Add([pscustomobject]@{
            Selected = $false
            Risk = 'Caution'
            RiskLabel = '谨慎清理'
            Note = '可能含个人配置或数据'
            Path = $path
            FileCount = $stats.Count
            Bytes = $stats.Bytes
            SizeText = ConvertTo-SizeText $stats.Bytes
        })
    }
    $results
}

function Remove-SCApplicationLeftover {
    param([Parameter(Mandatory)][string]$Path, [switch]$Confirmed)
    if (-not $Confirmed) { throw '删除软件残留需要用户确认。' }
    if (-not (Test-SafeLeftoverPath $Path)) { throw "安全检查拒绝删除路径：$Path" }
    if (-not (Test-Path -LiteralPath $Path)) { return }
    Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop
}

function Publish-SCUsageProgress {
    param($Tracker, [switch]$Force)
    if ($null -eq $Tracker.Progress) { return }
    $elapsed = $Tracker.Clock.ElapsedMilliseconds
    if (-not $Force -and $elapsed - $Tracker.LastUpdate -lt 180) { return }
    $Tracker.LastUpdate = $elapsed
    $Tracker.Progress['Snapshot'] = [pscustomobject]@{
        Path = $Tracker.CurrentPath
        Files = $Tracker.Files
        Bytes = $Tracker.Bytes
        Skipped = $Tracker.Skipped
        Elapsed = [int]($elapsed / 1000)
    }
}

function Add-SCLargeFileCandidate {
    param($Tracker, [IO.FileInfo]$Entry, [long]$Length)
    if ($Tracker.Largest.Count -eq $Tracker.Limit) { $Tracker.Largest.RemoveAt(0) }
    # File count makes equal sizes distinct without retaining every file in memory.
    $key = '{0:D20}|{1:D20}' -f $Length, $Tracker.Files
    $Tracker.Largest.Add($key, [pscustomobject]@{
        Name = $Entry.Name; Path = $Entry.FullName; Kind = '文件'
        IsDirectory = $false; Available = $true; Bytes = $Length; Files = 1
        SizeText = ConvertTo-SizeText $Length
        ScanNote = $Entry.DirectoryName
        Modified = $Entry.LastWriteTime
        Share = 0.0; ShareText = '—'
    })
    if ($Tracker.Largest.Count -eq $Tracker.Limit) {
        $Tracker.Smallest = $Tracker.Largest.Values[0].Bytes
    }
}

function Measure-SCFolder {
    param([IO.DirectoryInfo]$Folder, [Threading.CancellationToken]$CancellationToken, $Tracker)

    $pending = [Collections.Generic.Stack[IO.DirectoryInfo]]::new()
    $pending.Push($Folder)
    $bytes = 0L
    $files = 0L
    $skipped = 0L
    while ($pending.Count -gt 0) {
        $CancellationToken.ThrowIfCancellationRequested()
        $directory = $pending.Pop()
        $Tracker.CurrentPath = $directory.FullName
        try {
            if ([IO.File]::GetAttributes($directory.FullName) -band [IO.FileAttributes]::ReparsePoint) {
                $skipped++
                $Tracker.Skipped++
                continue
            }
            foreach ($entry in $directory.EnumerateFileSystemInfos()) {
                $CancellationToken.ThrowIfCancellationRequested()
                try {
                    if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                        $skipped++
                        $Tracker.Skipped++
                    } elseif ($entry -is [IO.DirectoryInfo]) {
                        $pending.Push($entry)
                    } else {
                        $length = $entry.Length
                        $bytes += $length
                        $files++
                        $Tracker.Files++
                        $Tracker.Bytes += $length
                        if ($length -gt $Tracker.Smallest) { Add-SCLargeFileCandidate $Tracker $entry $length }
                        if (($Tracker.Files -band 255) -eq 0) { Publish-SCUsageProgress $Tracker }
                    }
                } catch [IO.IOException], [UnauthorizedAccessException], [Security.SecurityException] {
                    $skipped++
                    $Tracker.Skipped++
                }
            }
        } catch [IO.IOException], [UnauthorizedAccessException], [Security.SecurityException] {
            $skipped++
            $Tracker.Skipped++
        }
        Publish-SCUsageProgress $Tracker
    }
    [pscustomobject]@{ Bytes = $bytes; Files = $files; Skipped = $skipped }
}

function Get-SCDiskUsage {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Threading.CancellationToken]$CancellationToken = [Threading.CancellationToken]::None,
        [System.Collections.IDictionary]$ProgressState,
        [ValidateRange(1, 100)][int]$LargestFileLimit = 30
    )

    $CancellationToken.ThrowIfCancellationRequested()
    $directory = [IO.DirectoryInfo]::new($Path)
    if ($directory.Root.Name -notmatch '^[A-Za-z]:\\$' -or -not (Test-CleanupDirectory $directory.FullName)) {
        throw '该目录不可读取或经过链接，无法分析。'
    }
    $total = 0L
    $skipped = 0L
    $tracker = @{
        Largest = [Collections.Generic.SortedList[string,object]]::new([StringComparer]::Ordinal)
        Limit = $LargestFileLimit; Smallest = 0L
        Bytes = 0L; Files = 0L; Skipped = 0L; CurrentPath = $directory.FullName
        Progress = $ProgressState; Clock = [Diagnostics.Stopwatch]::StartNew(); LastUpdate = 0L
    }
    Publish-SCUsageProgress $tracker -Force
    $items = [Collections.Generic.List[object]]::new()
    foreach ($entry in $directory.EnumerateFileSystemInfos()) {
        $CancellationToken.ThrowIfCancellationRequested()
        $isDirectory = $entry -is [IO.DirectoryInfo]
        $available = $true
        $bytes = 0L
        $files = 0L
        $omitted = 0L
        $measuredFolder = $false
        $tracker.CurrentPath = $directory.FullName
        try {
            if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                $available = $false
                $omitted = 1
                $kind = '链接或占位文件'
            } elseif ($isDirectory) {
                $kind = '文件夹'
                $stats = Measure-SCFolder $entry $CancellationToken $tracker
                $measuredFolder = $true
                $bytes = $stats.Bytes
                $files = $stats.Files
                $omitted = $stats.Skipped
            } else {
                $kind = '文件'
                $bytes = $entry.Length
                $files = 1
                $tracker.Files++
                $tracker.Bytes += $bytes
                if ($bytes -gt $tracker.Smallest) { Add-SCLargeFileCandidate $tracker $entry $bytes }
            }
        } catch [IO.IOException], [UnauthorizedAccessException], [Security.SecurityException] {
            $available = $false
            $omitted = 1
            $kind = '无法读取'
        }
        if (-not $measuredFolder) { $tracker.Skipped += $omitted }
        Publish-SCUsageProgress $tracker
        $total += $bytes
        $skipped += $omitted
        $items.Add([pscustomobject]@{
            Name = $entry.Name
            Path = $entry.FullName
            Kind = $kind
            IsDirectory = $isDirectory
            Available = $available
            Bytes = $bytes
            SizeText = if ($available) { ConvertTo-SizeText $bytes } else { '—' }
            Files = $files
            ScanNote = if ($omitted -gt 0) { "跳过 $omitted 项" } else { '' }
            Share = 0.0
            ShareText = '—'
        })
    }
    $largest = @($tracker.Largest.Values | Sort-Object -Property @{ Expression = 'Bytes'; Descending = $true }, 'Name')
    foreach ($item in @($items.ToArray()) + $largest) {
        if ($item.Available -and $total -gt 0) {
            $item.Share = 100.0 * $item.Bytes / $total
            $item.ShareText = '{0:N1}%' -f $item.Share
        }
    }
    $CancellationToken.ThrowIfCancellationRequested()
    Publish-SCUsageProgress $tracker -Force
    [pscustomobject]@{
        Path = $directory.FullName
        Bytes = $total
        Skipped = $skipped
        Files = $tracker.Files
        Items = @($items | Sort-Object -Property @{ Expression = 'Bytes'; Descending = $true }, 'Name')
        LargestFiles = $largest
    }
}

function Split-SCUsageMap {
    param([object[]]$Tiles, [int]$First, [int]$Last, [double]$Weight,
        [double]$X, [double]$Y, [double]$Width, [double]$Height, [Nullable[bool]]$PreferHorizontal)
    if ($First -eq $Last) {
        [pscustomobject]@{ Item = $Tiles[$First]; Index = $First; X = $X; Y = $Y; Width = $Width; Height = $Height }
        return
    }
    $leftWeight = [double]$Tiles[$First].Bytes
    # Let a dominant item take one whole edge before dividing the remaining area.
    $featureLargest = $leftWeight / $Weight -ge .38
    $split = $First
    while (-not $featureLargest -and $split -lt ($Last - 1)) {
        $nextWeight = $leftWeight + $Tiles[$split + 1].Bytes
        if ([Math]::Abs($Weight / 2 - $nextWeight) -gt [Math]::Abs($Weight / 2 - $leftWeight)) { break }
        $leftWeight = $nextWeight
        $split++
    }
    $fraction = $leftWeight / $Weight
    $rightWeight = $Weight - $leftWeight
    $horizontal = $Width -lt $Height
    if ($null -ne $PreferHorizontal -and $Width -ge .6 * $Height -and $Width -le 1.8 * $Height) {
        $horizontal = [bool]$PreferHorizontal
    }
    $nextHorizontal = if ($featureLargest) { -not $horizontal } else { $null }
    if (-not $horizontal) {
        $leftWidth = $Width * $fraction
        Split-SCUsageMap $Tiles $First $split $leftWeight $X $Y $leftWidth $Height
        Split-SCUsageMap $Tiles ($split + 1) $Last $rightWeight ($X + $leftWidth) $Y ($Width - $leftWidth) $Height $nextHorizontal
    } else {
        $topHeight = $Height * $fraction
        Split-SCUsageMap $Tiles $First $split $leftWeight $X $Y $Width $topHeight
        Split-SCUsageMap $Tiles ($split + 1) $Last $rightWeight $X ($Y + $topHeight) $Width ($Height - $topHeight) $nextHorizontal
    }
}

function Get-SCUsageMapLayout {
    param([object[]]$Items, [double]$Width, [double]$Height, [ValidateRange(2, 100)][int]$Limit = 24)
    if ($Width -le 0 -or $Height -le 0) { return }
    $ordered = @($Items | Where-Object { $_.Available -and $_.Bytes -gt 0 } |
        Sort-Object -Property @{ Expression = 'Bytes'; Descending = $true }, Name)
    if ($ordered.Count -eq 0) { return }
    $tiles = $ordered
    if ($ordered.Count -gt $Limit) {
        $remainder = @($ordered | Select-Object -Skip ($Limit - 1))
        $bytes = [long]($remainder | Measure-Object -Property Bytes -Sum).Sum
        $tiles = @($ordered | Select-Object -First ($Limit - 1)) + @([pscustomobject]@{
            Name = "其他 $($remainder.Count) 项"; Path = ''; Kind = '汇总'; Bytes = $bytes
            SizeText = ConvertTo-SizeText $bytes; Available = $false; IsDirectory = $false
            ShareText = ''; IsAggregate = $true
        })
    }
    $weight = [double]($tiles | Measure-Object -Property Bytes -Sum).Sum
    Split-SCUsageMap $tiles 0 ($tiles.Count - 1) $weight 0 0 $Width $Height
}

function Get-SCHistoryDirectory {
    Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'SYSClean\History'
}

function Save-SCCleanupHistory {
    param([Parameter(Mandatory)][string]$Operation, [Parameter(Mandatory)][object[]]$Entries)

    $directory = Get-SCHistoryDirectory
    $null = [IO.Directory]::CreateDirectory($directory)
    $now = [DateTimeOffset]::UtcNow
    $name = $now.ToString('yyyyMMddHHmmssfffffff', [Globalization.CultureInfo]::InvariantCulture) + '-' + [guid]::NewGuid().ToString('N')
    $pendingPath = Join-Path $directory ($name + '.tmp')
    $recordPath = Join-Path $directory ($name + '.json')
    $record = [pscustomobject]@{ Time = $now.ToString('o'); Operation = $Operation; Entries = $Entries }
    try {
        [IO.File]::WriteAllText($pendingPath, (ConvertTo-Json -InputObject $record -Depth 6 -Compress), [Text.UTF8Encoding]::new($false))
        [IO.File]::Move($pendingPath, $recordPath)
    } finally {
        if ([IO.File]::Exists($pendingPath)) { [IO.File]::Delete($pendingPath) }
    }
}

function Get-SCCleanupHistory {
    param([ValidateRange(1, 1000)][int]$Limit = 200)

    $directory = Get-SCHistoryDirectory
    if (-not [IO.Directory]::Exists($directory)) { return }
    $read = 0
    foreach ($file in (Get-ChildItem -LiteralPath $directory -Filter '*.json' -File | Sort-Object Name -Descending)) {
        try {
            $record = Get-Content -LiteralPath $file.FullName -Encoding UTF8 -Raw | ConvertFrom-Json -ErrorAction Stop
            $time = [DateTimeOffset]::Parse([string]$record.Time).ToLocalTime()
            $entries = @($record.Entries)
            if ($entries.Count -eq 0 -or $null -eq $entries[0]) { continue }
            $bytes = [long]($entries | Measure-Object Bytes -Sum).Sum
            $failures = [long]($entries | Measure-Object Failures -Sum).Sum
            $approximate = @($entries | Where-Object Approximate).Count -gt 0
            [pscustomobject]@{
                Id = $file.BaseName
                Time = $time.ToString('yyyy-MM-dd HH:mm:ss')
                Operation = [string]$record.Operation
                Bytes = $bytes
                SizeText = if ($approximate) { '约 ' + (ConvertTo-SizeText $bytes) } else { ConvertTo-SizeText $bytes }
                Failures = $failures
                Count = $entries.Count
                Entries = $entries
            }
            $read++
            if ($read -ge $Limit) { break }
        } catch {
            # A damaged record should not prevent loading the remaining history.
            Write-Verbose "无法读取清理记录 $($file.Name)：$($_.Exception.Message)"
        }
    }
}

Export-ModuleMember -Function ConvertTo-SizeText, Get-SCDriveInfo, Get-SCCleanupTargets, Clear-SCCleanupTarget, Get-SCCleanupPreview, Get-SCInstalledApplication, Start-SCUninstaller, Get-SCApplicationLeftovers, Remove-SCApplicationLeftover, Test-SafeCleanupTarget, Test-SafeLeftoverPath, Get-SCDiskUsage, Get-SCUsageMapLayout, Save-SCCleanupHistory, Get-SCCleanupHistory
