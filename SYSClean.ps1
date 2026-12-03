[CmdletBinding()]
param([switch]$SmokeTest, [string]$EmbeddedCore)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
if ($EmbeddedCore) {
    New-Module -Name 'SYSClean.Core' -ScriptBlock ([scriptblock]::Create($EmbeddedCore)) | Import-Module -Force
} else {
    Import-Module (Join-Path $PSScriptRoot 'src\SYSClean.Core.psm1') -Force
}

$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="SYSClean" Width="1120" Height="780" MinWidth="900" MinHeight="680"
        WindowStartupLocation="CenterScreen" Background="#FBF8F6"
        FontFamily="Segoe UI, Microsoft YaHei UI" FontSize="14" Foreground="#21192B" UseLayoutRounding="True">
  <Window.Resources>
    <SolidColorBrush x:Key="Ink" Color="#21192B"/>
    <SolidColorBrush x:Key="Muted" Color="#5D4F65"/>
    <SolidColorBrush x:Key="Paper" Color="#FFFFFF"/>
    <SolidColorBrush x:Key="Accent" Color="#573394"/>
    <LinearGradientBrush x:Key="FeatureWash" StartPoint="0,0" EndPoint="1,1">
      <GradientStop Color="#FFEEE0" Offset="0"/>
      <GradientStop Color="#F2E4FF" Offset=".56"/>
      <GradientStop Color="#DCCFFA" Offset="1"/>
    </LinearGradientBrush>
    <LinearGradientBrush x:Key="OrbitStroke" StartPoint="0,1" EndPoint="1,0">
      <GradientStop Color="#D05880" Offset="0"/>
      <GradientStop Color="#7753C3" Offset=".67"/>
      <GradientStop Color="#EFAC8E" Offset="1"/>
    </LinearGradientBrush>
    <Style TargetType="Button">
      <Setter Property="Padding" Value="15,7"/>
      <Setter Property="Margin" Value="5,0,0,0"/>
      <Setter Property="MinHeight" Value="40"/>
      <Setter Property="Background" Value="#DDCBFA"/>
      <Setter Property="BorderBrush" Value="#AE91D7"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Foreground" Value="#28133F"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="SnapsToDevicePixels" Value="True"/>
      <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Grid x:Name="ButtonRoot" Background="Transparent">
          <VisualStateManager.VisualStateGroups>
            <VisualStateGroup x:Name="CommonStates">
              <VisualStateGroup.Transitions><VisualTransition GeneratedDuration="__BUTTON_TRANSITION__"/></VisualStateGroup.Transitions>
              <VisualState x:Name="Normal"><Storyboard>
                <DoubleAnimation Storyboard.TargetName="StateWash" Storyboard.TargetProperty="Opacity" To="0" Duration="0"/>
              </Storyboard></VisualState>
              <VisualState x:Name="MouseOver"><Storyboard>
                <DoubleAnimation Storyboard.TargetName="StateWash" Storyboard.TargetProperty="Opacity" To=".10" Duration="0"/>
              </Storyboard></VisualState>
              <VisualState x:Name="Pressed"><Storyboard>
                <DoubleAnimation Storyboard.TargetName="StateWash" Storyboard.TargetProperty="Opacity" To=".20" Duration="0"/>
              </Storyboard></VisualState>
              <VisualState x:Name="Disabled"><Storyboard>
                <DoubleAnimation Storyboard.TargetName="StateWash" Storyboard.TargetProperty="Opacity" To="0" Duration="0"/>
              </Storyboard></VisualState>
            </VisualStateGroup>
            <VisualStateGroup x:Name="FocusStates">
              <VisualState x:Name="Focused"><Storyboard>
                <DoubleAnimation Storyboard.TargetName="FocusRing" Storyboard.TargetProperty="Opacity" To="1" Duration="0"/>
              </Storyboard></VisualState>
              <VisualState x:Name="Unfocused"><Storyboard>
                <DoubleAnimation Storyboard.TargetName="FocusRing" Storyboard.TargetProperty="Opacity" To="0" Duration="0"/>
              </Storyboard></VisualState>
            </VisualStateGroup>
          </VisualStateManager.VisualStateGroups>
          <Border x:Name="Pill" CornerRadius="20" Background="{TemplateBinding Background}" BorderThickness="{TemplateBinding BorderThickness}"
                  BorderBrush="{TemplateBinding BorderBrush}" IsHitTestVisible="False"/>
          <Border x:Name="StateWash" CornerRadius="19" Margin="1" Background="#553677" Opacity="0" IsHitTestVisible="False"/>
          <ContentPresenter x:Name="Caption" Margin="{TemplateBinding Padding}" HorizontalAlignment="Center" VerticalAlignment="Center"
                            RecognizesAccessKey="True" TextElement.Foreground="{TemplateBinding Foreground}"/>
          <Border x:Name="FocusRing" Margin="3" BorderThickness="1.5" BorderBrush="#643A97" CornerRadius="17" Opacity="0" IsHitTestVisible="False"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="MinHeight" Value="32">
            <Setter TargetName="Pill" Property="CornerRadius" Value="16"/>
            <Setter TargetName="StateWash" Property="CornerRadius" Value="15"/>
            <Setter TargetName="FocusRing" Property="CornerRadius" Value="13"/>
          </Trigger>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="StateWash" Property="Opacity" Value=".10"/></Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="StateWash" Property="Opacity" Value=".20"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="FocusRing" Property="Opacity" Value="1"/></Trigger>
          <Trigger Property="IsEnabled" Value="False">
            <Setter TargetName="Pill" Property="Background" Value="#EFEAF1"/>
            <Setter TargetName="Pill" Property="BorderBrush" Value="#DDD2E1"/>
            <Setter TargetName="StateWash" Property="Opacity" Value="0"/>
            <Setter TargetName="Caption" Property="TextElement.Foreground" Value="#594C62"/>
            <Setter TargetName="FocusRing" Property="Visibility" Value="Collapsed"/>
            <Setter Property="Cursor" Value="Arrow"/>
          </Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="SecondaryButton" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#FFFDFB"/>
      <Setter Property="BorderBrush" Value="#C7B6CE"/>
      <Setter Property="Foreground" Value="{StaticResource Ink}"/>
    </Style>
    <Style x:Key="CompactButton" TargetType="Button" BasedOn="{StaticResource SecondaryButton}">
      <Setter Property="Padding" Value="12,4"/>
      <Setter Property="MinHeight" Value="32"/>
    </Style>
    <Style x:Key="DangerButton" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#F9DCE3"/>
      <Setter Property="BorderBrush" Value="#D99AA9"/>
      <Setter Property="Foreground" Value="#6E233B"/>
    </Style>
    <Style x:Key="UsageTileButton" TargetType="Button">
      <Setter Property="Foreground" Value="{StaticResource Ink}"/>
      <Setter Property="BorderBrush" Value="#D8C8E6"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="TileSurface" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                BorderThickness="1" CornerRadius="8" ClipToBounds="True">
          <ContentPresenter Margin="8,4" VerticalAlignment="Center"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="TileSurface" Property="BorderBrush" Value="#75519D"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="TileSurface" Property="BorderBrush" Value="#573394"/></Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="TileSurface" Property="Opacity" Value=".82"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="TabItem">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="Padding" Value="18,0"/>
      <Setter Property="Margin" Value="2,0"/>
      <Setter Property="Height" Value="38"/>
      <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="TabItem">
        <Border x:Name="Pill" CornerRadius="19" Padding="{TemplateBinding Padding}" Background="Transparent" BorderThickness="1" BorderBrush="Transparent" SnapsToDevicePixels="True">
          <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center" TextElement.Foreground="{TemplateBinding Foreground}"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Pill" Property="Background" Value="#EAE0F4"/></Trigger>
          <Trigger Property="IsSelected" Value="True"><Setter TargetName="Pill" Property="Background" Value="#DCC9F7"/><Setter Property="Foreground" Value="#2B1547"/><Setter TargetName="Pill" Property="BorderBrush" Value="#B49ACE"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Pill" Property="BorderBrush" Value="#573394"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="PageTitle" TargetType="TextBlock">
      <Setter Property="FontSize" Value="35"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="SearchShell" TargetType="Border">
      <Setter Property="Background" Value="#FFFDFC"/>
      <Setter Property="BorderBrush" Value="#D7C5DE"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="17"/>
      <Setter Property="Padding" Value="12,2"/>
      <Style.Triggers>
        <Trigger Property="IsKeyboardFocusWithin" Value="True">
          <Setter Property="BorderBrush" Value="#7958A8"/>
          <Setter Property="Background" Value="#F7EEFC"/>
        </Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="SearchHint" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="IsHitTestVisible" Value="False"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
      <Setter Property="Visibility" Value="Collapsed"/>
    </Style>
    <Style TargetType="ComboBoxItem">
      <Setter Property="Foreground" Value="{StaticResource Ink}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ComboBoxItem">
        <Border x:Name="Choice" Margin="3,1" Padding="9,5" CornerRadius="8" Background="Transparent">
          <ContentPresenter TextElement.Foreground="{TemplateBinding Foreground}"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="Choice" Property="Background" Value="#F3E8FB"/></Trigger>
          <Trigger Property="IsSelected" Value="True"><Setter TargetName="Choice" Property="Background" Value="#E9D6FB"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="ComboBox">
      <Setter Property="Background" Value="#FFFDFC"/>
      <Setter Property="Foreground" Value="{StaticResource Ink}"/>
      <Setter Property="BorderBrush" Value="#D7C5DE"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ComboBox">
        <Grid>
          <Border x:Name="Field" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="1" CornerRadius="15"/>
          <ToggleButton Focusable="False" ClickMode="Press" IsChecked="{Binding IsDropDownOpen, RelativeSource={RelativeSource TemplatedParent}, Mode=TwoWay}">
            <ToggleButton.Template><ControlTemplate TargetType="ToggleButton">
              <Border Background="Transparent">
                <Path Data="M 1,1 L 5,5 L 9,1" Stroke="#614678" StrokeThickness="1.4" StrokeStartLineCap="Round" StrokeEndLineCap="Round"
                      StrokeLineJoin="Round" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,10,0"/>
              </Border>
            </ControlTemplate></ToggleButton.Template>
          </ToggleButton>
          <ContentPresenter IsHitTestVisible="False" Margin="10,0,24,0" VerticalAlignment="Center"
                            Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}"
                            ContentTemplateSelector="{TemplateBinding ItemTemplateSelector}" ContentStringFormat="{TemplateBinding SelectionBoxItemStringFormat}"
                            TextElement.Foreground="{TemplateBinding Foreground}"/>
          <Popup x:Name="PART_Popup" IsOpen="{TemplateBinding IsDropDownOpen}" Placement="Bottom"
                 PlacementTarget="{Binding RelativeSource={RelativeSource TemplatedParent}}" AllowsTransparency="True" Focusable="False">
            <Border Background="#FFFDFC" BorderBrush="#D7C5DE" BorderThickness="1" CornerRadius="13" Margin="0,3,0,0"
                    MinWidth="{TemplateBinding ActualWidth}" MaxHeight="{TemplateBinding MaxDropDownHeight}">
              <ScrollViewer CanContentScroll="True" Margin="2,3" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                <ItemsPresenter/>
              </ScrollViewer>
            </Border>
          </Popup>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Field" Property="BorderBrush" Value="#9370BB"/></Trigger>
          <Trigger Property="IsKeyboardFocusWithin" Value="True"><Setter TargetName="Field" Property="BorderBrush" Value="#7958A8"/></Trigger>
          <Trigger Property="IsDropDownOpen" Value="True"><Setter TargetName="Field" Property="Background" Value="#F7EEFC"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Field" Property="Opacity" Value=".6"/><Setter Property="Foreground" Value="#6A5E75"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="GridText" TargetType="TextBlock">
      <Setter Property="VerticalAlignment" Value="Center"/>
      <Setter Property="TextTrimming" Value="CharacterEllipsis"/>
    </Style>
    <Style TargetType="DataGrid">
      <Setter Property="Background" Value="White"/><Setter Property="BorderThickness" Value="0"/>
      <Setter Property="GridLinesVisibility" Value="Horizontal"/><Setter Property="HorizontalGridLinesBrush" Value="#EBEDE8"/>
      <Setter Property="RowHeight" Value="46"/><Setter Property="HeadersVisibility" Value="Column"/>
      <Setter Property="CanUserAddRows" Value="False"/><Setter Property="CanUserDeleteRows" Value="False"/>
      <Setter Property="AutoGenerateColumns" Value="False"/><Setter Property="SelectionMode" Value="Single"/>
      <Setter Property="SelectionUnit" Value="FullRow"/><Setter Property="CanUserResizeRows" Value="False"/>
    </Style>
    <Style TargetType="DataGridColumnHeader">
      <Setter Property="Background" Value="#F5EDF8"/><Setter Property="Foreground" Value="{StaticResource Ink}"/>
      <Setter Property="Padding" Value="9,0"/><Setter Property="Height" Value="36"/>
      <Setter Property="FontSize" Value="12"/><Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style TargetType="DataGridCell">
      <Setter Property="Padding" Value="9,0"/><Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="DataGridCell">
        <Border Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}">
          <ContentPresenter VerticalAlignment="Stretch"/>
        </Border>
      </ControlTemplate></Setter.Value></Setter>
      <Style.Triggers>
        <Trigger Property="IsSelected" Value="True"><Setter Property="Background" Value="#F1E7FD"/><Setter Property="Foreground" Value="{StaticResource Ink}"/></Trigger>
      </Style.Triggers>
    </Style>
    <DataTemplate x:Key="RiskTemplate">
      <Border HorizontalAlignment="Left" VerticalAlignment="Center" Padding="9,4" CornerRadius="12" ToolTip="{Binding Note}">
        <Border.Style><Style TargetType="Border">
          <Setter Property="Background" Value="#DFF2E8"/><Setter Property="TextElement.Foreground" Value="#185A43"/>
          <Style.Triggers>
            <DataTrigger Binding="{Binding Risk}" Value="Caution"><Setter Property="Background" Value="#FFF0D4"/><Setter Property="TextElement.Foreground" Value="#775014"/></DataTrigger>
            <DataTrigger Binding="{Binding Risk}" Value="Blocked"><Setter Property="Background" Value="#F7E3E2"/><Setter Property="TextElement.Foreground" Value="#8C3637"/></DataTrigger>
          </Style.Triggers>
        </Style></Border.Style>
        <TextBlock Text="{Binding RiskLabel}" FontSize="12" FontWeight="SemiBold"/>
      </Border>
    </DataTemplate>
  </Window.Resources>
  <Grid>
    <Grid.RowDefinitions><RowDefinition Height="66"/><RowDefinition Height="*"/><RowDefinition Height="36"/></Grid.RowDefinitions>
    <Border Background="White">
      <DockPanel Margin="28,0" LastChildFill="False">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <Border Background="#E6D3FD" CornerRadius="11" Width="34" Height="34">
            <Path Data="M 8,17 L 14,23 L 26,11" Stroke="{StaticResource Accent}" StrokeThickness="2.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          </Border>
          <TextBlock Text="SYSClean" FontSize="23" FontWeight="Bold" Margin="11,0,0,0" VerticalAlignment="Center"/>
        </StackPanel>
        <TextBlock x:Name="AdminBadge" DockPanel.Dock="Right" Foreground="{StaticResource Muted}" FontSize="12" VerticalAlignment="Center"/>
      </DockPanel>
    </Border>

    <TabControl Grid.Row="1" x:Name="MainTabs" Margin="28,13,28,10">
      <TabControl.Template><ControlTemplate TargetType="TabControl">
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <Border Background="#F2EAF3" BorderBrush="#E6D8E8" BorderThickness="1" CornerRadius="25" HorizontalAlignment="Left" Padding="5" Margin="0,0,0,15">
            <StackPanel Orientation="Horizontal" IsItemsHost="True" KeyboardNavigation.TabIndex="1"/>
          </Border>
          <ContentPresenter Grid.Row="1" ContentSource="SelectedContent" ClipToBounds="True"/>
        </Grid>
      </ControlTemplate></TabControl.Template>
      <TabItem x:Name="OverviewTab" Header="概览">
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <Border CornerRadius="27" Background="{StaticResource FeatureWash}" Padding="24,15" Margin="0,0,0,14" BorderBrush="#E7D5EE" BorderThickness="1">
            <Grid><Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="235"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Text="存储概览" Style="{StaticResource PageTitle}" Foreground="{StaticResource Ink}"/>
                <TextBlock x:Name="OverviewCaption" Text="查看磁盘余量、空间占用和清理结果。" Foreground="{StaticResource Muted}" Margin="1,4,0,13"/>
                <StackPanel Orientation="Horizontal">
                  <Button x:Name="OverviewClean" Content="查看系统盘清理" Margin="0,0,5,0"/>
                  <Button x:Name="OverviewRefresh" Content="更新磁盘状态" Style="{StaticResource SecondaryButton}"/>
                </StackPanel>
              </StackPanel>
              <Border Grid.Column="1" Background="#CAFFFDFC" BorderBrush="#F9F0F7" BorderThickness="1" CornerRadius="21" Padding="16,11" VerticalAlignment="Center">
                <StackPanel>
                  <TextBlock Text="固定磁盘可用空间" Foreground="{StaticResource Muted}"/>
                  <TextBlock x:Name="OverviewFreeSpace" Text="—" FontSize="32" FontWeight="Bold" Foreground="{StaticResource Accent}" Margin="0,2,0,2"/>
                  <ProgressBar x:Name="OverviewUsage" Height="6" Maximum="100" Background="#EADFF4" Foreground="#946CC6" BorderThickness="0"
                               Margin="0,5,0,6" ToolTip="可用空间占总容量的比例" AutomationProperties.Name="可用空间比例"/>
                  <TextBlock x:Name="OverviewCapacity" Text="正在读取磁盘" Foreground="{StaticResource Muted}"/>
                </StackPanel>
              </Border>
            </Grid>
          </Border>
          <Grid Grid.Row="1">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="260"/></Grid.ColumnDefinitions>
            <Border Background="{StaticResource Paper}" CornerRadius="22" Padding="16,11" Margin="0,0,12,0">
              <DockPanel>
                <TextBlock DockPanel.Dock="Top" Text="磁盘" FontSize="19" FontWeight="SemiBold" Margin="1,1,0,9"/>
                <Grid>
                  <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <ItemsControl x:Name="OverviewDriveList">
                      <ItemsControl.ItemTemplate><DataTemplate>
                        <Border Background="#FBF7FD" BorderBrush="#ECDDFA" BorderThickness="1" CornerRadius="15" Padding="12,7" Margin="0,0,0,6">
                          <Grid>
                            <Grid.ColumnDefinitions><ColumnDefinition Width="51"/><ColumnDefinition/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                            <Border Background="#EEE0FA" CornerRadius="10" Width="40" Height="39" HorizontalAlignment="Left" VerticalAlignment="Center">
                              <TextBlock Text="{Binding Letter}" Foreground="{StaticResource Accent}" FontSize="17" FontWeight="Bold"
                                         VerticalAlignment="Center" HorizontalAlignment="Center"/>
                            </Border>
                            <StackPanel Grid.Column="1" Margin="0,0,8,0">
                              <TextBlock Text="{Binding Label}" FontWeight="SemiBold" TextTrimming="CharacterEllipsis"/>
                              <Grid Height="5" Margin="0,4">
                                <Grid.ColumnDefinitions>
                                  <ColumnDefinition Width="{Binding UsedTrack}"/>
                                  <ColumnDefinition Width="{Binding FreeTrack}"/>
                                </Grid.ColumnDefinitions>
                                <Border Grid.ColumnSpan="2" Background="#EEE3F3" CornerRadius="2"/>
                                <Border Background="{Binding MeterBrush}" CornerRadius="2"/>
                              </Grid>
                              <TextBlock Text="{Binding Capacity}" FontSize="12" Foreground="{StaticResource Muted}" TextTrimming="CharacterEllipsis"/>
                            </StackPanel>
                            <Button Grid.Column="2" Content="分析" Tag="{Binding Root}" Style="{StaticResource CompactButton}"
                                    AutomationProperties.Name="{Binding ActionLabel}" VerticalAlignment="Center"/>
                          </Grid>
                        </Border>
                      </DataTemplate></ItemsControl.ItemTemplate>
                    </ItemsControl>
                  </ScrollViewer>
                  <TextBlock x:Name="OverviewEmpty" Text="没有检测到可读取的固定磁盘" HorizontalAlignment="Center" VerticalAlignment="Center"
                             Foreground="{StaticResource Muted}" Visibility="Collapsed" IsHitTestVisible="False"/>
                </Grid>
              </DockPanel>
            </Border>
            <Border Grid.Column="1" Background="#F4ECFA" CornerRadius="22" Padding="16,12">
              <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
                <TextBlock Text="最近清理" FontSize="19" FontWeight="SemiBold"/>
                <StackPanel Grid.Row="1" Margin="0,9,0,6">
                  <TextBlock x:Name="OverviewLastAmount" Text="—" FontSize="28" FontWeight="Bold" Foreground="{StaticResource Accent}"/>
                  <TextBlock x:Name="OverviewLastDetail" Text="清理结束后会在这里显示结果。" TextWrapping="Wrap"
                             Foreground="{StaticResource Muted}" Margin="1,3,0,0"/>
                </StackPanel>
                <Button Grid.Row="2" x:Name="OverviewHistory" Content="查看清理记录" HorizontalAlignment="Left" Margin="0" Style="{StaticResource SecondaryButton}"/>
              </Grid>
            </Border>
          </Grid>
        </Grid>
      </TabItem>
      <TabItem x:Name="SystemTab" Header="系统盘">
        <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <Border Background="{StaticResource FeatureWash}" CornerRadius="27" Padding="24,16" Margin="0,0,0,14" BorderThickness="1" BorderBrush="#E7D5EE">
            <Grid><Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="225"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center">
                <TextBlock x:Name="SystemTitle" Text="系统盘" FontSize="44" FontWeight="Bold" Foreground="{StaticResource Ink}"/>
                <TextBlock x:Name="SystemFree" Margin="2,2,0,0" Foreground="{StaticResource Muted}" Text="正在读取容量…"/>
              </StackPanel>
              <Viewbox Grid.Column="1" Height="108" Margin="5,0" IsHitTestVisible="False">
                <Canvas Width="250" Height="126">
                  <Ellipse Width="100" Height="100" Canvas.Left="72" Canvas.Top="12" Opacity=".66">
                    <Ellipse.Fill><RadialGradientBrush GradientOrigin=".31,.26">
                      <GradientStop Color="#FFF9EA" Offset=".05"/><GradientStop Color="#E5CCFC" Offset=".6"/><GradientStop Color="#9670DB" Offset="1"/>
                    </RadialGradientBrush></Ellipse.Fill>
                  </Ellipse>
                  <Path Data="M 42 75 C 30 44, 92 28, 150 30 C 217 31, 224 51, 202 71 C 182 93, 95 111, 52 87"
                        Stroke="{StaticResource OrbitStroke}" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
                  <Path Data="M 92 111 C 69 99, 80 67, 107 44 C 130 24, 170 8, 185 23 C 205 39, 177 79, 154 96 C 132 111, 113 118, 104 115"
                        Stroke="#9E6DBB" StrokeThickness="1.2" Opacity=".7"/>
                  <Ellipse Canvas.Left="46" Canvas.Top="79" Width="10" Height="10" Fill="#DC7899"/>
                  <Ellipse Canvas.Left="180" Canvas.Top="16" Width="11" Height="11" Fill="#825CC0"/>
                  <Path Data="M 213 82 L 213 101 M 204 91.5 L 222 91.5" Stroke="#7753AA" StrokeThickness="1.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
                  <Path Data="M 55 21 L 55 34 M 49 27.5 L 61 27.5" Stroke="#B76487" StrokeThickness="1.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
                </Canvas>
              </Viewbox>
              <Border Grid.Column="2" Background="#CCFFFDFC" BorderBrush="#F7EEF8" BorderThickness="1" CornerRadius="21" Padding="18,8" VerticalAlignment="Center">
                <StackPanel HorizontalAlignment="Right">
                  <TextBlock Text="可检查容量" Foreground="{StaticResource Muted}" HorizontalAlignment="Right"/>
                  <TextBlock x:Name="SystemSize" Text="—" FontSize="42" FontWeight="Bold" Foreground="{StaticResource Accent}" HorizontalAlignment="Right"/>
                </StackPanel>
              </Border>
            </Grid>
          </Border>
          <Border Grid.Row="1" Background="White" CornerRadius="19" Padding="10">
            <DataGrid x:Name="SystemGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Header="选择" Width="58"><DataGridTemplateColumn.CellTemplate><DataTemplate>
                <CheckBox HorizontalAlignment="Center" VerticalAlignment="Center" AutomationProperties.Name="{Binding Category}"
                          IsEnabled="{Binding CanClean}" IsChecked="{Binding Selected, Mode=TwoWay, UpdateSourceTrigger=PropertyChanged}"/>
              </DataTemplate></DataGridTemplateColumn.CellTemplate></DataGridTemplateColumn>
              <DataGridTextColumn Header="清理项目" Binding="{Binding Category}" Width="175" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
              <DataGridTemplateColumn Header="清理等级" Width="106" CellTemplate="{StaticResource RiskTemplate}"/>
              <DataGridTextColumn Header="大小" Binding="{Binding SizeText}" Width="86" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
              <DataGridTextColumn Header="位置或说明" Binding="{Binding LocationDetail}" Width="*" MinWidth="255" IsReadOnly="True">
                <DataGridTextColumn.ElementStyle><Style TargetType="TextBlock" BasedOn="{StaticResource GridText}"><Setter Property="ToolTip" Value="{Binding Path}"/><Setter Property="Foreground" Value="{StaticResource Muted}"/></Style></DataGridTextColumn.ElementStyle>
              </DataGridTextColumn>
            </DataGrid.Columns>
            </DataGrid>
          </Border>
          <DockPanel Grid.Row="2" Margin="0,12,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
              <Button x:Name="PreviewSystemButton" Content="项目预览" IsEnabled="False" Style="{StaticResource SecondaryButton}"/>
              <Button x:Name="SafeSystemButton" Content="仅选安全项" IsEnabled="False" Style="{StaticResource SecondaryButton}"/>
              <Button x:Name="ScanSystemButton" Content="重新扫描" Style="{StaticResource SecondaryButton}"/>
              <Button x:Name="CleanSystemButton" Content="清理所选项"/>
            </StackPanel>
            <TextBlock x:Name="SystemSelection" Foreground="{StaticResource Muted}" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"
                       Margin="0,0,5,0" ToolTip="{Binding Text, RelativeSource={RelativeSource Self}}"/>
          </DockPanel>
        </Grid>
      </TabItem>

      <TabItem x:Name="OtherTab" Header="其他磁盘">
        <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <Grid Margin="0,0,0,5">
            <TextBlock Text="其他磁盘" Style="{StaticResource PageTitle}"/>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
              <TextBlock Text="可检查容量" Foreground="{StaticResource Muted}" VerticalAlignment="Center" Margin="0,0,10,0"/>
              <TextBlock x:Name="OtherSize" Text="—" FontSize="28" FontWeight="SemiBold"/>
            </StackPanel>
          </Grid>
          <ListBox Grid.Row="1" x:Name="DriveCombo" Background="Transparent" BorderThickness="0" SelectedValuePath="Root"
                   ScrollViewer.HorizontalScrollBarVisibility="Auto" ScrollViewer.VerticalScrollBarVisibility="Disabled" MaxHeight="112" Margin="0,0,0,8">
            <ListBox.ItemsPanel><ItemsPanelTemplate><StackPanel Orientation="Horizontal"/></ItemsPanelTemplate></ListBox.ItemsPanel>
            <ListBox.ItemContainerStyle><Style TargetType="ListBoxItem">
              <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ListBoxItem">
                <Border x:Name="Card" BorderBrush="Transparent" BorderThickness="2" Background="White" CornerRadius="16" Padding="12,7" Margin="0,3,8,3">
                  <ContentPresenter/>
                </Border>
                <ControlTemplate.Triggers>
                  <Trigger Property="IsSelected" Value="True"><Setter TargetName="Card" Property="BorderBrush" Value="#9370BB"/><Setter TargetName="Card" Property="Background" Value="#F1E5F9"/></Trigger>
                  <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Card" Property="Background" Value="#F7EDF9"/></Trigger>
                  <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Card" Property="BorderBrush" Value="#573394"/></Trigger>
                </ControlTemplate.Triggers>
              </ControlTemplate></Setter.Value></Setter>
            </Style></ListBox.ItemContainerStyle>
            <ListBox.ItemTemplate><DataTemplate>
              <StackPanel Width="155">
                <TextBlock Text="{Binding Display}" FontWeight="SemiBold" FontSize="15" TextTrimming="CharacterEllipsis"/>
                <TextBlock Text="{Binding FreeLabel}" Foreground="{StaticResource Muted}" FontSize="12" Margin="0,1,0,5"/>
                <ProgressBar Height="5" Value="{Binding UsedPercent, Mode=OneWay}" Maximum="100" Background="#E9D9EE" Foreground="#986BC7" BorderThickness="0"/>
              </StackPanel>
            </DataTemplate></ListBox.ItemTemplate>
          </ListBox>
          <Border Grid.Row="2" Background="White" CornerRadius="19" Padding="10">
            <DataGrid x:Name="OtherGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Header="选择" Width="58"><DataGridTemplateColumn.CellTemplate><DataTemplate>
                <CheckBox HorizontalAlignment="Center" VerticalAlignment="Center" AutomationProperties.Name="{Binding Category}"
                          IsEnabled="{Binding CanClean}" IsChecked="{Binding Selected, Mode=TwoWay, UpdateSourceTrigger=PropertyChanged}"/>
              </DataTemplate></DataGridTemplateColumn.CellTemplate></DataGridTemplateColumn>
              <DataGridTextColumn Header="清理项目" Binding="{Binding Category}" Width="175" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
              <DataGridTemplateColumn Header="清理等级" Width="106" CellTemplate="{StaticResource RiskTemplate}"/>
              <DataGridTextColumn Header="大小" Binding="{Binding SizeText}" Width="86" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
              <DataGridTextColumn Header="位置或说明" Binding="{Binding LocationDetail}" Width="*" MinWidth="255" IsReadOnly="True">
                <DataGridTextColumn.ElementStyle><Style TargetType="TextBlock" BasedOn="{StaticResource GridText}"><Setter Property="ToolTip" Value="{Binding Path}"/><Setter Property="Foreground" Value="{StaticResource Muted}"/></Style></DataGridTextColumn.ElementStyle>
              </DataGridTextColumn>
            </DataGrid.Columns>
            </DataGrid>
          </Border>
          <DockPanel Grid.Row="3" Margin="0,12,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
              <Button x:Name="PreviewOtherButton" Content="项目预览" IsEnabled="False" Style="{StaticResource SecondaryButton}"/>
              <Button x:Name="SafeOtherButton" Content="仅选安全项" IsEnabled="False" Style="{StaticResource SecondaryButton}"/>
              <Button x:Name="ScanOtherButton" Content="扫描所选磁盘" Style="{StaticResource SecondaryButton}"/>
              <Button x:Name="CleanOtherButton" Content="清理所选项"/>
            </StackPanel>
            <TextBlock x:Name="OtherSelection" Foreground="{StaticResource Muted}" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"
                       Margin="0,0,5,0" ToolTip="{Binding Text, RelativeSource={RelativeSource Self}}"/>
          </DockPanel>
        </Grid>
      </TabItem>

      <TabItem x:Name="AppsTab" Header="软件管理">
        <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <Grid Margin="0,0,0,13">
            <StackPanel>
              <TextBlock Text="已安装软件" Style="{StaticResource PageTitle}"/>
              <TextBlock x:Name="AppCount" Text="正在准备软件列表…" Foreground="{StaticResource Muted}" Margin="2,2,0,0"/>
            </StackPanel>
            <StackPanel HorizontalAlignment="Right" VerticalAlignment="Center">
              <TextBlock Text="搜索名称或发布者" Foreground="{StaticResource Muted}" FontSize="12" Margin="3,0,0,3"/>
              <StackPanel Orientation="Horizontal">
                <Border Width="221" Height="38" Style="{StaticResource SearchShell}">
                  <TextBox x:Name="AppSearchBox" BorderThickness="0" Background="Transparent"
                           Foreground="{StaticResource Ink}" CaretBrush="{StaticResource Ink}" FontSize="15"
                           Padding="0" VerticalContentAlignment="Center"
                           AutomationProperties.Name="搜索名称或发布者"/>
                </Border>
                <Button x:Name="ClearAppSearchButton" Content="清空" IsEnabled="False" Style="{StaticResource CompactButton}"/>
              </StackPanel>
            </StackPanel>
          </Grid>
          <Grid Grid.Row="1"><Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="220"/></Grid.ColumnDefinitions>
            <Border Background="White" CornerRadius="19" Padding="10" Margin="0,0,12,0">
              <Grid>
                <DataGrid x:Name="AppsGrid" IsReadOnly="True">
                <DataGrid.Columns>
                  <DataGridTextColumn Header="软件名称" Binding="{Binding Name}" Width="2*" MinWidth="170" ElementStyle="{StaticResource GridText}"/>
                  <DataGridTextColumn Header="发布者" Binding="{Binding Publisher}" Width="1.3*" MinWidth="125" ElementStyle="{StaticResource GridText}"/>
                  <DataGridTextColumn Header="版本" Binding="{Binding Version}" Width="105" ElementStyle="{StaticResource GridText}"/>
                  <DataGridTextColumn Header="大小" Binding="{Binding SizeText}" Width="80" ElementStyle="{StaticResource GridText}"/>
                </DataGrid.Columns>
                </DataGrid>
                <TextBlock x:Name="AppEmpty" Text="没有符合搜索条件的软件" HorizontalAlignment="Center" VerticalAlignment="Center"
                           Foreground="{StaticResource Muted}" Visibility="Collapsed" IsHitTestVisible="False"/>
              </Grid>
            </Border>
            <Border Grid.Column="1" Background="{StaticResource FeatureWash}" CornerRadius="22" Padding="17">
              <StackPanel x:Name="AppDetail">
                <TextBlock Text="软件详情" FontWeight="SemiBold" Foreground="{StaticResource Muted}"/>
                <Border Width="46" Height="46" CornerRadius="15" Background="#B3FFFDFC" HorizontalAlignment="Left" Margin="0,15,0,4" IsHitTestVisible="False">
                  <Path Data="M12 12 H21 V21 H12 Z M25 12 H34 V21 H25 Z M12 25 H21 V34 H12 Z M25 25 H34 V34 H25 Z"
                        Stroke="{StaticResource Accent}" StrokeThickness="1.8" StrokeLineJoin="Round" Fill="#E8D6F9"/>
                </Border>
                <TextBlock Text="{Binding SelectedItem.Name, ElementName=AppsGrid, TargetNullValue='请选择软件', FallbackValue='请选择软件'}" TextWrapping="Wrap" FontSize="22" FontWeight="SemiBold" Margin="0,8,0,6"/>
                <TextBlock Text="{Binding SelectedItem.Publisher, ElementName=AppsGrid}" TextWrapping="Wrap"/>
                <TextBlock Text="{Binding SelectedItem.Scope, ElementName=AppsGrid}" Foreground="{StaticResource Muted}" Margin="0,5,0,0"/>
                <TextBlock Text="{Binding SelectedItem.Architecture, ElementName=AppsGrid}" Foreground="{StaticResource Muted}"/>
                <TextBlock Text="{Binding SelectedItem.InstallLocation, ElementName=AppsGrid}" ToolTip="{Binding SelectedItem.InstallLocation, ElementName=AppsGrid}"
                           TextTrimming="CharacterEllipsis" Foreground="{StaticResource Muted}" FontSize="12" Margin="0,6,0,0"/>
                <TextBlock x:Name="AppActionHint" Foreground="{StaticResource Muted}" FontSize="12" TextWrapping="Wrap" Margin="0,9,0,0"/>
              </StackPanel>
            </Border>
          </Grid>
          <StackPanel Grid.Row="2" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,12,0,0">
            <Button x:Name="RefreshAppsButton" Content="刷新列表" Style="{StaticResource SecondaryButton}"/>
            <Button x:Name="LeftoversButton" Content="扫描卸载残留" Style="{StaticResource SecondaryButton}"/>
            <Button x:Name="UninstallButton" Content="卸载所选软件" Style="{StaticResource DangerButton}" IsEnabled="False"/>
          </StackPanel>
        </Grid>
      </TabItem>
      <TabItem x:Name="UsageTab" Header="空间分析">
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <Border Background="{StaticResource FeatureWash}" CornerRadius="24" Padding="20,13" Margin="0,0,0,11">
            <Grid><Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel>
                <TextBlock Text="磁盘空间分析" Style="{StaticResource PageTitle}"/>
                <TextBlock x:Name="UsageSummary" Text="选择磁盘，查看文件和文件夹占用。" Foreground="{StaticResource Muted}" Margin="1,3,0,0"/>
                <TextBlock x:Name="UsageProgressPath" Visibility="Collapsed" Foreground="{StaticResource Muted}" Margin="1,3,0,0" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center" Margin="12,0,0,0">
                <ComboBox x:Name="UsageDrive" Width="120" Height="34" DisplayMemberPath="Display" SelectedValuePath="Root" AutomationProperties.Name="要分析的磁盘"/>
                <Button x:Name="UsageScanButton" Content="分析此处"/>
              </StackPanel>
            </Grid>
          </Border>
          <DockPanel Grid.Row="1" Margin="0,0,0,9">
            <Button DockPanel.Dock="Left" x:Name="UsageUpButton" Content="上一级" IsEnabled="False" Style="{StaticResource SecondaryButton}" Margin="0,0,8,0"/>
            <Button DockPanel.Dock="Left" x:Name="UsageRootButton" Content="盘根目录" IsEnabled="False" Style="{StaticResource SecondaryButton}" Margin="0,0,8,0"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="8,0,0,0">
              <ComboBox x:Name="UsageMode" Width="101" Height="32" SelectedIndex="0" Margin="0,0,8,0" AutomationProperties.Name="分析结果视图">
                <ComboBoxItem Content="目录概览"/>
                <ComboBoxItem Content="大文件"/>
                <ComboBoxItem Content="空间地图"/>
              </ComboBox>
              <Border Width="160" Height="36" Style="{StaticResource SearchShell}">
                <Grid>
                  <TextBox x:Name="UsageFilter" BorderThickness="0" Background="Transparent" Foreground="{StaticResource Ink}"
                           CaretBrush="{StaticResource Ink}" VerticalContentAlignment="Center" AutomationProperties.Name="筛选分析结果"/>
                  <TextBlock Text="筛选分析结果"><TextBlock.Style><Style TargetType="TextBlock" BasedOn="{StaticResource SearchHint}">
                    <Style.Triggers><DataTrigger Binding="{Binding Text, ElementName=UsageFilter}" Value=""><Setter Property="Visibility" Value="Visible"/></DataTrigger></Style.Triggers>
                  </Style></TextBlock.Style></TextBlock>
                </Grid>
              </Border>
              <ComboBox x:Name="UsageKind" Width="93" Height="32" SelectedIndex="0" Margin="8,0,0,0" AutomationProperties.Name="按项目类型筛选">
                <ComboBoxItem Content="全部类型"/>
                <ComboBoxItem Content="文件夹"/>
                <ComboBoxItem Content="文件"/>
              </ComboBox>
            </StackPanel>
            <TextBox x:Name="UsagePath" IsReadOnly="True" BorderThickness="0" Background="Transparent" Foreground="{StaticResource Ink}"
                     Padding="5,0" VerticalContentAlignment="Center" ToolTip="{Binding Text, RelativeSource={RelativeSource Self}}" AutomationProperties.Name="当前分析路径"/>
          </DockPanel>
          <Border Grid.Row="2" CornerRadius="19" Background="White" Padding="8">
            <Grid>
              <DataGrid x:Name="UsageGrid" IsReadOnly="True">
              <DataGrid.Columns>
                <DataGridTextColumn Header="名称" Binding="{Binding Name}" Width="2*" MinWidth="145" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="类型" Binding="{Binding Kind}" Width="105" MinWidth="105" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="大小" Binding="{Binding SizeText}" SortMemberPath="Bytes" Width="96" MinWidth="96" ElementStyle="{StaticResource GridText}"/>
                <DataGridTemplateColumn Header="占已统计空间" Width="128" MinWidth="128" SortMemberPath="Share">
                  <DataGridTemplateColumn.CellTemplate><DataTemplate>
                    <Grid VerticalAlignment="Center">
                      <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="55"/></Grid.ColumnDefinitions>
                      <ProgressBar Height="5" Value="{Binding Share, Mode=OneWay}" Maximum="100" Background="#F0E6F5" Foreground="#9367BE" BorderThickness="0"/>
                      <TextBlock Grid.Column="1" Text="{Binding ShareText}" Margin="6,0,0,0" VerticalAlignment="Center"/>
                    </Grid>
                  </DataTemplate></DataGridTemplateColumn.CellTemplate>
                </DataGridTemplateColumn>
                <DataGridTextColumn Header="文件数" Binding="{Binding Files}" Width="67" MinWidth="67" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="位置或说明" Binding="{Binding ScanNote}" Width="*" MinWidth="158">
                  <DataGridTextColumn.ElementStyle><Style TargetType="TextBlock" BasedOn="{StaticResource GridText}">
                    <Setter Property="ToolTip" Value="{Binding Path}"/>
                  </Style></DataGridTextColumn.ElementStyle>
                </DataGridTextColumn>
              </DataGrid.Columns>
              </DataGrid>
              <Canvas x:Name="UsageMap" Background="#F8F4FA" ClipToBounds="True" Visibility="Collapsed"
                      AutomationProperties.Name="磁盘空间地图"/>
              <TextBlock x:Name="UsageEmpty" Text="点击「分析此处」开始" HorizontalAlignment="Center" VerticalAlignment="Center"
                         Foreground="{StaticResource Muted}" IsHitTestVisible="False"/>
            </Grid>
          </Border>
          <DockPanel Grid.Row="3" Margin="0,11,0,0">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
              <Button x:Name="UsageExplorerButton" Content="在资源管理器中定位" IsEnabled="False" Style="{StaticResource SecondaryButton}"/>
              <Button x:Name="UsageEnterButton" Content="进入文件夹" IsEnabled="False" Style="{StaticResource SecondaryButton}"/>
            </StackPanel>
            <TextBlock x:Name="UsageVisible" Text="按文件逻辑大小统计" Foreground="{StaticResource Muted}" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
          </DockPanel>
        </Grid>
      </TabItem>

      <TabItem x:Name="HistoryTab" Header="清理记录">
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <DockPanel Margin="0,0,0,12" LastChildFill="False">
            <StackPanel>
              <TextBlock Text="清理记录" Style="{StaticResource PageTitle}"/>
              <TextBlock x:Name="HistorySummary" Text="清理结束后会自动保存记录。" Foreground="{StaticResource Muted}" Margin="1,3,0,0"/>
            </StackPanel>
            <Button DockPanel.Dock="Right" x:Name="HistoryRefreshButton" Content="刷新记录" VerticalAlignment="Center" Style="{StaticResource SecondaryButton}"/>
          </DockPanel>
          <DockPanel Grid.Row="1" Margin="0,0,0,9" LastChildFill="False">
            <Border Width="235" Height="36" Style="{StaticResource SearchShell}">
              <Grid>
                <TextBox x:Name="HistoryFilter" BorderThickness="0" Background="Transparent" Foreground="{StaticResource Ink}"
                         CaretBrush="{StaticResource Ink}" VerticalContentAlignment="Center" AutomationProperties.Name="搜索操作名称或处理路径"/>
                <TextBlock Text="搜索操作或处理路径"><TextBlock.Style><Style TargetType="TextBlock" BasedOn="{StaticResource SearchHint}">
                  <Style.Triggers><DataTrigger Binding="{Binding Text, ElementName=HistoryFilter}" Value=""><Setter Property="Visibility" Value="Visible"/></DataTrigger></Style.Triggers>
                </Style></TextBlock.Style></TextBlock>
              </Grid>
            </Border>
            <ComboBox x:Name="HistoryState" Width="120" Height="32" SelectedIndex="0" Margin="8,0,0,0" AutomationProperties.Name="筛选清理结果">
              <ComboBoxItem Content="全部结果"/>
              <ComboBoxItem Content="无跳过或失败"/>
              <ComboBoxItem Content="有跳过或失败"/>
            </ComboBox>
          </DockPanel>
          <Border Grid.Row="2" CornerRadius="19" Background="White" Padding="8" Margin="0,0,0,10">
            <Grid>
              <DataGrid x:Name="HistoryGrid" IsReadOnly="True">
              <DataGrid.Columns>
                <DataGridTextColumn Header="完成时间" Binding="{Binding Time}" Width="172" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="操作" Binding="{Binding Operation}" Width="*" MinWidth="160" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="释放量" Binding="{Binding SizeText}" SortMemberPath="Bytes" Width="115" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="处理项目" Binding="{Binding Count}" Width="94" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="跳过或失败" Binding="{Binding Failures}" Width="105" ElementStyle="{StaticResource GridText}"/>
              </DataGrid.Columns>
              </DataGrid>
              <TextBlock x:Name="HistoryEmpty" Text="暂无记录" HorizontalAlignment="Center" VerticalAlignment="Center"
                         Foreground="{StaticResource Muted}" IsHitTestVisible="False"/>
            </Grid>
          </Border>
          <Border Grid.Row="3" CornerRadius="19" Background="#F3EAF8" Padding="16">
            <DockPanel>
              <TextBlock DockPanel.Dock="Top" FontSize="16" FontWeight="SemiBold" Text="本次处理明细" Margin="0,0,0,7"/>
              <TextBox x:Name="HistoryDetails" Background="Transparent" BorderThickness="0" IsReadOnly="True" TextWrapping="Wrap"
                       VerticalScrollBarVisibility="Auto" Foreground="{StaticResource Ink}" AutomationProperties.Name="清理记录明细"/>
            </DockPanel>
          </Border>
        </Grid>
      </TabItem>
    </TabControl>

    <Border Grid.Row="2" Background="#F5EDF4" BorderBrush="#E7D9E9" BorderThickness="0,1,0,0">
      <Grid>
        <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <ProgressBar Grid.ColumnSpan="3" x:Name="WorkProgress" Height="3" VerticalAlignment="Top" Background="#F5EDF4" Foreground="#8B55C0" BorderThickness="0" Visibility="Collapsed"/>
        <TextBlock x:Name="StatusText" Text="就绪" Foreground="{StaticResource Muted}" Margin="28,0" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        <TextBlock Grid.Column="1" x:Name="AnalysisActivity" Visibility="Collapsed" Foreground="{StaticResource Accent}"
                   FontSize="12" VerticalAlignment="Center" Margin="0,0,8,0"/>
        <Button Grid.Column="2" x:Name="CancelScanButton" Content="取消分析" Visibility="Collapsed" HorizontalAlignment="Right" VerticalAlignment="Center"
                Margin="0,0,28,0" Style="{StaticResource CompactButton}"/>
      </Grid>
    </Border>
  </Grid>
