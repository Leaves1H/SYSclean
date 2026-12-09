Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Split-Path $PSScriptRoot -Parent
$core = Import-Module (Join-Path $root 'src\SYSClean.Core.psm1') -Force -PassThru

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw "断言失败：$Message" }
}

Assert-True ((ConvertTo-SizeText 1KB) -match 'KB') '容量格式化应输出 KB'

$longPathScan = & $core {
    $scanRoot = [IO.Path]::GetPathRoot($env:windir)
    $fixturePath = $scanRoot + ('nested\' * 5000)
    function Get-ChildItem {
        [CmdletBinding()]
        param([string]$LiteralPath, [switch]$Force)
        [pscustomobject]@{ Name = 'deep'; FullName = $fixturePath; Attributes = [IO.FileAttributes]::Directory; PSIsContainer = $true }
        [pscustomobject]@{ Name = 'keep-scanning.tmp'; Attributes = [IO.FileAttributes]::Normal; PSIsContainer = $false }
    }
    $readErrors = [Collections.Generic.List[string]]::new()
    $files = @(Get-CleanupFiles -Path $scanRoot -ReadErrors $readErrors)
    [pscustomobject]@{ Skipped = $readErrors.Count; Files = $files }
}
Assert-True ($longPathScan.Skipped -eq 1 -and $longPathScan.Files.Count -eq 1 -and
    $longPathScan.Files[0].Name -eq 'keep-scanning.tmp') '路径过长时应记录跳过，并返回其他可扫描文件'

$drives = @(Get-SCDriveInfo)
Assert-True ($drives.Count -gt 0) '至少应检测到一个固定磁盘'
Assert-True (@($drives | Where-Object IsSystem).Count -eq 1) '应识别一个系统盘'

$unsafeRoot = [pscustomobject]@{ Path = $env:SystemDrive + '\'; Kind = 'DirectoryContents' }
Assert-True (-not (Test-SafeCleanupTarget $unsafeRoot)) '必须拒绝清理磁盘根目录'
Assert-True (-not (Test-SafeLeftoverPath $env:ProgramFiles)) '必须拒绝删除 Program Files 根目录'
Assert-True (-not (Test-SafeLeftoverPath $env:USERPROFILE)) '必须拒绝删除用户主目录'

$applications = @(Get-SCInstalledApplication)
Assert-True ($applications.Count -gt 0) '应读取到至少一个已安装软件'
Assert-True (-not [string]::IsNullOrWhiteSpace($applications[0].Name)) '软件名称不能为空'

# Capture the launch parameters without running any uninstaller.
$launches = & $core {
    function Start-Process {
        [CmdletBinding()]
        param([string]$FilePath, [ValidateNotNullOrEmpty()][string[]]$ArgumentList, [switch]$PassThru)
        [pscustomobject]@{
            FilePath = $FilePath
            HasArguments = $PSBoundParameters.ContainsKey('ArgumentList')
            Arguments = $ArgumentList -join ' '
        }
    }

    foreach ($command in @('D:\Example Game (123)\Uninstall.exe', '"D:\Example Game (123)\Uninstall.exe" /remove "Example Game"')) {
        Start-SCUninstaller ([pscustomobject]@{ UninstallString = $command; QuietUninstallString = '' })
    }
}
Assert-True ($launches.Count -eq 2) '应生成两条卸载启动记录'
Assert-True ($launches[0].FilePath -eq 'D:\Example Game (123)\Uninstall.exe') '应保留卸载程序的完整路径'
Assert-True (-not $launches[0].HasArguments) '无参数的卸载命令不应传入 ArgumentList'
Assert-True ($launches[1].Arguments -ceq '/remove "Example Game"') '应保留卸载参数及引号'

$tokens = $null; $parseErrors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile(
    (Join-Path $root 'SYSClean.ps1'), [ref]$tokens, [ref]$parseErrors
)
Assert-True ($parseErrors.Count -eq 0) '主界面脚本必须通过 PowerShell 语法解析'

. (Join-Path $root 'SYSClean.ps1') -SmokeTest -AppVersion '1.0.2'

Assert-True ($versionButton.Content -eq 'v1.0.2' -and $updateNotice.Visibility -eq 'Collapsed') '应显示当前版本，默认隐藏更新提醒'
$release = [pscustomobject]@{ tag_name = 'v1.0.10'; draft = $false; prerelease = $false }
$newVersion = Get-NewerStableVersion $AppVersion $release
Assert-True ($newVersion -eq [version]'1.0.10') '应按数值比较版本号'
Update-VersionNotice $newVersion
Assert-True ($updateNotice.Visibility -eq 'Visible' -and $updateNotice.Tag -like '*/tag/v1.0.10') '新版本应在版本号旁提供发布页入口'
$release.prerelease = $true
Assert-True ($null -eq (Get-NewerStableVersion $AppVersion $release)) '预发行版不应触发提醒'
$release.prerelease = $false
$release.tag_name = 'v1.0.2'
Assert-True ($null -eq (Get-NewerStableVersion $AppVersion $release)) '相同版本不应触发提醒'
Update-VersionNotice $null
Assert-True ($updateNotice.Visibility -eq 'Collapsed') '无更新时应隐藏提醒'

$overviewTab = Find-Control 'OverviewTab'
$systemTab = Find-Control 'SystemTab'
$mainTabs.SelectedItem = $systemTab
foreach ($tab in $overviewTab, $systemTab) {
    $null = $tab.ApplyTemplate()
    $surface = $tab.Template.FindName('NavigationSurface', $tab)
    Assert-True ($surface.BorderThickness -eq [Windows.Thickness]::new(0)) '侧栏卡片不应有常驻描边'
    $expectedOpacity = if ($tab -eq $systemTab) { 1 } else { 0 }
    Assert-True ($surface.Opacity -eq $expectedOpacity) '只有选中的侧栏项应显示悬浮卡片'
    if ($tab -eq $systemTab) {
        Assert-True ($surface.Effect -is [Windows.Media.Effects.DropShadowEffect] -and $surface.Effect.ShadowDepth -gt 0) '选中的侧栏项应有悬浮阴影'
    }
}
$mainTabs.SelectedItem = $overviewTab

# Give the templates a hidden WPF presentation source so visual state clocks render.
$buttonSourceParams = [Windows.Interop.HwndSourceParameters]::new('SYSClean button smoke test')
$buttonSourceParams.Width = 480
$buttonSourceParams.Height = 250
$buttonSourceParams.WindowStyle = -2147483648 # WS_POPUP without WS_VISIBLE
$buttonSource = [Windows.Interop.HwndSource]::new($buttonSourceParams)
try {
    $buttonPanel = [Windows.Controls.StackPanel]::new()
    $buttonSource.RootVisual = $buttonPanel
    $buttons = @(foreach ($variant in 'Primary', 'SecondaryButton', 'DangerButton', 'CompactButton') {
        $button = [Windows.Controls.Button]::new()
        $button.FontSize = $window.FontSize
        $button.FontFamily = $window.FontFamily
        $button.Content = '清理所选软件'
        $button.HorizontalAlignment = 'Left'
        $button.Style = if ($variant -eq 'Primary') { $window.Resources[[Windows.Controls.Button]] } else { $window.Resources[$variant] }
        $null = $buttonPanel.Children.Add($button)
        $button
    })
    $testSize = [Windows.Size]::new(480, 250)
    $buttonPanel.Measure($testSize)
    $buttonPanel.Arrange([Windows.Rect]::new($testSize))
    $buttonPanel.UpdateLayout()
    foreach ($button in $buttons) {
        $pill = $button.Template.FindName('Pill', $button)
        $caption = $button.Template.FindName('Caption', $button)
        $expectedRadius = if ($button.MinHeight -eq 32) { 9 } else { 11 }
        Assert-True ($pill.CornerRadius.TopLeft -eq $expectedRadius) '按钮圆角应与设计稿一致'
        Assert-True (([Windows.Rect]::new($button.RenderSize)).Contains(
            $caption.TransformToAncestor($button).TransformBounds([Windows.Rect]::new($caption.RenderSize))
        )) '按钮文字必须完整落在按钮范围内'
    }
    foreach ($state in 'Normal','MouseOver','Pressed','Focused','Disabled') {
        foreach ($button in $buttons) {
            $button.IsEnabled = $state -ne 'Disabled'
            $null = [Windows.VisualStateManager]::GoToState($button, 'Normal', $false)
            $null = [Windows.VisualStateManager]::GoToState($button, 'Unfocused', $false)
            Assert-True ([Windows.VisualStateManager]::GoToState($button, $state, $false)) "按钮应支持 $state 状态"
        }
        $frame = [Windows.Threading.DispatcherFrame]::new()
        $timer = [Windows.Threading.DispatcherTimer]::new()
        $timer.Interval = [TimeSpan]::FromMilliseconds(35)
        $timer.Add_Tick({ $timer.Stop(); $frame.Continue = $false })
        $timer.Start()
        [Windows.Threading.Dispatcher]::PushFrame($frame)
        foreach ($button in $buttons) {
            $targetOpacity = switch ($state) { 'MouseOver' { .10 }; 'Pressed' { .20 }; default { 0 } }
            $wash = $button.Template.FindName('StateWash', $button)
            $ring = $button.Template.FindName('FocusRing', $button)
            $caption = $button.Template.FindName('Caption', $button)
            Assert-True ([math]::Abs($wash.Opacity - $targetOpacity) -lt .01) "按钮 $state 状态应显示正确底色"
            Assert-True ($button.RenderTransform.Value.IsIdentity) '按钮状态不得改变图形或点击区域尺寸'
            Assert-True ($caption.Opacity -eq 1) '按钮状态不得淡化文字'
            if ($state -eq 'Focused') { Assert-True ($ring.Opacity -eq 1) '键盘聚焦应显示完整焦点环' }
            if ($state -eq 'Disabled') {
                Assert-True (([Windows.Documents.TextElement]::GetForeground($caption).Color).ToString() -eq '#FF677D99') '禁用文字应保持可读'
            }
        }
    }
} finally { $buttonSource.Dispose() }

$residualFixture = [pscustomobject]@{ Path = 'SYSClean-fixture'; Bytes = 1L; Selected = $false }
$residualGrid = Find-Control 'ResidualGrid'
Set-GridItems $residualGrid @($residualFixture)
Update-ResidualSelection
Assert-True (-not (Find-Control 'ResidualRemove').IsEnabled) '残留候选项默认不应勾选'
$residualFixture.Selected = $true
Update-ResidualSelection
Assert-True ((Find-Control 'ResidualRemove').IsEnabled) '勾选候选目录后才应允许删除'
Set-GridItems $residualGrid @()
Update-ResidualSelection
Assert-True (-not (Find-Control 'ResidualRemove').IsEnabled) '空列表应禁用删除按钮'

# Render the real search control and check that its text has a usable viewport.
$savedApps = $script:AllApps
$script:AllApps = @(
    [pscustomobject]@{ Name = '搜索样例 App'; Publisher = 'Example Publisher'; Version = ''; SizeText = ''; Scope = ''; Architecture = '' }
    [pscustomobject]@{ Name = 'Unrelated'; Publisher = 'Other'; Version = ''; SizeText = ''; Scope = ''; Architecture = '' }
)
$mainTabs.SelectedItem = Find-Control 'AppsTab'
$surface = $window.Content
$viewport = [Windows.Size]::new(900, 650)
$searchBox.AppendText('搜索样例 App')
$surface.Measure($viewport)
$surface.Arrange([Windows.Rect]::new($viewport))
$surface.UpdateLayout()
$firstGlyph = $searchBox.GetRectFromCharacterIndex(0)
$lastGlyph = $searchBox.GetRectFromCharacterIndex($searchBox.Text.Length)
Assert-True (-not $firstGlyph.IsEmpty -and $firstGlyph.Height -gt 10 -and $lastGlyph.X -gt $firstGlyph.X) '搜索框必须实际布局和显示输入字符'
Assert-True ($firstGlyph.Y -ge 0 -and $firstGlyph.Bottom -le $searchBox.ActualHeight) '搜索文本必须位于可见区域'
Assert-True ($appsGrid.Items.Count -eq 1 -and $appsGrid.Items[0].Name -eq '搜索样例 App') '输入中文和英文后应正确筛选'
$script:AllApps = $savedApps
$searchBox.Clear()

$targets = @($systemGrid.Items) + @($otherGrid.Items)
Assert-True (@($targets | Where-Object Risk -EQ 'Blocked').Count -gt 0) '应列出受保护项目'
foreach ($target in $targets) {
    Assert-True ($target.Risk -in 'Safe', 'Caution', 'Blocked') '每个清理项目必须有清理等级'
    Assert-True ($target.Selected -eq ($target.Risk -eq 'Safe')) '只默认勾选安全清理项'
    Assert-True ($target.CanClean -eq ($target.Risk -ne 'Blocked')) '不可清理项必须禁用'
}

$core = Get-Module SYSClean.Core
$cleanupCalls = & $core {
    function Test-CleanupDirectory { $true }
    function Clear-RecycleBin {
        [CmdletBinding()] param([string]$DriveLetter, [switch]$Force)
        $record.RecycleCalls++
    }
    function Remove-Item {
        [CmdletBinding()] param([string]$LiteralPath, [switch]$Force, [switch]$Recurse)
        throw 'Smoke tests must not delete any files.'
    }
    $record = @{ RecycleCalls = 0; CautionDenied = $false; BlockedDenied = $false }
    $drive = $env:SystemDrive.Substring(0, 1)
    $recycleBin = [pscustomobject]@{
        Drive = $drive; Kind = 'RecycleBin'; Risk = 'Safe'; Bytes = 0L; FileCount = 0
        Path = Join-Path ($env:SystemDrive + '\') '$RECYCLE.BIN'
    }
    try { Clear-SCCleanupTarget $recycleBin | Out-Null } catch { $record.CautionDenied = $true }
    Clear-SCCleanupTarget $recycleBin -Confirmed | Out-Null
    $protected = [pscustomobject]@{
        Drive = $drive; Kind = 'DirectoryContents'; Risk = 'Safe'
        Path = Join-Path $env:windir 'WinSxS'
    }
    try { Clear-SCCleanupTarget $protected -Confirmed | Out-Null } catch { $record.BlockedDenied = $true }
    $record
}
Assert-True ($cleanupCalls.CautionDenied -and $cleanupCalls.RecycleCalls -eq 1) '谨慎项需要一次明确确认'
Assert-True $cleanupCalls.BlockedDenied '确认后仍必须保护受保护目录'
$protectedTarget = $targets | Where-Object Risk -EQ 'Blocked' | Select-Object -First 1
$protectedPreview = Get-SCCleanupPreview -Target $protectedTarget
Assert-True ($protectedPreview.Items.Count -eq 0 -and $protectedPreview.Description) '受保护项目仅应显示原因'

# Check the UI flow with a synthetic target that cannot match any real cleanup rule.
& {
    $flow = @{ Dialogs = 0; CleanupCalls = 0; Approve = $false; Message = '' }
    function Clear-SCCleanupTarget($Target, [switch]$Confirmed) {
        if (-not $Confirmed) { throw 'The accepted confirmation must be passed to cleanup.' }
        $flow.CleanupCalls++
        [pscustomobject]@{ RemovedBytes = 0L; RemovedCount = 0; Errors = @() }
    }
    function Refresh-DriveChoices {}
    function Scan-SystemDrive {}

    $target = [pscustomobject]@{
        Selected = $true; CanClean = $true; Risk = 'Caution'; Bytes = 0L; SizeText = '0 B'
        Category = 'Smoke test'; Path = 'SYSClean-smoke-test'; Drive = '!'; Kind = 'DirectoryContents'
        RiskLabel = '谨慎清理'; Note = 'Synthetic caution message'
    }
    Set-GridItems $systemGrid @($target)
    $decisionTimer = [Windows.Threading.DispatcherTimer]::new()
    $decisionTimer.Interval = [TimeSpan]::FromMilliseconds(30)
    $decisionTimer.Add_Tick({
        $decisionTimer.Stop()
        $flow.Dialogs++
        $flow.Message = (Find-Control 'CleanupConfirmCautionText').Text
        $buttonName = if ($flow.Approve) { 'CleanupConfirmAccept' } else { 'CleanupConfirmCancel' }
        (Find-Control $buttonName).RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
    })
    $decisionTimer.Start()
    Invoke-Cleanup $systemGrid 'Smoke test'
    Assert-True ($flow.Dialogs -eq 1 -and $flow.CleanupCalls -eq 0) '取消一次确认后应终止清理'
    Assert-True ($flow.Message -like '*Synthetic caution message*') '确认弹窗应展示谨慎项的风险'

    $flow.Approve = $true
    $flow.Dialogs = 0
    $decisionTimer.Start()
    Invoke-Cleanup $systemGrid 'Smoke test'
    Assert-True ($flow.Dialogs -eq 1 -and $flow.CleanupCalls -eq 1) '谨慎项确认一次后应执行清理'
    Assert-True ((Find-Control 'CleanupResultPage').Visibility -eq 'Visible') '清理完成应显示结果页'
    Hide-FlowPage
    Set-GridItems $systemGrid $script:SystemTargets
}

$fixture = Join-Path ([IO.Path]::GetTempPath()) ('SYSClean-smoke-' + [guid]::NewGuid().ToString('N'))
$fixtureFolder = Join-Path $fixture '子目录'
$fixtureHistory = Join-Path $fixture 'History'
$fixtureFile = Join-Path $fixture 'test.bin'
$childFile = Join-Path $fixtureFolder 'nested.bin'
function Wait-SmokeAnalysis {
    $frame = [Windows.Threading.DispatcherFrame]::new()
    $timer = [Windows.Threading.DispatcherTimer]::new()
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $timer.Interval = [TimeSpan]::FromMilliseconds(35)
    $timer.Add_Tick({
        if ($null -eq $script:AnalysisJob -or $clock.Elapsed.TotalSeconds -gt 8) { $frame.Continue = $false }
    })
    $timer.Start()
    try { [Windows.Threading.Dispatcher]::PushFrame($frame) } finally { $timer.Stop() }
    Assert-True ($null -eq $script:AnalysisJob) '后台分析必须在规定时间内退出'
}
$null = [IO.Directory]::CreateDirectory($fixtureFolder)
try {
    [IO.File]::WriteAllBytes($fixtureFile, [byte[]]::new(120))
    [IO.File]::WriteAllBytes($childFile, [byte[]]::new(240))
    $testProgress = [hashtable]::Synchronized(@{})
    $analysis = Get-SCDiskUsage -Path $fixture -LargestFileLimit 1 -ProgressState $testProgress
    Assert-True ($analysis.Bytes -eq 360 -and $analysis.Items.Count -eq 2) '空间分析应累加当前层和子目录的文件大小'
    Assert-True ($analysis.LargestFiles.Count -eq 1 -and $analysis.LargestFiles[0].Name -eq 'nested.bin') '大文件排序应包含子目录中文件并遵守数量限制'
    Assert-True ($testProgress.Snapshot.Files -eq 2 -and $testProgress.Snapshot.Bytes -eq 360) '扫描进度应报告已统计数量与字节数'
    Assert-True ($analysis.Items[0].Name -eq '子目录' -and $analysis.Items[0].Bytes -eq 240) '空间分析应按大小降序显示'
    Assert-True ((Get-SCDiskUsage -Path $analysis.Items[0].Path).Items[0].Name -eq 'nested.bin') '应可逐层分析子目录'
    $layout = @(Get-SCUsageMapLayout -Items $analysis.Items -Width 300 -Height 100)
    Assert-True ($layout.Count -eq 2 -and [Math]::Abs($layout[0].Width * $layout[0].Height - 20000) -lt 0.1) '地图色块面积应按文件大小分配'
    $designTiles = @(86,64,38,16,10 | ForEach-Object { [pscustomobject]@{ Name = [string]$_; Bytes = $_; Available = $true } })
    $designLayout = @(Get-SCUsageMapLayout -Items $designTiles -Width 684 -Height 335)
    Assert-True ($designLayout.Count -eq 5 -and $designLayout[0].Height -eq 335 -and $designLayout[1].Y -eq 0 -and
        $designLayout[2].Y -gt 0 -and $designLayout[2].X -eq $designLayout[1].X) '地图应先呈现全高的主目录，再在右侧上下分区'
    foreach ($tile in $designLayout) {
        Assert-True ([Math]::Abs($tile.Width * $tile.Height - 684 * 335 * $tile.Item.Bytes / 214) -lt 0.1) '设计布局应保留精确的面积比例'
    }
    $usageDrive.SelectedValue = [IO.Path]::GetPathRoot($fixture)
    $mainTabs.SelectedItem = Find-Control 'UsageTab'
    Scan-DiskUsage $fixture
    Assert-True ($null -ne $script:AnalysisJob -and $mainTabs.IsEnabled -and -not $script:UiWorkActive) '后台分析不能锁住页面'
    $mainTabs.SelectedItem = Find-Control 'AppsTab'
    $searchBox.Text = 'analysis smoke'
    Assert-True ($null -ne $script:AnalysisJob -and $mainTabs.SelectedItem.Name -eq 'AppsTab' -and $searchBox.Text -eq 'analysis smoke') '扫描期间应能切到软件管理并输入搜索词'
    Wait-SmokeAnalysis
    Assert-True ($mainTabs.SelectedItem.Name -eq 'AppsTab') '后台结果就绪后不能抢占当前页面'
    $searchBox.Clear()
    $mainTabs.SelectedItem = Find-Control 'UsageTab'
    $firstSnapshot = $script:UsageSnapshot
    Assert-True ($null -ne $firstSnapshot -and $usageGrid.Items.Count -eq 2) '空间分析应在界面中显示结果'
    $usageKind.SelectedIndex = 1
    Assert-True ($usageGrid.Items.Count -eq 1 -and $usageGrid.Items[0].IsDirectory) '目录筛选应隐藏普通文件'
    $usageMode.SelectedIndex = 1
    Assert-True ($usageGrid.Items.Count -eq 2 -and $usageGrid.Items[0].Name -eq 'nested.bin') '大文件模式应独立于目录类型筛选，并显示最大的文件'
    $usageMode.SelectedIndex = 0
    $usageFilter.Text = '没有匹配的名称'
    Assert-True ($usageGrid.Items.Count -eq 0 -and (Find-Control 'UsageEmpty').Visibility -eq 'Visible') '搜索无匹配项时应显示空状态'
    $usageFilter.Clear()
    $usageKind.SelectedIndex = 0
    $usageMode.SelectedIndex = 2
    $surface.Measure($viewport)
    $surface.Arrange([Windows.Rect]::new($viewport))
    $surface.UpdateLayout()
    Show-UsageMap
    Assert-True ($usageMap.Children.Count -eq 2 -and $usageGrid.Visibility -eq 'Collapsed') '地图视图应绘制实际分析结果'
    Scan-DiskUsage $fixture -UseCache
    Assert-True ([object]::ReferenceEquals($script:UsageSnapshot, $firstSnapshot)) '返回近期目录时应复用分析结果'
    Clear-UsageCache
    Assert-True ($script:UsageCache.Count -eq 0) '清理后应让之前的目录缓存失效'
    Scan-DiskUsage $fixture
    Cancel-DiskUsage
    Wait-SmokeAnalysis
    Assert-True ([object]::ReferenceEquals($script:UsageSnapshot, $firstSnapshot)) '取消分析应保留上次结果'

    $tokenSource = [Threading.CancellationTokenSource]::new()
    try {
        $tokenSource.Cancel()
        $cancelled = $false
        try { Get-SCDiskUsage -Path $fixture -CancellationToken $tokenSource.Token | Out-Null } catch [OperationCanceledException] { $cancelled = $true }
        Assert-True $cancelled '空间分析应尊重取消请求'
    } finally { $tokenSource.Dispose() }

    $history = @(& (Get-Module SYSClean.Core) {
        function Get-SCHistoryDirectory { $fixtureHistory }
        $entry = [pscustomobject]@{
            Name = '测试回收站'; Path = $fixtureFile; Bytes = 120L
            Removed = 1; Unit = '个文件'; Failures = 1; Approximate = $true
            Reasons = @('示例：文件被占用')
        }
        Save-SCCleanupHistory -Operation '历史测试' -Entries @($entry)
        Get-SCCleanupHistory
    })
    Assert-True ($history.Count -eq 1 -and $history[0].Operation -eq '历史测试') '清理记录应可从磁盘重新加载'
    Assert-True ($history[0].SizeText -like '约*' -and $history[0].Failures -eq 1) '记录应保留估算标记和失败计数'
    Assert-True ($history[0].Entries[0].Reasons[0] -eq '示例：文件被占用') '记录应保留失败原因'
    Set-GridItems $historyGrid $history
    $script:HistoryRecords = $history
    $historyFilter.Text = 'test.bin'
    Assert-True ($historyGrid.Items.Count -eq 1) '清理记录应能按路径筛选'
    $historyState.SelectedIndex = 1
    Assert-True ($historyGrid.Items.Count -eq 0) '按成功筛选时应隐藏有失败项的记录'
    $historyState.SelectedIndex = 2
    Assert-True ($historyGrid.Items.Count -eq 1) '按失败筛选时应显示包含失败项的记录'
    Show-HistoryDetails
    Assert-True ($historyDetails.Text -like '*示例：文件被占用*') '记录详情中应显示失败原因'
} finally {
    if ([IO.Directory]::Exists($fixtureHistory)) {
        foreach ($path in [IO.Directory]::GetFiles($fixtureHistory)) { [IO.File]::Delete($path) }
        [IO.Directory]::Delete($fixtureHistory)
    }
    [IO.File]::Delete($childFile)
    [IO.File]::Delete($fixtureFile)
    [IO.Directory]::Delete($fixtureFolder)
    [IO.Directory]::Delete($fixture)
}

# Exercise the refresh flow with an in-memory app list and no real uninstaller.
$testApp = [pscustomobject]@{
    Name = 'Refresh sample'
    Publisher = 'Test'
    Source = 'Registry'
    RegistryKey = 'SYSCleanSmokeTest'
    Scope = 'CurrentUser'
    Architecture = '64 bit'
}
$script:TestAppInstalled = $true
function Get-SCInstalledApplication([switch]$RequireAppx) {
    if ($script:TestAppInstalled) { $testApp }
}
$searchBox.Text = 'Refresh sample'
$fakeProcess = [pscustomobject]@{ HasExited = $false }
$fakeProcess | Add-Member ScriptMethod Dispose {}
$script:PendingUninstall = @{
    Application = $testApp
    Process = $fakeProcess
    NextCheck = [DateTime]::MinValue
    Deadline = $null
}
Update-UninstallTracking
Assert-True ($null -eq $script:PendingUninstall.Deadline) '卸载器运行时应继续等待'
$fakeProcess.HasExited = $true
Update-UninstallTracking
Assert-True ($appsGrid.Items.Count -eq 1) '登记仍存在时应保留软件'
Assert-True (-not $leftoversButton.IsEnabled) '登记仍存在时不应启用残留入口'
$script:TestAppInstalled = $false
$script:PendingUninstall.NextCheck = [DateTime]::MinValue
Update-UninstallTracking
Assert-True ($appsGrid.Items.Count -eq 0) '软件登记消失后应自动从列表移除'
Assert-True ($leftoversButton.IsEnabled -and $script:LastUninstalled -eq $testApp) '应保留刚卸载软件的残留入口'
Assert-True ($searchBox.Text -eq 'Refresh sample') '刷新后应保留搜索条件'

Write-Host "通过：检测到 $($drives.Count) 个固定磁盘、$($applications.Count) 个软件；所有安全断言通过。" -ForegroundColor Green