</Window>
'@

$transitionDuration = if ([Windows.SystemParameters]::ClientAreaAnimation) { '0:0:0.12' } else { '0:0:0' }
$reader = [System.Xml.XmlNodeReader]::new([xml]$xaml.Replace('__BUTTON_TRANSITION__', $transitionDuration))
$window = [Windows.Markup.XamlReader]::Load($reader)

function Find-Control([string]$Name) { $window.FindName($Name) }
$systemGrid = Find-Control 'SystemGrid'
$otherGrid = Find-Control 'OtherGrid'
$appsGrid = Find-Control 'AppsGrid'
$driveCombo = Find-Control 'DriveCombo'
$searchBox = Find-Control 'AppSearchBox'
$statusText = Find-Control 'StatusText'
$uninstallButton = Find-Control 'UninstallButton'
$leftoversButton = Find-Control 'LeftoversButton'
$mainTabs = Find-Control 'MainTabs'
$workProgress = Find-Control 'WorkProgress'
$usageDrive = Find-Control 'UsageDrive'
$usageGrid = Find-Control 'UsageGrid'
$usagePath = Find-Control 'UsagePath'
$usageFilter = Find-Control 'UsageFilter'
$usageKind = Find-Control 'UsageKind'
$usageMode = Find-Control 'UsageMode'
$usageMap = Find-Control 'UsageMap'
$historyGrid = Find-Control 'HistoryGrid'
$historyDetails = Find-Control 'HistoryDetails'
$historyFilter = Find-Control 'HistoryFilter'
$historyState = Find-Control 'HistoryState'
$cancelScanButton = Find-Control 'CancelScanButton'

$script:SystemTargets = @()
$script:OtherTargets = @()
$script:AllApps = @()
$script:PendingUninstall = $null
$script:LastUninstalled = $null
$leftoversButton.IsEnabled = $false
$uninstallTimer = [Windows.Threading.DispatcherTimer]::new()
$uninstallTimer.Interval = [TimeSpan]::FromSeconds(1)
$script:UpdatingDriveChoices = $false
$script:UiWorkActive = $false
$script:AnalysisJob = $null
$script:CloseAfterAnalysis = $false
$script:UsageRevision = 0L
$script:SelectedUsageTile = $null
$analysisTimer = [Windows.Threading.DispatcherTimer]::new()
$analysisTimer.Interval = [TimeSpan]::FromMilliseconds(160)
$mapResizeTimer = [Windows.Threading.DispatcherTimer]::new()
$mapResizeTimer.Interval = [TimeSpan]::FromMilliseconds(90)
$script:AnalysisPath = ''
$script:UsageCache = @{}
$script:UsageSnapshot = $null
$script:HistoryRecords = @()
$script:LoadedSections = [Collections.Generic.HashSet[string]]::new()
$tabLoadTimer = [Windows.Threading.DispatcherTimer]::new()
$tabLoadTimer.Interval = [TimeSpan]::FromMilliseconds(175)

function Show-Transition($Element, [double]$FromOpacity = 0.8, [double]$Offset = 6, [int]$Milliseconds = 180) {
    if ($null -eq $Element -or $SmokeTest -or -not [Windows.SystemParameters]::ClientAreaAnimation) { return }
    $duration = [Windows.Duration]::new([TimeSpan]::FromMilliseconds($Milliseconds))
    $fade = [Windows.Media.Animation.DoubleAnimation]::new($FromOpacity, 1, $duration)
    $fade.FillBehavior = 'Stop'
    $fade.EasingFunction = [Windows.Media.Animation.CubicEase]::new()
    $fade.EasingFunction.EasingMode = 'EaseOut'
    $Element.BeginAnimation([Windows.UIElement]::OpacityProperty, $fade)
    if ($Offset -ne 0) {
        $shift = [Windows.Media.TranslateTransform]::new()
        $Element.RenderTransform = $shift
        $slide = [Windows.Media.Animation.DoubleAnimation]::new($Offset, 0, $duration)
        $slide.FillBehavior = 'Stop'
        $slide.EasingFunction = $fade.EasingFunction
        $shift.BeginAnimation([Windows.Media.TranslateTransform]::YProperty, $slide)
    }
}

function New-UiWorkEngine([scriptblock]$Work, [object[]]$Arguments) {
    $engine = [PowerShell]::Create()
    try {
        $null = $engine.AddScript({
            param($coreText, $corePath, $workText, $workArguments)
            $ErrorActionPreference = 'Stop'
            if ($coreText) {
                New-Module -Name 'SYSClean.Core' -ScriptBlock ([scriptblock]::Create($coreText)) | Import-Module -Force
            } else {
                Import-Module $corePath -Force
            }
            & ([scriptblock]::Create($workText)) @workArguments
        }.ToString()).AddArgument($EmbeddedCore).AddArgument($(if (-not $EmbeddedCore) {
            Join-Path $PSScriptRoot 'src\SYSClean.Core.psm1'
        })).AddArgument($Work.ToString()).AddArgument($Arguments)
        return $engine
    } catch { $engine.Dispose(); throw }
}

function Invoke-UiWork([scriptblock]$Work, [object[]]$Arguments = @(), $Dialog = $null) {
    if ($SmokeTest -and -not $EmbeddedCore) { return (& $Work @Arguments) }
    if ($script:UiWorkActive) { throw '请等待当前操作完成。' }
    $engine = New-UiWorkEngine $Work $Arguments
    $completionTimer = [Windows.Threading.DispatcherTimer]::new()
    $tabState = $mainTabs.IsEnabled
    $dialogState = if ($null -ne $Dialog) { $Dialog.IsEnabled }
    $script:UiWorkActive = $true
    try {
        $mainTabs.IsEnabled = $false
        if ($null -ne $Dialog) { $Dialog.IsEnabled = $false }
        if ([Windows.SystemParameters]::ClientAreaAnimation) {
            $workProgress.Visibility = 'Visible'
            $workProgress.IsIndeterminate = $true
        }
        $operation = $engine.BeginInvoke()
        $frame = [Windows.Threading.DispatcherFrame]::new()
        $completionTimer.Interval = [TimeSpan]::FromMilliseconds(35)
        $completionTimer.Add_Tick({
            if ($operation.IsCompleted) { $frame.Continue = $false }
        })
        $completionTimer.Start()
        [Windows.Threading.Dispatcher]::PushFrame($frame)
        $engine.EndInvoke($operation)
    } finally {
        $completionTimer.Stop()
        $engine.Dispose()
        $workProgress.IsIndeterminate = $false
        $workProgress.Visibility = 'Collapsed'
        if ($null -ne $Dialog) { $Dialog.IsEnabled = $dialogState }
        $mainTabs.IsEnabled = $tabState
        $script:UiWorkActive = $false
    }
}

function Set-Status([string]$Message) {
    if ($statusText.Text -eq $Message) { return }
    $statusText.Text = $Message
    Show-Transition $statusText 0.65 3 160
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Set-GridItems($Grid, [object[]]$Items) {
    $Grid.ItemsSource = $null
    $Grid.ItemsSource = [System.Collections.ObjectModel.ObservableCollection[object]]::new([object[]]$Items)
    Show-Transition $Grid 0.85 4 155
}

function Update-CleanupSummary($Grid) {
    $items = @($Grid.Items | Where-Object CanClean)
    $chosen = @($items | Where-Object Selected)
    $allBytes = if ($items.Count -gt 0) { [long]($items | Measure-Object Bytes -Sum).Sum } else { 0L }
    $chosenBytes = if ($chosen.Count -gt 0) { [long]($chosen | Measure-Object Bytes -Sum).Sum } else { 0L }
    $prefix = if ($Grid -eq $systemGrid) { 'System' } else { 'Other' }
    $sizeControl = Find-Control ($prefix + 'Size')
    $selectionControl = Find-Control ($prefix + 'Selection')
    $sizeText = if ($Grid.Items.Count -gt 0) { ConvertTo-SizeText $allBytes } else { '—' }
    $selectionText = if ($Grid.Items.Count -gt 0) {
        $cautionCount = @($chosen | Where-Object Risk -EQ 'Caution').Count
        $blockedCount = $Grid.Items.Count - $items.Count
        $text = "已选 $($chosen.Count) 项 · $(ConvertTo-SizeText $chosenBytes)"
        if ($cautionCount -gt 0) { $text += " · 含 $cautionCount 个谨慎项" }
        if ($blockedCount -gt 0) { $text += " · $blockedCount 项受保护或不可访问" }
        $text
    } elseif ($Grid -eq $otherGrid -and $null -ne $driveCombo.SelectedValue) {
        '扫描当前磁盘以查看清理项目'
    } elseif ($Grid -eq $otherGrid) { '未检测到其他固定磁盘' } else { '等待扫描' }
    if ($sizeControl.Text -ne $sizeText) {
        $sizeControl.Text = $sizeText
        Show-Transition $sizeControl 0.72 5
    }
    if ($selectionControl.Text -ne $selectionText) {
        $selectionControl.Text = $selectionText
        Show-Transition $selectionControl 0.75 2 135
    }
    (Find-Control ('Clean' + $prefix + 'Button')).IsEnabled = $chosen.Count -gt 0
    (Find-Control ('Safe' + $prefix + 'Button')).IsEnabled = @($items | Where-Object Risk -EQ 'Safe').Count -gt 0
    (Find-Control ('Preview' + $prefix + 'Button')).IsEnabled = $null -ne $Grid.SelectedItem
}

function Select-SafeCleanupItems($Grid) {
    $previous = $Grid.SelectedItem
    $items = @($Grid.Items)
    foreach ($item in $items) { $item.Selected = $item.CanClean -and $item.Risk -eq 'Safe' }
    Set-GridItems $Grid $items
    $Grid.SelectedItem = $previous
    Update-CleanupSummary $Grid
}

function Show-CleanupPreview($Grid) {
    $target = $Grid.SelectedItem
    if ($null -eq $target) { return }
    Set-Status "正在读取 $($target.Category) 的项目预览…"
    try {
        $preview = Invoke-UiWork { param($item) Get-SCCleanupPreview -Target $item } @($target)
    } catch {
        Set-Status "无法预览：$($_.Exception.Message)"
        return
    }
    $dialog = [Windows.Window]::new()
    $dialog.Owner = $window
    $dialog.Title = "项目预览 · $($target.Category)"
    $dialog.WindowStartupLocation = 'CenterOwner'
    $dialog.ShowInTaskbar = $false
    $dialog.Width = 690; $dialog.Height = 470; $dialog.MinWidth = 480; $dialog.MinHeight = 320
    $dialog.FontFamily = $window.FontFamily; $dialog.FontSize = 14
    $dialog.Background = '#FBF8F6'; $dialog.Foreground = $window.Resources['Ink']
    $panel = [Windows.Controls.DockPanel]::new()
    $panel.Margin = '20'; $dialog.Content = $panel

    $intro = [Windows.Controls.StackPanel]::new()
    [Windows.Controls.DockPanel]::SetDock($intro, 'Top')
    $null = $panel.Children.Add($intro)
    $heading = [Windows.Controls.TextBlock]::new()
    $heading.Text = "$($target.Category) · $($target.RiskLabel)"
    $heading.FontSize = 24; $heading.FontWeight = 'SemiBold'
    $null = $intro.Children.Add($heading)
    $description = [Windows.Controls.TextBlock]::new()
    $description.Text = $preview.Description
    $description.TextWrapping = 'Wrap'; $description.Margin = '0,5,0,10'
    $description.Foreground = $window.Resources['Muted']
    $null = $intro.Children.Add($description)

    $close = [Windows.Controls.Button]::new()
    $close.Content = '关闭预览'; $close.IsCancel = $true; $close.Margin = '0,12,0,0'
    $close.HorizontalAlignment = 'Right'; $close.Style = $window.Resources['SecondaryButton']
    [Windows.Controls.DockPanel]::SetDock($close, 'Bottom')
    $null = $panel.Children.Add($close)

    $files = [Windows.Controls.TextBox]::new()
    $fileLines = @($preview.Items | ForEach-Object { "$($_.SizeText) · $($_.Modified)`n$($_.Path)" })
    $files.Text = '项目位置：' + $target.Path
    if ($fileLines.Count -gt 0) { $files.Text += "`n`n" + ($fileLines -join "`n`n") }
    $files.IsReadOnly = $true; $files.TextWrapping = 'Wrap'; $files.Padding = '12'
    $files.VerticalScrollBarVisibility = 'Auto'
    $files.Background = 'White'; $files.Foreground = $window.Resources['Ink']
    $files.BorderBrush = '#E5D5E9'
    $null = $panel.Children.Add($files)
    $dialog.Add_ContentRendered({ Show-Transition $panel 0.8 0 180 })
    Set-Status '预览已生成，未执行清理'
    $dialog.ShowDialog() | Out-Null
}

function Scan-SystemDrive([switch]$Rethrow) {
    try {
        Set-Status '正在扫描系统盘…'
        $script:SystemTargets = @(Invoke-UiWork { param($root) Get-SCCleanupTargets -DriveRoot $root } @($env:SystemDrive))
        Set-GridItems $systemGrid $script:SystemTargets
        Update-CleanupSummary $systemGrid
        $null = $script:LoadedSections.Add('SystemTab')
        $total = ($script:SystemTargets | Measure-Object Bytes -Sum).Sum
        if ($null -eq $total) { $total = 0 }
        Set-Status "系统盘扫描完成：找到 $(ConvertTo-SizeText $total) 可检查内容"
    } catch { if ($Rethrow) { throw }; [System.Windows.MessageBox]::Show($_.Exception.Message, '扫描失败', 'OK', 'Error') | Out-Null; Set-Status '扫描失败' }
}

function Scan-OtherDrive([switch]$Rethrow) {
    if ($null -eq $driveCombo.SelectedValue) { return }
    try {
        Set-Status "正在扫描 $($driveCombo.SelectedValue)…"
        $script:OtherTargets = @(Invoke-UiWork { param($root) Get-SCCleanupTargets -DriveRoot $root } @([string]$driveCombo.SelectedValue))
        Set-GridItems $otherGrid $script:OtherTargets
        Update-CleanupSummary $otherGrid
        $total = ($script:OtherTargets | Measure-Object Bytes -Sum).Sum
        if ($null -eq $total) { $total = 0 }
        Set-Status "磁盘扫描完成：找到 $(ConvertTo-SizeText $total) 可检查内容"
    } catch { if ($Rethrow) { throw }; [System.Windows.MessageBox]::Show($_.Exception.Message, '扫描失败', 'OK', 'Error') | Out-Null; Set-Status '扫描失败' }
}

function Invoke-Cleanup($Grid, [string]$Title) {
    $Grid.CommitEdit([System.Windows.Controls.DataGridEditingUnit]::Cell, $true) | Out-Null
    $Grid.CommitEdit([System.Windows.Controls.DataGridEditingUnit]::Row, $true) | Out-Null
    $selected = @($Grid.Items | Where-Object { $_.Selected -and $_.CanClean })
    if ($selected.Count -eq 0) {
        [System.Windows.MessageBox]::Show('请至少选择一个清理项目。', $Title, 'OK', 'Information') | Out-Null
        return
    }
    $total = ($selected | Measure-Object Bytes -Sum).Sum
    $details = ($selected | ForEach-Object {
        $line = "• $($_.Category) — $($_.SizeText)`n  $($_.Path)"
        if ($_.Risk -eq 'Caution') { $line += "`n  谨慎清理：$($_.Note)" }
        $line
    }) -join "`n"
    $message = "即将清理 $(ConvertTo-SizeText $total)。删除不可撤销。`n`n$details`n`n确认继续吗？"
    if (-not (Show-Confirmation $window $Title $message '确认清理')) { Set-Status '已取消清理'; return }
    Set-Status "正在处理 $($selected.Count) 个清理项目…"
    try {
        $outcome = Invoke-UiWork {
            param($targets)
            foreach ($target in $targets) {
                try {
                    $result = Clear-SCCleanupTarget $target -Confirmed
                    [pscustomobject]@{
                        Name = $target.Category
                        Path = $target.Path
                        Bytes = $result.RemovedBytes
                        Removed = $result.RemovedCount
                        Unit = '个文件'
                        Failures = $result.Errors.Count
                        Approximate = ($target.Kind -eq 'RecycleBin' -and $result.Errors.Count -eq 0)
                        Reasons = @($result.Errors | Select-Object -First 15)
                    }
                } catch {
                    [pscustomobject]@{
                        Name = $target.Category; Path = $target.Path; Bytes = 0L; Removed = 0
                        Unit = '个文件'; Failures = 1; Approximate = $false; Reasons = @($_.Exception.Message)
                    }
                }
            }
        } @(,$selected)
    } catch {
        Set-Status "清理未能完成：$($_.Exception.Message)"
        return
    }
    $historyNotice = Save-UiCleanupHistory $Title @($outcome)
    Clear-UsageCache
    $released = [long](@($outcome) | Measure-Object Bytes -Sum).Sum
    $failures = [long](@($outcome) | Measure-Object Failures -Sum).Sum
    Refresh-DriveChoices
    if ($Grid -eq $systemGrid) { Scan-SystemDrive } else { Scan-OtherDrive }
    Set-Status "清理结束 · 释放约 $(ConvertTo-SizeText $released) · 跳过或失败 $failures 项$historyNotice"
    Show-Transition $Grid 0.8 5 210
}

function Show-Confirmation($Owner, [string]$Title, [string]$Message, [string]$Action) {
    $dialog = [Windows.Window]::new()
    $dialog.Title = $Title
    $dialog.Owner = $Owner
    $dialog.WindowStartupLocation = 'CenterOwner'
    $dialog.ShowInTaskbar = $false
    $dialog.ResizeMode = 'NoResize'
    $dialog.SizeToContent = 'Height'
    $dialog.Width = 530
    $dialog.MaxHeight = 600
    $dialog.Background = '#FBF8F6'
    $dialog.Foreground = $window.Resources['Ink']
    $dialog.FontFamily = $window.FontFamily
    $dialog.FontSize = 14
    $panel = [Windows.Controls.DockPanel]::new()
    $panel.Margin = '24'
    $dialog.Content = $panel

    $heading = [Windows.Controls.TextBlock]::new()
    $heading.Text = $Title
    $heading.FontSize = 24
    $heading.FontWeight = 'SemiBold'
    $heading.Margin = '0,0,0,12'
    [Windows.Controls.DockPanel]::SetDock($heading, 'Top')
    $null = $panel.Children.Add($heading)

    $controls = [Windows.Controls.StackPanel]::new()
    $controls.Orientation = 'Horizontal'
    $controls.HorizontalAlignment = 'Right'
    $controls.Margin = '0,16,0,0'
    [Windows.Controls.DockPanel]::SetDock($controls, 'Bottom')
    $null = $panel.Children.Add($controls)
    $cancel = [Windows.Controls.Button]::new()
    $cancel.Content = '取消'
    $cancel.IsCancel = $true
    $cancel.Style = $window.Resources['SecondaryButton']
    $null = $controls.Children.Add($cancel)
    $confirm = [Windows.Controls.Button]::new()
    $confirm.Content = $Action
    $confirm.Style = $window.Resources['DangerButton']
    $confirm.Add_Click({ $dialog.DialogResult = $true })
    $null = $controls.Children.Add($confirm)

    $description = [Windows.Controls.TextBlock]::new()
    $description.Text = $Message
    $description.TextWrapping = 'Wrap'
    $description.LineHeight = 22
    $description.Foreground = $window.Resources['Muted']
    $scroll = [Windows.Controls.ScrollViewer]::new()
    $scroll.MaxHeight = 365
    $scroll.VerticalScrollBarVisibility = 'Auto'
    $scroll.Content = $description
    $null = $panel.Children.Add($scroll)
    $dialog.Add_ContentRendered({
        $null = $cancel.Focus()
        Show-Transition $panel 0.72 0 195
    })
    return ($dialog.ShowDialog() -eq $true)
}

function Refresh-Applications([switch]$Rethrow, [switch]$RequireAppx) {
    try {
        Set-Status '正在读取已安装软件…'
        $script:AllApps = @(Invoke-UiWork { param($requirePackages) Get-SCInstalledApplication -RequireAppx:$requirePackages } @([bool]$RequireAppx))
        Filter-Applications
        $null = $script:LoadedSections.Add('AppsTab')
        Set-Status "已读取 $($script:AllApps.Count) 个软件"
    } catch {
        if ($Rethrow) { throw }
        (Find-Control 'AppCount').Text = '软件列表未能更新，可点击「刷新列表」重试。'
        Set-Status "读取软件失败：$($_.Exception.Message)"
    }
}

function Filter-Applications {
    $query = $searchBox.Text.Trim()
    $previous = $appsGrid.SelectedItem
    $filtered = @($script:AllApps | Where-Object {
        ([string]$_.Name).IndexOf($query, [StringComparison]::OrdinalIgnoreCase) -ge 0 -or
        ([string]$_.Publisher).IndexOf($query, [StringComparison]::OrdinalIgnoreCase) -ge 0
    })
    Set-GridItems $appsGrid $filtered
    if ($null -ne $previous -and $filtered -contains $previous) { $appsGrid.SelectedItem = $previous }
    (Find-Control 'AppCount').Text = if ($query) { "找到 $($filtered.Count) 个软件，共 $($script:AllApps.Count) 个" } else { "共 $($script:AllApps.Count) 个软件" }
    $empty = Find-Control 'AppEmpty'
    $empty.Text = if ($query) { '没有符合搜索条件的软件' } else { '暂无软件，点击「刷新列表」重新读取' }
    $empty.Visibility = if ($filtered.Count -eq 0) { 'Visible' } else { 'Collapsed' }
    (Find-Control 'ClearAppSearchButton').IsEnabled = $searchBox.Text.Length -gt 0
    Update-ApplicationActions
}

function Update-ApplicationActions {
    $current = $appsGrid.SelectedItem
    $canUninstall = $false
    if ($null -ne $current) {
        foreach ($name in 'UninstallString','QuietUninstallString') {
            $property = $current.PSObject.Properties[$name]
            if ($null -ne $property -and -not [string]::IsNullOrWhiteSpace([string]$property.Value)) { $canUninstall = $true; break }
        }
    }
    $uninstallButton.IsEnabled = $canUninstall -and $null -eq $script:PendingUninstall
    (Find-Control 'AppActionHint').Text = if ($null -ne $script:PendingUninstall) { '正在等待当前卸载流程结束。' }
        elseif ($null -ne $current -and -not $canUninstall) { 'Windows 未登记该软件的卸载命令。' }
        else { '' }
}

function Get-SelectedApplication {
    $app = $appsGrid.SelectedItem
    if ($null -eq $app) { [System.Windows.MessageBox]::Show('请先在列表中选择一个软件。', '软件管理', 'OK', 'Information') | Out-Null; return $null }
    $app
}

function Show-LeftoverDialog($Application) {
    Set-Status "正在检查 $($Application.Name) 的残留目录…"
    $items = @(Invoke-UiWork { param($app) Get-SCApplicationLeftovers $app } @($Application))
    if ($items.Count -eq 0) {
        Set-Status "未找到 $($Application.Name) 的残留目录"
        return
    }
    $dialog = [System.Windows.Window]::new()
    $dialog.Title = "残留目录 — $($Application.Name)"; $dialog.Width = 820; $dialog.Height = 460
    $dialog.WindowStartupLocation = 'CenterOwner'; $dialog.Owner = $window; $dialog.Background = '#FBF8F6'
    $dialog.FontFamily = $window.FontFamily; $dialog.FontSize = 14
    $dialog.Foreground = $window.Resources['Ink']
    $dialog.ShowInTaskbar = $false
    $panel = [System.Windows.Controls.DockPanel]::new(); $panel.Margin = '16'; $dialog.Content = $panel
    $text = [System.Windows.Controls.TextBlock]::new(); $text.Text = '以下目录名称与软件明确匹配。请逐项检查后再删除。'; $text.Margin = '0,0,0,12'
    [System.Windows.Controls.DockPanel]::SetDock($text, 'Top'); $panel.Children.Add($text) | Out-Null
    $buttons = [System.Windows.Controls.StackPanel]::new(); $buttons.Orientation = 'Horizontal'; $buttons.HorizontalAlignment = 'Right'; $buttons.Margin = '0,12,0,0'
    [System.Windows.Controls.DockPanel]::SetDock($buttons, 'Bottom'); $panel.Children.Add($buttons) | Out-Null
    $cancel = [System.Windows.Controls.Button]::new(); $cancel.Content = '关闭'; $cancel.Style = $window.Resources['SecondaryButton']; $cancel.IsCancel = $true; $buttons.Children.Add($cancel) | Out-Null
    $remove = [System.Windows.Controls.Button]::new(); $remove.Content = '删除所选残留'; $remove.Style = $window.Resources['DangerButton']; $buttons.Children.Add($remove) | Out-Null
    $dialog.Add_Closing({ param($sender, $eventArgs) if ($script:UiWorkActive) { $eventArgs.Cancel = $true } })
    $dialog.Add_ContentRendered({ Show-Transition $panel 0.74 0 200 })
    $grid = [System.Windows.Controls.DataGrid]::new(); $grid.AutoGenerateColumns = $false; $grid.CanUserAddRows = $false; $grid.ItemsSource = [System.Collections.ObjectModel.ObservableCollection[object]]::new([object[]]$items)
    $grid.Style = $window.Resources[[Windows.Controls.DataGrid]]
    $check = [System.Windows.Controls.DataGridCheckBoxColumn]::new(); $check.Header = '选择'; $check.Width = 60; $check.Binding = [System.Windows.Data.Binding]::new('Selected'); $grid.Columns.Add($check)
    $pathCol = [System.Windows.Controls.DataGridTextColumn]::new(); $pathCol.Header = '路径'; $pathCol.Width = [System.Windows.Controls.DataGridLength]::new(1, 'Star'); $pathCol.Binding = [System.Windows.Data.Binding]::new('Path'); $pathCol.IsReadOnly = $true; $grid.Columns.Add($pathCol)
    $sizeCol = [System.Windows.Controls.DataGridTextColumn]::new(); $sizeCol.Header = '大小'; $sizeCol.Width = 100; $sizeCol.Binding = [System.Windows.Data.Binding]::new('SizeText'); $sizeCol.IsReadOnly = $true; $grid.Columns.Add($sizeCol)
    $panel.Children.Add($grid) | Out-Null
    $riskCol = [System.Windows.Controls.DataGridTemplateColumn]::new()
    $riskCol.Header = '清理等级'; $riskCol.Width = 110; $riskCol.CellTemplate = $window.Resources['RiskTemplate']; $riskCol.IsReadOnly = $true
    $grid.Columns.Add($riskCol)
    $remove.Add_Click({
        $grid.CommitEdit([System.Windows.Controls.DataGridEditingUnit]::Cell, $true) | Out-Null
        $grid.CommitEdit([System.Windows.Controls.DataGridEditingUnit]::Row, $true) | Out-Null
        $chosen = @($grid.ItemsSource | Where-Object Selected)
        if ($chosen.Count -eq 0) { [System.Windows.MessageBox]::Show('请至少选择一个目录。') | Out-Null; return }
        $list = ($chosen.Path -join "`n")
        $message = "残留目录可能含个人配置或数据。确认后会永久删除这些目录：`n`n$list"
        if (-not (Show-Confirmation $dialog '删除残留' $message '确认删除')) { return }
        $text.Text = '正在删除所选目录并刷新列表…'
        Show-Transition $text 0.7 3
        try {
            $dialog.Tag = $true
            $outcome = @(Invoke-UiWork {
                param($targets)
                foreach ($item in $targets) {
                    $removed = 0
                    $bytes = 0L
                    $reasons = @()
                    try {
                        if ([IO.Directory]::Exists($item.Path)) {
                            Remove-SCApplicationLeftover $item.Path -Confirmed
                            $removed = 1
                            $bytes = $item.Bytes
                        } else { $reasons = @('该目录已不存在。') }
                    } catch { $reasons = @($_.Exception.Message) }
                    [pscustomobject]@{
                        Name = [IO.Path]::GetFileName($item.Path.TrimEnd('\')); Path = $item.Path
                        Bytes = $bytes; Removed = $removed; Unit = '个目录'; Failures = $reasons.Count
                        Approximate = $removed -gt 0; Reasons = $reasons
                    }
                }
            } @(,$chosen) $dialog)
        } catch {
            $remove.IsEnabled = $false
            $text.Text = "无法刷新残留列表：$($_.Exception.Message)"
            return
        }
        $historyNotice = Save-UiCleanupHistory "卸载残留 · $($Application.Name)" $outcome
        Clear-UsageCache
        $failed = [long]($outcome | Measure-Object Failures -Sum).Sum
        try {
            $remaining = @(Invoke-UiWork { param($app) Get-SCApplicationLeftovers $app } @($Application) $dialog)
        } catch {
            $remove.IsEnabled = $false
            $text.Text = "清理结束，无法刷新残留列表：$($_.Exception.Message)$historyNotice"
            return
        }
        Set-GridItems $grid $remaining
        $remove.IsEnabled = $remaining.Count -gt 0
        $text.Text = "剩余 $($remaining.Count) 个候选目录 · 跳过或失败 $failed 项$historyNotice"
        Show-Transition $text 0.7 3
    })
    $dialog.ShowDialog() | Out-Null
    if ($dialog.Tag -eq $true) {
        Refresh-DriveChoices
        Scan-SystemDrive
        if ($null -ne $driveCombo.SelectedValue) { Scan-OtherDrive }
    }
}

function Save-UiCleanupHistory([string]$Operation, [object[]]$Entries) {
    if ($SmokeTest) { return '' }
    try {
        Save-SCCleanupHistory -Operation $Operation -Entries $Entries
        Refresh-OverviewHistory
        return ''
    } catch {
        return " · 未能保存记录：$($_.Exception.Message)"
    }
}

function Show-HistoryDetails {
    $record = $historyGrid.SelectedItem
    if ($null -eq $record) {
        $historyDetails.Text = '选择一条记录以查看操作路径、释放量和失败原因。'
        return
    }
    $historyDetails.Text = ($record.Entries | ForEach-Object {
        $size = ConvertTo-SizeText $_.Bytes
        if ($_.Approximate) { $size = '约 ' + $size }
        $detail = "$($_.Name) · 释放 $size · 移除 $($_.Removed)$($_.Unit) · 跳过或失败 $($_.Failures) 项" +
            [Environment]::NewLine + $_.Path
        if (@($_.Reasons).Count -gt 0) {
            $detail += [Environment]::NewLine + ($_.Reasons -join [Environment]::NewLine)
            if ($_.Failures -gt @($_.Reasons).Count) { $detail += [Environment]::NewLine + '仅显示前 15 条原因。' }
        }
        $detail
    }) -join ([Environment]::NewLine * 2)
    $historyDetails.ScrollToHome()
    Show-Transition $historyDetails 0.86 3 140
}

function Refresh-CleanupHistory {
    try {
        $previousId = if ($null -ne $historyGrid.SelectedItem) { $historyGrid.SelectedItem.Id }
        $script:HistoryRecords = @(Get-SCCleanupHistory)
        Set-GridItems $historyGrid $script:HistoryRecords
        Filter-CleanupHistory
        if ($previousId) {
            $match = $historyGrid.Items | Where-Object Id -EQ $previousId | Select-Object -First 1
            if ($null -ne $match) { $historyGrid.SelectedItem = $match }
        }
    } catch {
        (Find-Control 'HistorySummary').Text = "无法读取记录：$($_.Exception.Message)"
    }
}

function Filter-CleanupHistory {
    if ($null -ne $historyGrid.ItemsSource) {
        $view = [Windows.Data.CollectionViewSource]::GetDefaultView($historyGrid.ItemsSource)
        $view.Filter = [Predicate[object]]{
            param($record)
            if ($historyState.SelectedIndex -eq 1 -and $record.Failures -gt 0) { return $false }
            if ($historyState.SelectedIndex -eq 2 -and $record.Failures -eq 0) { return $false }
            $query = $historyFilter.Text.Trim()
            if (-not $query -or $record.Operation.IndexOf($query, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return $true }
            foreach ($entry in $record.Entries) {
                if (([string]$entry.Path).IndexOf($query, [StringComparison]::OrdinalIgnoreCase) -ge 0 -or
                    ([string]$entry.Name).IndexOf($query, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return $true }
            }
            return $false
        }
    }
    $total = $script:HistoryRecords.Count
    $visible = $historyGrid.Items.Count
    (Find-Control 'HistorySummary').Text = if ($total -gt 0) {
        "显示 $visible / $total 条 · 记录保存在本机"
    } else { '暂无记录，完成一次清理后会在这里显示。' }
    $empty = Find-Control 'HistoryEmpty'
    $empty.Text = if ($total -gt 0) { '没有符合筛选条件的记录' } else { '暂无清理记录' }
    $empty.Visibility = if ($visible -eq 0) { 'Visible' } else { 'Collapsed' }
    if ($visible -gt 0 -and $null -eq $historyGrid.SelectedItem) { $historyGrid.SelectedIndex = 0 }
    if ($visible -eq 0) { Show-HistoryDetails }
}

function Update-UsageActions {
    $item = $usageGrid.SelectedItem
    $idle = $null -eq $script:AnalysisJob
    $usageDrive.IsEnabled = $idle
    (Find-Control 'UsageEnterButton').IsEnabled = $idle -and $null -ne $item -and $item.Available -and $item.IsDirectory
    (Find-Control 'UsageExplorerButton').IsEnabled = $null -ne $item -and $item.Available
    (Find-Control 'UsageScanButton').IsEnabled = $idle -and -not [string]::IsNullOrEmpty($script:AnalysisPath)
    $canGoUp = $idle -and -not [string]::IsNullOrEmpty($script:AnalysisPath) -and
        $script:AnalysisPath.TrimEnd('\') -ine ([string]$usageDrive.SelectedValue).TrimEnd('\')
    (Find-Control 'UsageUpButton').IsEnabled = $canGoUp
    (Find-Control 'UsageRootButton').IsEnabled = $canGoUp
}

function Show-UsageMap {
    $mapResizeTimer.Stop()
    $usageMap.Children.Clear()
    $script:SelectedUsageTile = $null
    if ($usageMode.SelectedIndex -ne 2 -or $usageMap.ActualWidth -le 0 -or $usageMap.ActualHeight -le 0) { return }
    $layout = @(Get-SCUsageMapLayout -Items @($usageGrid.Items) -Width $usageMap.ActualWidth -Height $usageMap.ActualHeight)
    if ($layout.Count -eq 0) { return }
    $colors = '#E6D5FA','#F5DDE8','#E1DFF9','#FFE7D7','#DBEBE7','#F0E2FA'
    foreach ($box in $layout) {
        $item = $box.Item
        $tile = [Windows.Controls.Button]::new()
        $tile.Style = $window.Resources['UsageTileButton']
        $tile.Background = if ($item.Available) { $colors[$box.Index % $colors.Length] } else { '#ECE8EF' }
        $tile.Tag = $item
        if ($item.Available -and $item -eq $usageGrid.SelectedItem) {
            $script:SelectedUsageTile = $tile
            $tile.BorderBrush = $window.Resources['Accent']
        }
        $tile.Width = [Math]::Max(0, $box.Width - 3)
        $tile.Height = [Math]::Max(0, $box.Height - 3)
        $description = "$($item.Name) · $($item.SizeText)"
        if ($item.ShareText) { $description += " · $($item.ShareText)" }
        if ($item.Path) { $description += [Environment]::NewLine + $item.Path }
        $tile.ToolTip = $description
        [Windows.Automation.AutomationProperties]::SetName($tile, $description)
        $tile.IsTabStop = $tile.Width -ge 24 -and $tile.Height -ge 18
        $label = [Windows.Controls.StackPanel]::new()
        if ($tile.Width -ge 48 -and $tile.Height -ge 22) {
            $nameText = [Windows.Controls.TextBlock]::new()
            $nameText.Text = $item.Name
            $nameText.FontWeight = 'SemiBold'
            $nameText.TextTrimming = 'CharacterEllipsis'
            $null = $label.Children.Add($nameText)
            if ($tile.Width -ge 86 -and $tile.Height -ge 46) {
                $sizeText = [Windows.Controls.TextBlock]::new()
                $sizeText.Text = $item.SizeText
                $sizeText.FontSize = 12
                $sizeText.Foreground = $window.Resources['Muted']
                $null = $label.Children.Add($sizeText)
            }
        }
        $tile.Content = $label
        [Windows.Controls.Canvas]::SetLeft($tile, $box.X + 1.5)
        [Windows.Controls.Canvas]::SetTop($tile, $box.Y + 1.5)
        $null = $usageMap.Children.Add($tile)
    }
}

function Filter-UsageResults {
    $showLargest = $usageMode.SelectedIndex -eq 1
    $showMap = $usageMode.SelectedIndex -eq 2
    $usageKind.IsEnabled = -not $showLargest
    $usageGrid.Visibility = if ($showMap) { 'Collapsed' } else { 'Visible' }
    $usageMap.Visibility = if ($showMap) { 'Visible' } else { 'Collapsed' }
    if ($null -ne $usageGrid.ItemsSource) {
        $view = [Windows.Data.CollectionViewSource]::GetDefaultView($usageGrid.ItemsSource)
        $view.Filter = [Predicate[object]]{
            param($item)
            $query = $usageFilter.Text.Trim()
            if ($usageMode.SelectedIndex -ne 1) {
                if ($usageKind.SelectedIndex -eq 1 -and -not $item.IsDirectory) { return $false }
                if ($usageKind.SelectedIndex -eq 2 -and $item.IsDirectory) { return $false }
            }
            return ($item.Name.IndexOf($query, [StringComparison]::OrdinalIgnoreCase) -ge 0 -or
                ($usageMode.SelectedIndex -eq 1 -and $item.Path.IndexOf($query, [StringComparison]::OrdinalIgnoreCase) -ge 0))
        }
    }
    $empty = Find-Control 'UsageEmpty'
    $matches = $usageGrid.Items.Count
    $available = if ($null -eq $script:UsageSnapshot) { 0 }
        elseif ($showLargest) { $script:UsageSnapshot.Result.LargestFiles.Count }
        else { $script:UsageSnapshot.Result.Items.Count }
    $empty.Text = if ($null -eq $script:UsageSnapshot) { '点击「分析此处」开始' }
        elseif ($available -eq 0 -and $showLargest) { '未找到有可统计大小的大文件' }
        elseif ($available -eq 0) { '该目录下没有可显示的项目' }
        else { '没有符合筛选条件的项目' }
    $mapHasData = $showMap -and @($usageGrid.Items | Where-Object { $_.Available -and $_.Bytes -gt 0 } | Select-Object -First 1).Count -gt 0
    if ($showMap -and $matches -gt 0 -and -not $mapHasData) { $empty.Text = '这些项目没有可绘制的容量数据' }
    $empty.Visibility = if ($matches -eq 0 -or ($showMap -and -not $mapHasData)) { 'Visible' } else { 'Collapsed' }
    (Find-Control 'UsageVisible').Text = if ($null -ne $script:UsageSnapshot) {
        if ($showLargest) { "显示 $matches / $available 个文件 · 含子目录 · 最多列出 30 个" }
        elseif ($showMap) { '面积表示相对大小 · 点击目录继续分析' }
        else { "显示 $matches / $available 项 · 按文件逻辑大小统计" }
    } else { '按文件逻辑大小统计' }
    Show-UsageMap
    Update-UsageActions
}

function Update-UsagePresentation {
    if ($null -ne $script:UsageSnapshot) {
        $rows = $script:UsageSnapshot.Result.Items
        if ($usageMode.SelectedIndex -eq 1) { $rows = $script:UsageSnapshot.Result.LargestFiles }
        Set-GridItems $usageGrid $rows
    }
    Filter-UsageResults
}

function Show-UsageProgress($Progress) {
    if ($null -eq $script:AnalysisJob -or $script:AnalysisJob.Cancellation.IsCancellationRequested) { return }
    $count = '{0:N0}' -f $Progress.Files
    (Find-Control 'UsageSummary').Text = "已检查 $count 个文件 · $(ConvertTo-SizeText $Progress.Bytes) · 已用 $($Progress.Elapsed) 秒"
    $caption = Find-Control 'UsageProgressPath'
    $caption.Text = "正在检查 $($Progress.Path)"
    $caption.ToolTip = $Progress.Path
    $caption.Visibility = 'Visible'
    (Find-Control 'AnalysisActivity').Text = "分析中 · $count 个文件"
}

function Clear-UsageCache {
    $script:UsageRevision++
    $script:UsageCache.Clear()
    if ($null -ne $script:UsageSnapshot -and $null -eq $script:AnalysisJob) {
        (Find-Control 'UsageSummary').Text = '磁盘内容已变化，点击「分析此处」更新统计。'
    }
}

function Show-UsageSnapshot($Snapshot, [switch]$FromCache) {
    $result = $Snapshot.Result
    $changedPath = $script:AnalysisPath -ine $result.Path
    $script:UsageSnapshot = $Snapshot
    $script:AnalysisPath = $result.Path
    $usagePath.Text = $result.Path
    if ($changedPath) {
        $usageFilter.Clear()
        $usageKind.SelectedIndex = 0
    }
    Update-UsagePresentation
    $summary = Find-Control 'UsageSummary'
    $text = "$(ConvertTo-SizeText $result.Bytes) · $('{0:N0}' -f $result.Files) 个文件 · 跳过 $($result.Skipped) 项"
    if ($FromCache) { $text += " · 缓存 $($Snapshot.ScannedAt.ToLocalTime().ToString('HH:mm:ss'))" }
    $summary.Text = $text
    Show-Transition $summary 0.7 3 160
}

function Receive-UsageSnapshot($Result, $Job) {
    $snapshot = [pscustomobject]@{ Result = $Result; ScannedAt = [DateTime]::UtcNow }
    $script:UsageCache.Remove($Job.Key)
    if ($Job.Revision -eq $script:UsageRevision -and $Result.Items.Count -le 6000) {
        if ($script:UsageCache.Count -ge 8) {
            $oldest = $script:UsageCache.GetEnumerator() | Sort-Object { $_.Value.ScannedAt } | Select-Object -First 1
            $script:UsageCache.Remove($oldest.Key)
        }
        $script:UsageCache[$Job.Key] = $snapshot
    }
    Show-UsageSnapshot $snapshot
    if ($Job.Revision -ne $script:UsageRevision) {
        (Find-Control 'UsageSummary').Text += ' · 分析期间执行过清理，建议刷新'
    }
}

function Update-AnalysisJob {
    $job = $script:AnalysisJob
    if ($null -eq $job) { return }
    if (-not $job.Operation.IsCompleted) {
        if ($null -ne $job.Progress['Snapshot']) { Show-UsageProgress $job.Progress['Snapshot'] }
        return
    }
    $analysisTimer.Stop()
    $activity = Find-Control 'AnalysisActivity'
    $message = '分析完成'
    try {
        $results = $job.Engine.EndInvoke($job.Operation)
        if ($job.Cancellation.IsCancellationRequested) { throw [OperationCanceledException]::new() }
        if ($results.Count -ne 1) { throw '未收到完整的分析结果。' }
        Receive-UsageSnapshot $results[0] $job
    } catch {
        $summary = Find-Control 'UsageSummary'
        $message = if ($job.Cancellation.IsCancellationRequested) { '已取消分析' } else { "分析失败：$($_.Exception.Message)" }
        $summary.Text = if ($null -ne $script:UsageSnapshot) { "$message · 保留上次结果" } else { $message }
    } finally {
        $script:AnalysisJob = $null
        $job.Engine.Dispose()
        $job.Cancellation.Dispose()
        (Find-Control 'UsageProgressPath').Visibility = 'Collapsed'
        $cancelScanButton.Visibility = 'Collapsed'
        $activity.Text = if ($message.StartsWith('分析失败')) { '分析失败' } else { $message }
        $activity.ToolTip = $message
        if ($mainTabs.SelectedItem.Name -eq 'UsageTab') {
            $activity.Visibility = 'Collapsed'
            if (-not $script:UiWorkActive) { Set-Status $message }
        }
        Update-UsageActions
        if ($script:CloseAfterAnalysis) { $window.Close() }
    }
}

function Scan-DiskUsage([string]$Path, [switch]$UseCache) {
    if ($null -ne $script:AnalysisJob -or [string]::IsNullOrWhiteSpace($Path)) { return }
    $root = [string]$usageDrive.SelectedValue
    if ([string]::IsNullOrWhiteSpace($root) -or -not $Path.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { return }
    $key = $Path.TrimEnd('\')
    if ($UseCache -and $script:UsageCache.ContainsKey($key)) {
        $cached = $script:UsageCache[$key]
        if (([DateTime]::UtcNow - $cached.ScannedAt).TotalMinutes -lt 3) {
            Show-UsageSnapshot $cached -FromCache
            Set-Status '已显示近期分析结果，点击「分析此处」可重新扫描'
            return
        }
        $script:UsageCache.Remove($key)
    }
    $progress = [hashtable]::Synchronized(@{})
    $cancellation = [Threading.CancellationTokenSource]::new()
    $engine = $null
    try {
        $engine = New-UiWorkEngine {
            param($requestedPath, $token, $state)
            Get-SCDiskUsage -Path $requestedPath -CancellationToken $token -ProgressState $state
        } @($Path, $cancellation.Token, $progress)
        $operation = $engine.BeginInvoke()
    } catch {
        if ($null -ne $engine) { $engine.Dispose() }
        $cancellation.Dispose()
        Set-Status "无法启动分析：$($_.Exception.Message)"
        return
    }
    $script:AnalysisJob = @{
        Engine = $engine; Operation = $operation; Cancellation = $cancellation; Progress = $progress
        Key = $key; Revision = $script:UsageRevision
    }
    $activity = Find-Control 'AnalysisActivity'
    $activity.Text = '空间分析进行中'
    $activity.ToolTip = $Path
    $activity.Visibility = 'Visible'
    $cancelScanButton.IsEnabled = $true
    $cancelScanButton.Visibility = 'Visible'
    (Find-Control 'UsageSummary').Text = '正在统计文件大小，可继续使用其他页面。'
    Update-UsageActions
    $analysisTimer.Start()
}

function Enter-UsageFolder($Item) {
    if ($null -ne $Item -and $Item.IsDirectory -and $Item.Available) { Scan-DiskUsage $Item.Path -UseCache }
}

function Open-UsageLocation {
    $item = $usageGrid.SelectedItem
    if ($null -eq $item -or -not $item.Available) { return }
    try {
        if (-not (Test-Path -LiteralPath $item.Path -ErrorAction Stop)) { throw '该项目已不存在，请重新分析。' }
        if ($item.IsDirectory) {
            Start-Process -FilePath $item.Path -ErrorAction Stop
        } else {
            $explorer = Join-Path $env:windir 'explorer.exe'
            Start-Process -FilePath $explorer -ArgumentList ('/select,"' + $item.Path + '"') -ErrorAction Stop
        }
        Set-Status "已在资源管理器中打开 $($item.Name) 的位置"
    } catch { Set-Status "无法打开位置：$($_.Exception.Message)" }
}

function Show-OverviewDrives([object[]]$Drives) {
    $presenter = Find-Control 'OverviewDriveList'
    $presenter.ItemsSource = @($Drives | ForEach-Object {
        $fraction = if ($_.TotalBytes -gt 0) { [double]$_.UsedBytes / $_.TotalBytes } else { 0.0 }
        $percent = [Math]::Max(0, [Math]::Min(100, 100 * $fraction))
        $low = $_.TotalBytes -gt 0 -and $_.FreeBytes -lt [Math]::Min($_.TotalBytes * 0.1, 15GB)
        $letter = $_.Name.TrimEnd('\')
        $label = if ($_.IsSystem) { '系统盘' } elseif ($_.Label) { $_.Label } else { '本地磁盘' }
        $capacity = "可用 $($_.FreeText) / $($_.TotalText) · $('{0:N0}' -f $percent)% 已用"
        if ($low) { $capacity += ' · 余量较低' }
        [pscustomobject]@{
            Root = $_.Name; Letter = $letter; Label = $label; Capacity = $capacity
            UsedTrack = [Windows.GridLength]::new($percent, 'Star')
            FreeTrack = [Windows.GridLength]::new(100 - $percent, 'Star')
            MeterBrush = if ($low) { [Windows.Media.BrushConverter]::new().ConvertFromString('#A74F65') }
                else { [Windows.Media.BrushConverter]::new().ConvertFromString('#9269C4') }
            ActionLabel = "分析 $letter"
        }
    })
    $empty = $Drives.Count -eq 0
    $system = $Drives | Where-Object IsSystem | Select-Object -First 1
    (Find-Control 'OverviewEmpty').Visibility = if ($empty) { 'Visible' } else { 'Collapsed' }
    if ($empty) {
        (Find-Control 'OverviewFreeSpace').Text = '—'
        (Find-Control 'OverviewCapacity').Text = '未检测到固定磁盘'
        (Find-Control 'OverviewUsage').Value = 0
    } else {
        $free = [long]($Drives | Measure-Object FreeBytes -Sum).Sum
        $total = [long]($Drives | Measure-Object TotalBytes -Sum).Sum
        (Find-Control 'OverviewFreeSpace').Text = ConvertTo-SizeText $free
        (Find-Control 'OverviewCapacity').Text = "$($Drives.Count) 个磁盘 · 总容量 $(ConvertTo-SizeText $total)"
        (Find-Control 'OverviewUsage').Value = if ($total -gt 0) {
            [Math]::Max(0, [Math]::Min(100, 100.0 * $free / $total))
        } else { 0 }
    }
    (Find-Control 'OverviewClean').IsEnabled = $null -ne $system
    (Find-Control 'OverviewCaption').Text = if ($null -ne $system) {
        "系统盘 $($system.Name.TrimEnd('\')) 还可用 $($system.FreeText)。"
    } else { '查看磁盘余量、空间占用和清理结果。' }
}

function Refresh-StorageOverview {
    try {
        Refresh-DriveChoices
        Refresh-OverviewHistory
        Show-Transition (Find-Control 'OverviewFreeSpace') 0.7 5 190
        Set-Status '磁盘状态已更新'
    } catch { Set-Status "无法更新磁盘状态：$($_.Exception.Message)" }
}

function Refresh-OverviewHistory {
    try {
        $last = Get-SCCleanupHistory -Limit 1 | Select-Object -First 1
        (Find-Control 'OverviewLastAmount').Text = if ($null -eq $last) { '—' } else { $last.SizeText }
        (Find-Control 'OverviewLastDetail').Text = if ($null -eq $last) { '清理结束后会在这里显示结果。' }
            else { "$($last.Time) · $($last.Operation)`n$($last.Count) 个处理项目，跳过或失败 $($last.Failures) 项" }
    } catch {
        (Find-Control 'OverviewLastAmount').Text = '—'
        (Find-Control 'OverviewLastDetail').Text = '清理记录暂时无法读取。'
    }
}

function Update-UsageDriveChoices([object[]]$Drives) {
    if ($null -ne $script:AnalysisJob) { return }
    $previous = $usageDrive.SelectedValue
    $options = @($Drives | ForEach-Object {
        [pscustomobject]@{ Root = $_.Name; Display = "$($_.Name.TrimEnd('\'))  $($_.Label)" }
    })
    $existing = @($usageDrive.Items)
    if ((($existing | ForEach-Object Display) -join '|') -ceq (($options | ForEach-Object Display) -join '|')) { return }
    $usageDrive.ItemsSource = $options
    $usageDrive.SelectedValue = $previous
    if ($usageDrive.SelectedIndex -lt 0 -and $usageDrive.Items.Count -gt 0) { $usageDrive.SelectedIndex = 0 }
}

function Schedule-InitialPageLoad {
    if ($SmokeTest -or $null -eq $mainTabs.SelectedItem) { return }
    $tabLoadTimer.Stop()
    switch ($mainTabs.SelectedItem.Name) {
        'SystemTab' { if (-not $script:LoadedSections.Contains('SystemTab')) { $tabLoadTimer.Start() } }
        'OtherTab' { if ($null -ne $driveCombo.SelectedValue -and $otherGrid.Items.Count -eq 0) { $tabLoadTimer.Start() } }
        'AppsTab' { if (-not $script:LoadedSections.Contains('AppsTab')) { $tabLoadTimer.Start() } }
    }
}

function Test-ApplicationListed($Application) {
    foreach ($item in $script:AllApps) {
        if ($item.Source -ne $Application.Source) { continue }
        if ($item.Source -eq 'Appx') {
            if ($item.PackageFamilyName -eq $Application.PackageFamilyName) { return $true }
        } elseif ($item.RegistryKey -eq $Application.RegistryKey -and
            $item.Scope -eq $Application.Scope -and $item.Architecture -eq $Application.Architecture) {
            return $true
        }
    }
    return $false
}

function Stop-UninstallTracking {
    $uninstallTimer.Stop()
    if ($null -ne $script:PendingUninstall -and $null -ne $script:PendingUninstall.Process) {
        $script:PendingUninstall.Process.Dispose()
    }
    $script:PendingUninstall = $null
    Update-ApplicationActions
}

function Update-UninstallTracking {
    $pending = $script:PendingUninstall
    if ($null -eq $pending) { return }
    if ($null -ne $pending.Process -and -not $pending.Process.HasExited) { return }
    $now = [DateTime]::UtcNow
    if ($now -lt $pending.NextCheck) { return }
    if ($null -eq $pending.Deadline) { $pending.Deadline = $now.AddSeconds(20) }
    $pending.NextCheck = $now.AddSeconds(3)
    $app = $pending.Application
    Refresh-Applications -Rethrow -RequireAppx:($app.Source -eq 'Appx')
    if (-not (Test-ApplicationListed $app)) {
        Stop-UninstallTracking
        $script:LastUninstalled = $app
        $leftoversButton.IsEnabled = $true
        $leftoversButton.ToolTip = "检查 $($app.Name) 的残留目录"
        Set-Status "$($app.Name) 已从软件列表移除，可扫描卸载残留"
    } elseif ($now -ge $pending.Deadline) {
        Stop-UninstallTracking
        Set-Status "$($app.Name) 仍在列表中，Windows 尚未确认卸载"
    } else {
        Set-Status "正在检查 $($app.Name) 的卸载结果…"
    }
}

$uninstallTimer.Add_Tick({
    if ($script:UiWorkActive) { return }
    $uninstallTimer.Stop()
    try { Update-UninstallTracking } catch {
        Stop-UninstallTracking
        Set-Status "无法检查卸载结果：$($_.Exception.Message)"
    }
    if ($null -ne $script:PendingUninstall) { $uninstallTimer.Start() }
})
$window.Add_Closing({
    param($sender, $eventArgs)
    if ($script:UiWorkActive) { $eventArgs.Cancel = $true; return }
    if ($null -ne $script:AnalysisJob) {
        $eventArgs.Cancel = $true
        $script:CloseAfterAnalysis = $true
        $mainTabs.IsEnabled = $false
        Cancel-DiskUsage
    }
})
$window.Add_Closed({ $analysisTimer.Stop(); $mapResizeTimer.Stop(); $tabLoadTimer.Stop(); Stop-UninstallTracking })

(Find-Control 'AdminBadge').Text = if (Test-IsAdministrator) { '管理员模式' } else { '普通权限 · 部分项目会跳过' }
$mainTabs.Add_SelectionChanged({
    param($sender, $eventArgs)
    if ($eventArgs.OriginalSource -eq $sender -and $null -ne $sender.SelectedItem) {
        Show-Transition $sender.SelectedItem.Content 0.78 0 180
        if ($sender.SelectedItem.Name -eq 'HistoryTab') { Refresh-CleanupHistory }
        $message = switch ($sender.SelectedItem.Name) {
            'OverviewTab' { '选择磁盘以分析空间，或查看系统盘清理项目' }
            'SystemTab' { '选中一行可预览清理内容' }
            'OtherTab' { '选择要查看的磁盘' }
            'AppsTab' { '可按名称或发布者搜索软件' }
            'UsageTab' { '可切换空间地图、目录概览和大文件' }
            'HistoryTab' { '选择一条记录查看处理明细' }
        }
        if ($message) { Set-Status $message }
        if ($sender.SelectedItem.Name -eq 'UsageTab' -and $null -eq $script:AnalysisJob) {
            (Find-Control 'AnalysisActivity').Visibility = 'Collapsed'
        }
        Schedule-InitialPageLoad
    }
})
$appsGrid.Add_SelectionChanged({
    Update-ApplicationActions
    Show-Transition (Find-Control 'AppDetail') 0.76 6 175
})
(Find-Control 'ScanSystemButton').Add_Click({ Scan-SystemDrive })
(Find-Control 'CleanSystemButton').Add_Click({ Invoke-Cleanup $systemGrid '系统盘清理' })
(Find-Control 'PreviewSystemButton').Add_Click({ Show-CleanupPreview $systemGrid })
(Find-Control 'SafeSystemButton').Add_Click({ Select-SafeCleanupItems $systemGrid })
(Find-Control 'ScanOtherButton').Add_Click({ Scan-OtherDrive })
(Find-Control 'CleanOtherButton').Add_Click({ Invoke-Cleanup $otherGrid '其他盘清理' })
(Find-Control 'PreviewOtherButton').Add_Click({ Show-CleanupPreview $otherGrid })
(Find-Control 'SafeOtherButton').Add_Click({ Select-SafeCleanupItems $otherGrid })
(Find-Control 'RefreshAppsButton').Add_Click({ Refresh-Applications })
(Find-Control 'ClearAppSearchButton').Add_Click({ $searchBox.Clear(); $null = $searchBox.Focus() })
$searchBox.Add_TextChanged({ Filter-Applications })
$uninstallButton.Add_Click({
    $app = Get-SelectedApplication; if ($null -eq $app) { return }
    if ([string]::IsNullOrWhiteSpace($app.UninstallString) -and [string]::IsNullOrWhiteSpace($app.QuietUninstallString)) {
        [System.Windows.MessageBox]::Show('该软件没有提供卸载命令。', '无法卸载', 'OK', 'Warning') | Out-Null; return
    }
    $method = if ($app.Source -eq 'Appx') { 'Windows 应用包卸载' } else { '软件官方卸载程序' }
    $message = '即将使用{0}卸载“{1}”。{2}{2}卸载流程结束后会自动刷新软件列表。{2}{2}确认继续吗？' -f $method, $app.Name, "`n"
    if (-not (Show-Confirmation $window '确认卸载' $message '开始卸载')) { Set-Status '已取消卸载'; return }
    $uninstallButton.IsEnabled = $false
    try {
        Set-Status "正在启动 $($app.Name) 的卸载流程…"
        $process = Invoke-UiWork { param($application) Start-SCUninstaller $application } @($app)
        $script:PendingUninstall = @{
            Application = $app
            Process = $process
            NextCheck = [DateTime]::MinValue
            Deadline = $null
        }
        Set-Status "正在等待 $($app.Name) 的卸载结果…"
        $uninstallTimer.Start()
    } catch {
        Stop-UninstallTracking
        Set-Status "卸载启动失败：$($app.Name)"
        [System.Windows.MessageBox]::Show($_.Exception.Message, '启动失败', 'OK', 'Error') | Out-Null
    }
})
$leftoversButton.Add_Click({
    if ($null -ne $script:LastUninstalled) {
        try { Show-LeftoverDialog $script:LastUninstalled } catch { Set-Status "残留扫描失败：$($_.Exception.Message)" }
    }
})

function Refresh-DriveChoices {
    $previous = $driveCombo.SelectedValue
    $drives = @(Get-SCDriveInfo)
    Show-OverviewDrives $drives
    $system = $drives | Where-Object IsSystem | Select-Object -First 1
    if ($null -ne $system) {
        (Find-Control 'SystemTitle').Text = "系统盘 $($env:SystemDrive)"
        (Find-Control 'SystemFree').Text = "可用 $($system.FreeText) · 总容量 $($system.TotalText)"
    }
    $otherDrives = @($drives | Where-Object { -not $_.IsSystem } | ForEach-Object {
        [pscustomobject]@{
            Root = $_.Name
            Display = "$($_.Name.TrimEnd('\'))  $($_.Label)"
            FreeLabel = "可用 $($_.FreeText) / $($_.TotalText)"
            UsedPercent = if ($_.TotalBytes -gt 0) { 100.0 * $_.UsedBytes / $_.TotalBytes } else { 0 }
        }
    })
    $script:UpdatingDriveChoices = $true
    try {
        $driveCombo.ItemsSource = $otherDrives
        $driveCombo.IsEnabled = $otherDrives.Count -gt 0
        $driveCombo.SelectedValue = $previous
        if ($driveCombo.SelectedIndex -lt 0 -and $otherDrives.Count -gt 0) { $driveCombo.SelectedIndex = 0 }
    } finally { $script:UpdatingDriveChoices = $false }
    if ($previous -ne $driveCombo.SelectedValue) { Set-GridItems $otherGrid @() }
    (Find-Control 'ScanOtherButton').IsEnabled = $otherDrives.Count -gt 0
    Update-CleanupSummary $otherGrid
    Update-UsageDriveChoices $drives
}

$driveCombo.Add_SelectionChanged({
    if ($script:UpdatingDriveChoices) { return }
    $script:OtherTargets = @()
    Set-GridItems $otherGrid $script:OtherTargets
    Update-CleanupSummary $otherGrid
    Show-Transition (Find-Control 'OtherSize') 0.75 5
    Schedule-InitialPageLoad
})
foreach ($grid in $systemGrid, $otherGrid) {
    $grid.Add_SelectionChanged({ param($sender, $eventArgs) Update-CleanupSummary $sender })
    $grid.AddHandler([Windows.Controls.Primitives.ButtonBase]::ClickEvent, [Windows.RoutedEventHandler]{
        param($sender, $eventArgs)
        if ($eventArgs.OriginalSource -is [Windows.Controls.CheckBox]) { Update-CleanupSummary $sender }
    })
}
$usageDrive.Add_SelectionChanged({
    $script:AnalysisPath = [string]$usageDrive.SelectedValue
    $script:UsageSnapshot = $null
    $usagePath.Text = $script:AnalysisPath
    (Find-Control 'UsageSummary').Text = '点击「分析此处」查看文件和文件夹占用。'
    $usageFilter.Clear()
    $usageKind.SelectedIndex = 0
    Set-GridItems $usageGrid @()
    Filter-UsageResults
})
$usageGrid.Add_SelectionChanged({ Update-UsageActions })
$mapResizeTimer.Add_Tick({ Show-UsageMap })
$usageMap.Add_SizeChanged({
    if ($usageMode.SelectedIndex -ne 2) { return }
    $mapResizeTimer.Stop()
    $mapResizeTimer.Start()
})
$usageMap.AddHandler([Windows.Controls.Primitives.ButtonBase]::ClickEvent, [Windows.RoutedEventHandler]{
    param($sender, $eventArgs)
    $tile = $eventArgs.OriginalSource
    if ($tile -isnot [Windows.Controls.Button] -or $null -eq $tile.Tag) { return }
    $item = $tile.Tag
    if (-not $item.Available) { Set-Status '此色块汇总了较小项目，可切到目录概览查看各项。'; return }
    if ($null -ne $script:SelectedUsageTile) { $script:SelectedUsageTile.ClearValue([Windows.Controls.Control]::BorderBrushProperty) }
    $script:SelectedUsageTile = $tile
    $tile.BorderBrush = $window.Resources['Accent']
    $usageGrid.SelectedItem = $item
    if ($item.IsDirectory -and $null -eq $script:AnalysisJob) {
        Enter-UsageFolder $item
    } else {
        Set-Status "已选择 $($item.Name) · $($item.SizeText)"
    }
})
$usageGrid.Add_MouseDoubleClick({
    param($sender, $eventArgs)
    if ($eventArgs.OriginalSource -is [Windows.DependencyObject]) {
        $row = [Windows.Controls.ItemsControl]::ContainerFromElement($usageGrid, $eventArgs.OriginalSource)
        if ($row -is [Windows.Controls.DataGridRow]) { Enter-UsageFolder $row.Item }
    }
})
Refresh-DriveChoices
Update-CleanupSummary $systemGrid
Update-UsageActions
Show-HistoryDetails
$historyGrid.Add_SelectionChanged({ Show-HistoryDetails })
$historyFilter.Add_TextChanged({ Filter-CleanupHistory })
$historyState.Add_SelectionChanged({ Filter-CleanupHistory })
$usageFilterTimer = [Windows.Threading.DispatcherTimer]::new()
$usageFilterTimer.Interval = [TimeSpan]::FromMilliseconds(140)
$usageFilterTimer.Add_Tick({
    $usageFilterTimer.Stop()
    Filter-UsageResults
})
$usageFilter.Add_TextChanged({
    if ($SmokeTest) { Filter-UsageResults; return }
    $usageFilterTimer.Stop()
    $usageFilterTimer.Start()
})
$usageKind.Add_SelectionChanged({ Filter-UsageResults })
$usageMode.Add_SelectionChanged({ Update-UsagePresentation })
(Find-Control 'HistoryRefreshButton').Add_Click({ Refresh-CleanupHistory })
(Find-Control 'UsageScanButton').Add_Click({ Scan-DiskUsage $script:AnalysisPath })
(Find-Control 'UsageUpButton').Add_Click({
    $parent = [IO.Directory]::GetParent($script:AnalysisPath)
    if ($null -ne $parent) { Scan-DiskUsage $parent.FullName -UseCache }
})
(Find-Control 'UsageRootButton').Add_Click({ Scan-DiskUsage ([string]$usageDrive.SelectedValue) -UseCache })
(Find-Control 'UsageEnterButton').Add_Click({ Enter-UsageFolder $usageGrid.SelectedItem })
(Find-Control 'UsageExplorerButton').Add_Click({ Open-UsageLocation })
function Cancel-DiskUsage {
    if ($null -ne $script:AnalysisJob) {
        $script:AnalysisJob.Cancellation.Cancel()
        $cancelScanButton.IsEnabled = $false
        (Find-Control 'AnalysisActivity').Text = '正在取消分析…'
    }
}
$cancelScanButton.Add_Click({ Cancel-DiskUsage })
$analysisTimer.Add_Tick({ Update-AnalysisJob })
$window.Add_PreviewKeyDown({
    param($sender, $eventArgs)
    if ($eventArgs.Key -eq 'Escape' -and $null -ne $script:AnalysisJob -and $mainTabs.SelectedItem.Name -eq 'UsageTab') {
        Cancel-DiskUsage
        $eventArgs.Handled = $true
        return
    }
    if ($script:UiWorkActive -or $script:CloseAfterAnalysis -or $null -eq $mainTabs.SelectedItem) { return }
    $page = $mainTabs.SelectedItem.Name
    if ($eventArgs.Key -eq 'F5' -and [Windows.Input.Keyboard]::Modifiers -eq 'None') {
        switch ($page) {
            'OverviewTab' { Refresh-StorageOverview }
            'SystemTab' { Scan-SystemDrive }
            'OtherTab' { Scan-OtherDrive }
            'AppsTab' { Refresh-Applications }
            'UsageTab' { Scan-DiskUsage $script:AnalysisPath }
            'HistoryTab' { Refresh-CleanupHistory }
        }
        $eventArgs.Handled = $true
    } elseif ($eventArgs.Key -eq 'F' -and [Windows.Input.Keyboard]::Modifiers -eq 'Control') {
        $field = switch ($page) { 'AppsTab' { $searchBox }; 'UsageTab' { $usageFilter }; 'HistoryTab' { $historyFilter } }
        if ($null -ne $field) { $null = $field.Focus(); $field.SelectAll(); $eventArgs.Handled = $true }
    }
})
$tabLoadTimer.Add_Tick({
    $tabLoadTimer.Stop()
    if ($script:UiWorkActive) { Schedule-InitialPageLoad; return }
    switch ($mainTabs.SelectedItem.Name) {
        'SystemTab' { if (-not $script:LoadedSections.Contains('SystemTab')) { Scan-SystemDrive } }
        'OtherTab' { if ($otherGrid.Items.Count -eq 0) { Scan-OtherDrive } }
        'AppsTab' { if (-not $script:LoadedSections.Contains('AppsTab')) { Refresh-Applications } }
    }
})
(Find-Control 'OverviewClean').Add_Click({ $mainTabs.SelectedItem = Find-Control 'SystemTab' })
(Find-Control 'OverviewHistory').Add_Click({ $mainTabs.SelectedItem = Find-Control 'HistoryTab' })
(Find-Control 'OverviewRefresh').Add_Click({ Refresh-StorageOverview })
(Find-Control 'OverviewDriveList').AddHandler([Windows.Controls.Primitives.ButtonBase]::ClickEvent, [Windows.RoutedEventHandler]{
    param($sender, $eventArgs)
    $source = $eventArgs.OriginalSource
    if ($source -isnot [Windows.Controls.Button] -or $null -eq $source.Tag) { return }
    $root = [string]$source.Tag
    if ($null -ne $script:AnalysisJob) {
        $mainTabs.SelectedItem = Find-Control 'UsageTab'
        Set-Status '当前分析仍在运行，结束后可切换磁盘'
        return
    }
    $usageDrive.SelectedValue = $root
    $mainTabs.SelectedItem = Find-Control 'UsageTab'
    if ($usageDrive.SelectedValue -eq $root) { Scan-DiskUsage $root -UseCache }
    else { Set-Status '该磁盘已不可用，请更新磁盘状态' }
})

if ($SmokeTest) {
    Scan-SystemDrive -Rethrow
    if ($null -ne $driveCombo.SelectedValue) { Scan-OtherDrive -Rethrow }
    Refresh-Applications -Rethrow
    Write-Output "UI smoke test passed: $($script:SystemTargets.Count) system targets, $($script:OtherTargets.Count) other-drive targets, $($script:AllApps.Count) applications."
} else {
    $window.Add_ContentRendered({
        Refresh-OverviewHistory
        Set-Status '选择磁盘以分析空间，或查看系统盘清理项目'
    })
    $window.ShowDialog() | Out-Null
}
