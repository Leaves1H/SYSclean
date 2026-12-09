[CmdletBinding()]
param([switch]$SmokeTest, [string]$EmbeddedCore, [version]$AppVersion = '0.0.0')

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
        xmlns:shell="clr-namespace:System.Windows.Shell;assembly=PresentationFramework"
        Title="SYSClean" Width="1280" Height="840" MinWidth="960" MinHeight="700"
        WindowStartupLocation="CenterScreen" WindowStyle="None" ResizeMode="CanResize"
        Background="#E4EDF5" FontFamily="Noto Sans SC, Microsoft YaHei UI, Segoe UI"
        FontSize="13" Foreground="#344E6E" UseLayoutRounding="True">
  <shell:WindowChrome.WindowChrome><shell:WindowChrome CaptionHeight="52" ResizeBorderThickness="6" GlassFrameThickness="0" CornerRadius="20" UseAeroCaptionButtons="False"/></shell:WindowChrome.WindowChrome>
  <Window.Resources>
    <SolidColorBrush x:Key="Ink" Color="#344E6E"/>
    <SolidColorBrush x:Key="Muted" Color="#596F8B"/>
    <SolidColorBrush x:Key="Paper" Color="#FFFFFF"/>
    <SolidColorBrush x:Key="Accent" Color="#5578CC"/>
    <SolidColorBrush x:Key="Glyph" Color="#8095AE"/>
    <FontFamily x:Key="MetricFont">JetBrains Mono, Consolas</FontFamily>
    <LinearGradientBrush x:Key="FeatureWash" StartPoint="0,0" EndPoint="1,1">
      <GradientStop Color="#C4FFFFFF" Offset="0"/>
      <GradientStop Color="#A8F6F9FF" Offset=".56"/>
      <GradientStop Color="#B3F8F8FD" Offset="1"/>
    </LinearGradientBrush>
    <LinearGradientBrush x:Key="ShellWash" StartPoint="0,0" EndPoint="1,1">
      <GradientStop Color="#F1F7FB" Offset="0"/><GradientStop Color="#E4EDF5" Offset=".365"/><GradientStop Color="#E9E9F7" Offset=".73"/>
    </LinearGradientBrush>
    <LinearGradientBrush x:Key="PrimaryWash" StartPoint="0,0" EndPoint="1,0">
      <GradientStop Color="#438FE9" Offset="0"/><GradientStop Color="#7668EE" Offset="1"/>
    </LinearGradientBrush>
    <Style x:Key="GlassCard" TargetType="Border">
      <Setter Property="Background" Value="#9EFFFFFF"/><Setter Property="BorderBrush" Value="#E6FFFFFF"/>
      <Setter Property="BorderThickness" Value="1"/><Setter Property="CornerRadius" Value="20"/><Setter Property="Padding" Value="20,18"/>
      <Setter Property="Effect"><Setter.Value><DropShadowEffect Color="#657FAD" BlurRadius="28" ShadowDepth="12" Direction="288" Opacity=".09"/></Setter.Value></Setter>
    </Style>
    <Style x:Key="Meta" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/><Setter Property="FontSize" Value="12"/>
      <Setter Property="TextTrimming" Value="CharacterEllipsis"/>
    </Style>
    <Style x:Key="CardTitle" TargetType="TextBlock">
      <Setter Property="FontSize" Value="15"/><Setter Property="FontWeight" Value="Medium"/><Setter Property="Foreground" Value="{StaticResource Ink}"/>
    </Style>
    <Style TargetType="Button">
      <Setter Property="Padding" Value="17,7"/>
      <Setter Property="Margin" Value="5,0,0,0"/>
      <Setter Property="MinHeight" Value="40"/>
      <Setter Property="Background" Value="{StaticResource PrimaryWash}"/>
      <Setter Property="BorderBrush" Value="#DBFFFFFF"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="FontWeight" Value="Medium"/>
      <Setter Property="FontSize" Value="12"/>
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
          <Border x:Name="Pill" CornerRadius="11" Background="{TemplateBinding Background}" BorderThickness="{TemplateBinding BorderThickness}"
                  BorderBrush="{TemplateBinding BorderBrush}" IsHitTestVisible="False"/>
          <Border x:Name="StateWash" CornerRadius="10" Margin="1" Background="#31519D" Opacity="0" IsHitTestVisible="False"/>
          <ContentPresenter x:Name="Caption" Margin="{TemplateBinding Padding}" HorizontalAlignment="Center" VerticalAlignment="Center"
                            RecognizesAccessKey="True" TextElement.Foreground="{TemplateBinding Foreground}"/>
          <Border x:Name="FocusRing" Margin="3" BorderThickness="1.5" BorderBrush="#4968C0" CornerRadius="8" Opacity="0" IsHitTestVisible="False"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="MinHeight" Value="32">
            <Setter TargetName="Pill" Property="CornerRadius" Value="9"/>
            <Setter TargetName="StateWash" Property="CornerRadius" Value="8"/>
            <Setter TargetName="FocusRing" Property="CornerRadius" Value="6"/>
          </Trigger>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="StateWash" Property="Opacity" Value=".10"/></Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="StateWash" Property="Opacity" Value=".20"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="FocusRing" Property="Opacity" Value="1"/></Trigger>
          <Trigger Property="IsEnabled" Value="False">
            <Setter TargetName="Pill" Property="Background" Value="#E9EFF7"/>
            <Setter TargetName="Pill" Property="BorderBrush" Value="#D9E4F1"/>
            <Setter TargetName="StateWash" Property="Opacity" Value="0"/>
            <Setter TargetName="Caption" Property="TextElement.Foreground" Value="#677D99"/>
            <Setter TargetName="FocusRing" Property="Visibility" Value="Collapsed"/>
            <Setter Property="Cursor" Value="Arrow"/>
          </Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="SecondaryButton" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#B3FFFFFF"/>
      <Setter Property="BorderBrush" Value="#DCFFFFFF"/>
      <Setter Property="Foreground" Value="{StaticResource Ink}"/>
    </Style>
    <Style x:Key="CompactButton" TargetType="Button" BasedOn="{StaticResource SecondaryButton}">
      <Setter Property="Padding" Value="12,4"/>
      <Setter Property="MinHeight" Value="32"/>
    </Style>
    <Style x:Key="DangerButton" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#F9E7E7"/>
      <Setter Property="BorderBrush" Value="#FFFAFA"/>
      <Setter Property="Foreground" Value="#A13F53"/>
    </Style>
    <Style x:Key="UsageTileButton" TargetType="Button">
      <Setter Property="Foreground" Value="{StaticResource Ink}"/>
      <Setter Property="BorderBrush" Value="#E0EBF7"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="TileSurface" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                BorderThickness="1" CornerRadius="8" ClipToBounds="True">
          <ContentPresenter Margin="13,10" VerticalAlignment="Top"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="TileSurface" Property="BorderBrush" Value="#6689CE"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="TileSurface" Property="BorderBrush" Value="#5578CC"/></Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="TileSurface" Property="Opacity" Value=".82"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="NavigationKeyboardFocus" TargetType="Control">
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Control">
        <Border Background="#567DF0" Width="3" Height="16" Margin="5,0,0,0" CornerRadius="1.5"
                HorizontalAlignment="Left" VerticalAlignment="Center" IsHitTestVisible="False"/>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="NavigationItem" TargetType="TabItem">
      <Setter Property="Height" Value="46"/><Setter Property="Margin" Value="0,0,0,8"/>
      <Setter Property="Foreground" Value="#617D9D"/><Setter Property="FontSize" Value="12"/>
      <Setter Property="FocusVisualStyle" Value="{StaticResource NavigationKeyboardFocus}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="TabItem">
        <Grid Background="Transparent">
          <Border x:Name="NavigationSurface" Background="#D1FFFFFF" CornerRadius="13" Opacity="0" IsHitTestVisible="False">
            <Border.Effect><DropShadowEffect Color="#5475A9" BlurRadius="12" ShadowDepth="5.4" Direction="292" Opacity=".16"/></Border.Effect>
          </Border>
          <Border x:Name="NavigationHover" Background="#76FFFFFF" CornerRadius="13" Visibility="Collapsed" IsHitTestVisible="False"/>
          <ContentPresenter ContentSource="Header" Margin="14,0" VerticalAlignment="Center" TextElement.Foreground="{TemplateBinding Foreground}"/>
        </Grid>
        <ControlTemplate.Triggers>
          <MultiTrigger>
            <MultiTrigger.Conditions><Condition Property="IsMouseOver" Value="True"/><Condition Property="IsSelected" Value="False"/></MultiTrigger.Conditions>
            <Setter TargetName="NavigationHover" Property="Visibility" Value="Visible"/>
          </MultiTrigger>
          <Trigger Property="IsSelected" Value="True">
            <Setter Property="Foreground" Value="#4668BE"/><Setter TargetName="NavigationSurface" Property="Opacity" Value="1"/>
          </Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="ViewSegment" TargetType="ListBoxItem">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/><Setter Property="Background" Value="Transparent"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Margin" Value="2,0"/><Setter Property="FontSize" Value="12"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ListBoxItem">
        <Border x:Name="Segment" Background="{TemplateBinding Background}" CornerRadius="9" BorderThickness="1" BorderBrush="Transparent" Padding="9,0">
          <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" TextElement.Foreground="{TemplateBinding Foreground}"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Segment" Property="Background" Value="#70FFFFFF"/></Trigger>
          <Trigger Property="IsSelected" Value="True">
            <Setter TargetName="Segment" Property="Background" Value="#E6FFFFFF"/><Setter Property="Foreground" Value="#496CC2"/>
            <Setter TargetName="Segment" Property="Effect"><Setter.Value><DropShadowEffect Color="#6B86AE" BlurRadius="6" ShadowDepth="2" Direction="297" Opacity=".10"/></Setter.Value></Setter>
          </Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Segment" Property="BorderBrush" Value="#718DE0"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="PageTitle" TargetType="TextBlock">
      <Setter Property="FontSize" Value="28"/>
      <Setter Property="FontWeight" Value="Medium"/><Setter Property="Foreground" Value="#2F4866"/>
    </Style>
    <Style x:Key="SearchShell" TargetType="Border">
      <Setter Property="Background" Value="#B3FFFFFF"/>
      <Setter Property="BorderBrush" Value="#E1EBF7"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="12"/>
      <Setter Property="Padding" Value="12,2"/>
      <Style.Triggers>
        <Trigger Property="IsKeyboardFocusWithin" Value="True">
          <Setter Property="BorderBrush" Value="#688AE4"/>
          <Setter Property="Background" Value="#F2F7FE"/>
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
          <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="Choice" Property="Background" Value="#EAF2FB"/></Trigger>
          <Trigger Property="IsSelected" Value="True"><Setter TargetName="Choice" Property="Background" Value="#E2EDFB"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="ComboBox">
      <Setter Property="Background" Value="#B3FFFFFF"/>
      <Setter Property="Foreground" Value="{StaticResource Ink}"/>
      <Setter Property="BorderBrush" Value="#E1EBF7"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ComboBox">
        <Grid>
          <Border x:Name="Field" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                  BorderThickness="1" CornerRadius="10"/>
          <ToggleButton Focusable="False" ClickMode="Press" IsChecked="{Binding IsDropDownOpen, RelativeSource={RelativeSource TemplatedParent}, Mode=TwoWay}">
            <ToggleButton.Template><ControlTemplate TargetType="ToggleButton">
              <Border Background="Transparent">
                <Path Data="M 1,1 L 5,5 L 9,1" Stroke="#657E9D" StrokeThickness="1.4" StrokeStartLineCap="Round" StrokeEndLineCap="Round"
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
            <Border Background="#B3FFFFFF" BorderBrush="#E1EBF7" BorderThickness="1" CornerRadius="13" Margin="0,3,0,0"
                    MinWidth="{TemplateBinding ActualWidth}" MaxHeight="{TemplateBinding MaxDropDownHeight}">
              <ScrollViewer CanContentScroll="True" Margin="2,3" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                <ItemsPresenter/>
              </ScrollViewer>
            </Border>
          </Popup>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Field" Property="BorderBrush" Value="#718DE0"/></Trigger>
          <Trigger Property="IsKeyboardFocusWithin" Value="True"><Setter TargetName="Field" Property="BorderBrush" Value="#688AE4"/></Trigger>
          <Trigger Property="IsDropDownOpen" Value="True"><Setter TargetName="Field" Property="Background" Value="#F2F7FE"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Field" Property="Opacity" Value=".6"/><Setter Property="Foreground" Value="#6A7E99"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="GridText" TargetType="TextBlock">
      <Setter Property="VerticalAlignment" Value="Center"/>
      <Setter Property="TextTrimming" Value="CharacterEllipsis"/>
    </Style>
    <Style TargetType="DataGrid">
      <Setter Property="Background" Value="Transparent"/><Setter Property="BorderThickness" Value="0"/>
      <Setter Property="GridLinesVisibility" Value="None"/><Setter Property="Foreground" Value="{StaticResource Ink}"/>
      <Setter Property="RowHeight" Value="46"/><Setter Property="HeadersVisibility" Value="Column"/><Setter Property="FontSize" Value="12"/>
      <Setter Property="CanUserAddRows" Value="False"/><Setter Property="CanUserDeleteRows" Value="False"/>
      <Setter Property="AutoGenerateColumns" Value="False"/><Setter Property="SelectionMode" Value="Single"/>
      <Setter Property="SelectionUnit" Value="FullRow"/><Setter Property="CanUserResizeRows" Value="False"/>
    </Style>
    <Style TargetType="DataGridRow">
      <Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="{StaticResource Ink}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="DataGridRow">
        <Grid Background="Transparent" SnapsToDevicePixels="True">
          <Border x:Name="RowSurface" Background="{TemplateBinding Background}" CornerRadius="10" Margin="0,2" IsHitTestVisible="False"/>
          <DataGridCellsPresenter ItemsPanel="{TemplateBinding ItemsPanel}" SnapsToDevicePixels="{TemplateBinding SnapsToDevicePixels}"/>
        </Grid>
      </ControlTemplate></Setter.Value></Setter>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#7FEBF3FE"/></Trigger>
        <Trigger Property="IsSelected" Value="True"><Setter Property="Background" Value="#C7E5EDFC"/><Setter Property="Foreground" Value="#4569BA"/></Trigger>
      </Style.Triggers>
    </Style>
    <Style TargetType="DataGridColumnHeader">
      <Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="Padding" Value="9,0"/><Setter Property="Height" Value="30"/>
      <Setter Property="FontSize" Value="11"/><Setter Property="FontWeight" Value="Medium"/>
    </Style>
    <Style TargetType="DataGridCell">
      <Setter Property="Padding" Value="9,0"/><Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="DataGridCell">
        <Border Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}">
          <ContentPresenter VerticalAlignment="Stretch"/>
        </Border>
      </ControlTemplate></Setter.Value></Setter>
      <Style.Triggers>
        <Trigger Property="IsSelected" Value="True"><Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="#4569BA"/></Trigger>
      </Style.Triggers>
    </Style>
    <DataTemplate x:Key="PreviewSampleName">
      <TextBlock Text="{Binding}" ToolTip="{Binding}" Style="{StaticResource Meta}" FontFamily="{StaticResource MetricFont}" FontSize="11" Margin="0,0,0,4"/>
    </DataTemplate>
    <DataTemplate x:Key="RiskListTemplate">
      <TextBlock Text="{Binding RiskLabel}" ToolTip="{Binding Note}" VerticalAlignment="Center" FontSize="12">
        <TextBlock.Style><Style TargetType="TextBlock">
          <Setter Property="Foreground" Value="#327668"/>
          <Style.Triggers>
            <DataTrigger Binding="{Binding Risk}" Value="Caution"><Setter Property="Foreground" Value="#896329"/></DataTrigger>
            <DataTrigger Binding="{Binding Risk}" Value="Blocked"><Setter Property="Foreground" Value="#81565C"/></DataTrigger>
          </Style.Triggers>
        </Style></TextBlock.Style>
      </TextBlock>
    </DataTemplate>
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
    <Style x:Key="LinkButton" TargetType="Button" BasedOn="{StaticResource SecondaryButton}">
      <Setter Property="Background" Value="Transparent"/><Setter Property="BorderBrush" Value="Transparent"/>
      <Setter Property="Foreground" Value="{StaticResource Accent}"/><Setter Property="MinHeight" Value="28"/>
      <Setter Property="Padding" Value="7,3"/>
    </Style>
    <Style x:Key="WindowControl" TargetType="Button" BasedOn="{StaticResource LinkButton}">
      <Setter Property="Width" Value="39"/><Setter Property="Height" Value="34"/><Setter Property="Margin" Value="2,0"/>
      <Setter Property="Padding" Value="0"/>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="MinWidth" Value="18"/><Setter Property="MinHeight" Value="18"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="CheckBox">
        <Grid Width="18" Height="18">
          <Border x:Name="Box" CornerRadius="5" Background="#EDF3FA" BorderBrush="#BBCDE1" BorderThickness="1"/>
          <Path x:Name="Check" Data="M4,9 L7,12 L14,5" Stroke="White" StrokeThickness="1.6" Visibility="Collapsed"/>
          <TextBlock x:Name="Blocked" Text="−" Foreground="#7187A0" Visibility="Collapsed" HorizontalAlignment="Center" VerticalAlignment="Center"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsChecked" Value="True"><Setter TargetName="Box" Property="Background" Value="#5A78D5"/><Setter TargetName="Box" Property="BorderBrush" Value="#5A78D5"/><Setter TargetName="Check" Property="Visibility" Value="Visible"/></Trigger>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Box" Property="BorderBrush" Value="#567DF0"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Box" Property="BorderBrush" Value="#3558B0"/><Setter TargetName="Box" Property="BorderThickness" Value="2"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Blocked" Property="Visibility" Value="Visible"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <DataTemplate x:Key="ShieldIcon"><Viewbox Stretch="Uniform"><Canvas Width="24" Height="24">
        <Path Data="M12 3L20 6V12C20 17 12 21 12 21C12 21 4 17 4 12V6L12 3Z" Stroke="#567DF0" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M8 12L11 15L16 9" Stroke="#567DF0" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="ShieldIcon1"><Viewbox Stretch="Uniform"><Canvas Width="15" Height="15">
        <Path Data="M7.5 1.875L12.5 3.75V7.5C12.5 10.625 7.5 13.125 7.5 13.125C7.5 13.125 2.5 10.625 2.5 7.5V3.75L7.5 1.875Z" Stroke="#647C98" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M5 7.5L6.875 9.375L10 5.625" Stroke="#647C98" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="CloseIcon"><Viewbox Stretch="Uniform"><Canvas Width="17" Height="17">
        <Path Data="M4.25 4.25L12.75 12.75M4.25 12.75L12.75 4.25" Stroke="#8190A3" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="GridIcon"><Viewbox Stretch="Uniform"><Canvas Width="19" Height="19">
        <Path Data="M3.95833 2.375H6.33333C7.20778 2.375 7.91667 3.08388 7.91667 3.95833V6.33333C7.91667 7.20778 7.20778 7.91667 6.33333 7.91667H3.95833C3.08388 7.91667 2.375 7.20778 2.375 6.33333V3.95833C2.375 3.08388 3.08388 2.375 3.95833 2.375Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M12.6667 2.375H15.0417C15.9161 2.375 16.625 3.08388 16.625 3.95833V6.33333C16.625 7.20778 15.9161 7.91667 15.0417 7.91667H12.6667C11.7922 7.91667 11.0833 7.20778 11.0833 6.33333V3.95833C11.0833 3.08388 11.7922 2.375 12.6667 2.375Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M3.95833 11.0833H6.33333C7.20778 11.0833 7.91667 11.7922 7.91667 12.6667V15.0417C7.91667 15.9161 7.20778 16.625 6.33333 16.625H3.95833C3.08388 16.625 2.375 15.9161 2.375 15.0417V12.6667C2.375 11.7922 3.08388 11.0833 3.95833 11.0833Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M12.6667 11.0833H15.0417C15.9161 11.0833 16.625 11.7922 16.625 12.6667V15.0417C16.625 15.9161 15.9161 16.625 15.0417 16.625H12.6667C11.7922 16.625 11.0833 15.9161 11.0833 15.0417V12.6667C11.0833 11.7922 11.7922 11.0833 12.6667 11.0833Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="DiskIcon"><Viewbox Stretch="Uniform"><Canvas Width="19" Height="19">
        <Path Data="M4.75 3.95833H14.25C15.5617 3.95833 16.625 5.02166 16.625 6.33333V12.6667C16.625 13.9783 15.5617 15.0417 14.25 15.0417H4.75C3.43832 15.0417 2.375 13.9783 2.375 12.6667V6.33333C2.375 5.02166 3.43832 3.95833 4.75 3.95833Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M2.375 10.2917H16.625M12.6667 12.6667H14.25" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="FolderIcon"><Viewbox Stretch="Uniform"><Canvas Width="19" Height="19">
        <Path Data="M2.375 6.33333V4.75C2.375 4.33007 2.54181 3.92735 2.83875 3.63041C3.13568 3.33348 3.53841 3.16667 3.95833 3.16667H7.91667L9.5 5.54167H15.0417C15.4616 5.54167 15.8643 5.70848 16.1613 6.00541C16.4582 6.30235 16.625 6.70507 16.625 7.125V14.25C16.625 14.6699 16.4582 15.0727 16.1613 15.3696C15.8643 15.6665 15.4616 15.8333 15.0417 15.8333H3.95833C3.53841 15.8333 3.13568 15.6665 2.83875 15.3696C2.54181 15.0727 2.375 14.6699 2.375 14.25V6.33333Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="FileIcon"><Viewbox Stretch="Uniform"><Canvas Width="18" Height="18">
        <Path Data="M4.5 2.25H10.5L14.25 6V15.75H4.5V2.25Z" Stroke="#8198B3" StrokeThickness="1.2" StrokeLineJoin="Round"/>
        <Path Data="M10.5 2.25V6.75H14.25M6.75 10.5H12M6.75 12.75H10.5" Stroke="#8198B3" StrokeThickness="1.2" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="AppsIcon"><Viewbox Stretch="Uniform"><Canvas Width="19" Height="19">
        <Path Data="M3.95833 2.375H6.33333C7.20778 2.375 7.91667 3.08388 7.91667 3.95833V6.33333C7.91667 7.20778 7.20778 7.91667 6.33333 7.91667H3.95833C3.08388 7.91667 2.375 7.20778 2.375 6.33333V3.95833C2.375 3.08388 3.08388 2.375 3.95833 2.375Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M12.6667 2.375H15.0417C15.9161 2.375 16.625 3.08388 16.625 3.95833V6.33333C16.625 7.20778 15.9161 7.91667 15.0417 7.91667H12.6667C11.7922 7.91667 11.0833 7.20778 11.0833 6.33333V3.95833C11.0833 3.08388 11.7922 2.375 12.6667 2.375Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M3.95833 11.0833H6.33333C7.20778 11.0833 7.91667 11.7922 7.91667 12.6667V15.0417C7.91667 15.9161 7.20778 16.625 6.33333 16.625H3.95833C3.08388 16.625 2.375 15.9161 2.375 15.0417V12.6667C2.375 11.7922 3.08388 11.0833 3.95833 11.0833Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M11.0833 13.4583H16.625M13.8542 10.6875V16.2292" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="ChartIcon"><Viewbox Stretch="Uniform"><Canvas Width="19" Height="19">
        <Path Data="M9.5 2.375V9.5H16.625C16.625 10.9092 16.2071 12.2867 15.4242 13.4584C14.6413 14.6301 13.5285 15.5434 12.2266 16.0826C10.9247 16.6219 9.4921 16.763 8.10998 16.4881C6.72787 16.2132 5.45831 15.5346 4.46186 14.5381C3.46542 13.5417 2.78682 12.2721 2.5119 10.89C2.23699 9.5079 2.37808 8.0753 2.91736 6.77338C3.45663 5.47146 4.36986 4.35868 5.54156 3.57578C6.71326 2.79287 8.09081 2.375 9.5 2.375Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M12.6667 3.0875C14.0771 3.78175 15.2182 4.92295 15.9125 6.33333H12.6667V3.0875Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="ClockIcon"><Viewbox Stretch="Uniform"><Canvas Width="19" Height="19">
        <Path Data="M16.625 9.5C16.625 13.435 13.435 16.625 9.5 16.625C5.56497 16.625 2.375 13.435 2.375 9.5C2.375 5.56497 5.56497 2.375 9.5 2.375C13.435 2.375 16.625 5.56497 16.625 9.5Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M9.5 5.54167V9.5L11.875 11.0833" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=ContentControl}}" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>
    <DataTemplate x:Key="LockIcon"><Viewbox Stretch="Uniform"><Canvas Width="18" Height="18">
        <Path Data="M5.25 7.5H12.75C13.5784 7.5 14.25 8.17157 14.25 9V14.25C14.25 15.0784 13.5784 15.75 12.75 15.75H5.25C4.42157 15.75 3.75 15.0784 3.75 14.25V9C3.75 8.17157 4.42157 7.5 5.25 7.5Z" Stroke="#8095AE" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
        <Path Data="M6 7.5V5.25C6 4.45435 6.31607 3.69129 6.87868 3.12868C7.44129 2.56607 8.20435 2.25 9 2.25C9.79565 2.25 10.5587 2.56607 11.1213 3.12868C11.6839 3.69129 12 4.45435 12 5.25V7.5" Stroke="#8095AE" Fill="Transparent" StrokeThickness="1.65" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
    </Canvas></Viewbox></DataTemplate>

    <DataTemplate x:Key="UpdatedPill">
      <Border Background="#8CFFFFFF" BorderBrush="#E6FFFFFF" BorderThickness="1" CornerRadius="10" Padding="12,7">
        <StackPanel Orientation="Horizontal">
          <ContentControl Width="15" Height="15" Foreground="{StaticResource Glyph}" ContentTemplate="{StaticResource ClockIcon}"/>
          <TextBlock Text="刚刚更新" Style="{StaticResource Meta}" FontSize="11" Margin="6,0,0,0" VerticalAlignment="Center"/>
        </StackPanel>
      </Border>
    </DataTemplate>
  </Window.Resources>
  <Grid Background="{StaticResource ShellWash}">
    <Grid.RowDefinitions><RowDefinition Height="52"/><RowDefinition/><RowDefinition Height="32"/></Grid.RowDefinitions>
    <Border Grid.RowSpan="3" IsHitTestVisible="False">
      <Border.Background><RadialGradientBrush Center=".70,.10" GradientOrigin=".70,.06" RadiusX=".48" RadiusY=".53">
        <GradientStop Color="#88AED8F0" Offset="0"/><GradientStop Color="#69AED8F0" Offset=".44"/><GradientStop Color="#00AED8F0" Offset="1"/>
      </RadialGradientBrush></Border.Background>
    </Border>
    <Border Background="#45FFFFFF">
      <DockPanel Margin="24,0,13,0">
        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center" shell:WindowChrome.IsHitTestVisibleInChrome="True">
          <StackPanel Orientation="Horizontal" Margin="0,0,10,0">
            <Button x:Name="VersionButton" Style="{StaticResource LinkButton}" FontSize="11" VerticalAlignment="Center"/>
            <Button x:Name="UpdateNotice" Style="{StaticResource CompactButton}" FontSize="11" Foreground="#4569BA"
                    Background="#E7EFFD" Visibility="Collapsed" VerticalAlignment="Center"/>
          </StackPanel>
          <Border Background="#8CFFFFFF" CornerRadius="10" BorderBrush="#E6FFFFFF" BorderThickness="1" Padding="12,6" Margin="0,0,18,0">
            <StackPanel Orientation="Horizontal">
              <ContentControl Width="15" Height="15" ContentTemplate="{StaticResource ShieldIcon1}"/>
              <TextBlock x:Name="AdminBadge" FontSize="11" Style="{StaticResource Meta}" Margin="6,0,0,0" VerticalAlignment="Center"/>
            </StackPanel>
          </Border>
          <Button x:Name="MinimizeButton" Style="{StaticResource WindowControl}" AutomationProperties.Name="最小化" ToolTip="最小化">
            <Path Data="M2,8 H16" Stroke="#8190A3" StrokeThickness="1.35"/>
          </Button>
          <Button x:Name="MaximizeButton" Style="{StaticResource WindowControl}" AutomationProperties.Name="最大化或还原" ToolTip="最大化或还原">
            <Path x:Name="MaximizeIcon" Data="M3,3 H14 V14 H3 Z" Stroke="#8190A3" StrokeThickness="1.35"/>
          </Button>
          <Button x:Name="CloseButton" Style="{StaticResource WindowControl}" AutomationProperties.Name="关闭" ToolTip="关闭">
            <ContentControl Width="18" Height="18" ContentTemplate="{StaticResource CloseIcon}"/>
          </Button>
        </StackPanel>
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <ContentControl Width="24" Height="24" ContentTemplate="{StaticResource ShieldIcon}"/>
          <TextBlock Text="SYSClean" FontFamily="Segoe UI" FontSize="17" FontWeight="SemiBold" Margin="10,0,0,0" VerticalAlignment="Center"/>
          <TextBlock Text="/  DESKTOP UTILITY" Style="{StaticResource Meta}" FontSize="10" Margin="12,1,0,0" VerticalAlignment="Center"/>
        </StackPanel>
      </DockPanel>
    </Border>
    <TabControl Grid.Row="1" x:Name="MainTabs" TabStripPlacement="Left">
      <TabControl.ItemContainerStyle><Style TargetType="TabItem" BasedOn="{StaticResource NavigationItem}"/></TabControl.ItemContainerStyle>
      <TabControl.Template><ControlTemplate TargetType="TabControl">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="200"/><ColumnDefinition/></Grid.ColumnDefinitions>
          <Border Background="#59F5F9FE" Padding="18,28,18,24">
            <DockPanel>
              <TextBlock DockPanel.Dock="Top" Text="工作空间" Style="{StaticResource Meta}" FontSize="11" Margin="0,0,0,10"/>
              <StackPanel DockPanel.Dock="Bottom">
                <ContentControl Width="18" Height="18" HorizontalAlignment="Left" ContentTemplate="{StaticResource LockIcon}"/>
                <TextBlock Text="你的文件，始终在本机" Style="{StaticResource Meta}" FontSize="11" Margin="0,8,0,5"/>
                <TextBlock Text="不上传 · 不打扰" Style="{StaticResource Meta}" FontSize="10"/>
              </StackPanel>
              <StackPanel IsItemsHost="True" KeyboardNavigation.TabIndex="1" VerticalAlignment="Top"/>
            </DockPanel>
          </Border>
          <ContentPresenter Grid.Column="1" Margin="32,28,32,24" ContentSource="SelectedContent"/>
        </Grid>
      </ControlTemplate></TabControl.Template>
      <TabItem x:Name="OverviewTab" Header="存储概览" Style="{StaticResource NavigationItem}">
        <TabItem.HeaderTemplate><DataTemplate><StackPanel Orientation="Horizontal"><ContentControl Width="19" Height="19" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=TabItem}}" ContentTemplate="{StaticResource GridIcon}" /><TextBlock Text="{Binding}" Margin="11,0,0,0" VerticalAlignment="Center"/></StackPanel></DataTemplate></TabItem.HeaderTemplate>
        <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="0,0,0,7">
          <StackPanel>
          <DockPanel Margin="0,0,0,22">
            <ContentControl DockPanel.Dock="Right" VerticalAlignment="Center" ContentTemplate="{StaticResource UpdatedPill}"/>
            <StackPanel>
              <TextBlock Text="存储概览" Style="{StaticResource PageTitle}"/>
              <TextBlock  Text="先看清空间，再动手清理。" Style="{StaticResource Meta}" Margin="0,6,8,0"/>
            </StackPanel>
          </DockPanel>
            <Border Style="{StaticResource GlassCard}" MinHeight="220" CornerRadius="22" Background="{StaticResource FeatureWash}" Padding="24,22" Margin="0,0,0,20">
              <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*" MinWidth="269"/><ColumnDefinition Width="1*" MaxWidth="273"/><ColumnDefinition Width="0.7*" MaxWidth="150"/></Grid.ColumnDefinitions>
                <StackPanel VerticalAlignment="Center" Margin="0,0,16,0">
                  <TextBlock Text="STORAGE AT A GLANCE" Style="{StaticResource Meta}" FontSize="10" Margin="0,0,0,12"/>
                  <TextBlock Text="给你的磁盘，留一点余地。" FontSize="23" FontWeight="Medium" Foreground="{StaticResource Ink}" TextWrapping="Wrap"/>
                  <TextBlock x:Name="OverviewCaption" Text="先预览，再决定清理哪些内容。" Style="{StaticResource Meta}" TextTrimming="None" TextWrapping="Wrap" Margin="0,7,0,12"/>
                  <WrapPanel>
                    <Button x:Name="OverviewClean" Content="查看系统盘清理  →" Margin="0,0,5,3"/>
                    <Button x:Name="OverviewRefresh" Content="刷新磁盘状态" Style="{StaticResource SecondaryButton}" Margin="0,0,0,3"/>
                  </WrapPanel>
                </StackPanel>
                <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="0,0,20,0">
                  <TextBlock Text="固定磁盘可用空间" Style="{StaticResource Meta}"/>
                  <TextBlock x:Name="OverviewFreeSpace" Text="—" FontSize="34" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}" TextTrimming="CharacterEllipsis"/>
                  <ProgressBar x:Name="OverviewUsage" Height="6" Maximum="100" Background="#DCE6F0" Foreground="#7187EE" BorderThickness="0" Margin="0,6" AutomationProperties.Name="可用空间比例"/>
                  <TextBlock x:Name="OverviewCapacity" Text="正在读取磁盘" Style="{StaticResource Meta}"/>
                </StackPanel>
                <Viewbox Grid.Column="2" StretchDirection="DownOnly" VerticalAlignment="Center">
                <Grid Width="150" Height="150">
                  <Ellipse Margin="7" Stroke="#D9E4F0" StrokeThickness="12"/>
                  <Path x:Name="OverviewRing" StrokeThickness="12" StrokeStartLineCap="Round" StrokeEndLineCap="Round">
                    <Path.Stroke><LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#40ABD9"/><GradientStop Color="#8170F2" Offset="1"/></LinearGradientBrush></Path.Stroke>
                  </Path>
                  <StackPanel HorizontalAlignment="Center" VerticalAlignment="Center">
                    <TextBlock x:Name="OverviewPercent" Text="—" FontSize="26" FontFamily="{StaticResource MetricFont}" HorizontalAlignment="Center"/>
                    <TextBlock Text="可用空间" Style="{StaticResource Meta}" FontSize="11" HorizontalAlignment="Center"/>
                  </StackPanel>
                </Grid>
                </Viewbox>
              </Grid>
            </Border>
            <DockPanel Margin="0,0,0,16">
              <TextBlock DockPanel.Dock="Right" x:Name="OverviewDiskCount" Style="{StaticResource Meta}"/>
              <TextBlock Text="我的磁盘" Style="{StaticResource CardTitle}"/>
            </DockPanel>
            <ItemsControl x:Name="OverviewDriveList" Margin="-9,0">
              <ItemsControl.ItemsPanel><ItemsPanelTemplate><UniformGrid Columns="2"/></ItemsPanelTemplate></ItemsControl.ItemsPanel>
              <ItemsControl.ItemTemplate><DataTemplate>
                <Border Style="{StaticResource GlassCard}" Height="178" CornerRadius="22" Padding="24,22" Margin="9,0,9,18">
                  <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
                    <DockPanel>
                      <TextBlock DockPanel.Dock="Right" Text="{Binding Health}" Foreground="{Binding HealthBrush}" FontSize="11" VerticalAlignment="Center"/>
                      <ContentControl Width="22" Height="22" Foreground="{StaticResource Glyph}" ContentTemplate="{StaticResource DiskIcon}" DockPanel.Dock="Left" Margin="0,0,10,0"/>
                      <TextBlock Text="{Binding Label}" Style="{StaticResource CardTitle}" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
                    </DockPanel>
                    <StackPanel Grid.Row="1" Orientation="Horizontal" VerticalAlignment="Center">
                      <TextBlock Text="{Binding Free}" FontFamily="{StaticResource MetricFont}" FontSize="27" Foreground="{StaticResource Ink}"/>
                      <TextBlock Text="{Binding Total}" Style="{StaticResource Meta}" Margin="6,0,0,4" VerticalAlignment="Bottom"/>
                    </StackPanel>
                    <Grid Grid.Row="2" Height="6"><Grid.ColumnDefinitions><ColumnDefinition Width="{Binding UsedTrack}"/><ColumnDefinition Width="{Binding FreeTrack}"/></Grid.ColumnDefinitions>
                      <Border Grid.ColumnSpan="2" Background="#DCE6F0" CornerRadius="3"/>
                      <Border Background="{Binding MeterBrush}" CornerRadius="3"/>
                    </Grid>
                    <DockPanel Grid.Row="3" Margin="0,8,0,0">
                      <Button DockPanel.Dock="Right" Tag="{Binding Root}" Content="分析空间  →" Style="{StaticResource LinkButton}" AutomationProperties.Name="{Binding ActionLabel}"/>
                      <TextBlock Text="{Binding Used}" Style="{StaticResource Meta}" FontSize="11" VerticalAlignment="Center"/>
                    </DockPanel>
                  </Grid>
                </Border>
              </DataTemplate></ItemsControl.ItemTemplate>
            </ItemsControl>
            <TextBlock x:Name="OverviewEmpty" Text="没有检测到可读取的固定磁盘" Style="{StaticResource Meta}" Visibility="Collapsed" Margin="0,0,0,18"/>
            <Border Style="{StaticResource GlassCard}" Height="100" CornerRadius="22" Padding="24,16">
              <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="40"/><ColumnDefinition Width="*"/><ColumnDefinition Width="180"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                <ContentControl Width="26" Height="26" Foreground="{StaticResource Glyph}" ContentTemplate="{StaticResource ClockIcon}" HorizontalAlignment="Left" VerticalAlignment="Center"/>
                <StackPanel Grid.Column="1" VerticalAlignment="Center">
                  <TextBlock Text="上次清理，让空间更轻盈" Style="{StaticResource CardTitle}"/>
                  <TextBlock x:Name="OverviewLastDetail" Text="清理结束后会在这里显示结果。" Style="{StaticResource Meta}" TextWrapping="Wrap" Margin="0,5,8,0"/>
                </StackPanel>
                <StackPanel Grid.Column="2" VerticalAlignment="Center">
                  <TextBlock x:Name="OverviewLastAmount" Text="—" FontSize="24" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}"/>
                  <TextBlock Text="已释放空间" Style="{StaticResource Meta}"/>
                </StackPanel>
                <Button Grid.Column="3" x:Name="OverviewHistory" Content="查看清理记录  →" VerticalAlignment="Center" Style="{StaticResource SecondaryButton}"/>
              </Grid>
            </Border>
          </StackPanel>
        </ScrollViewer>
      </TabItem>
      <TabItem x:Name="SystemTab" Header="系统盘清理" Style="{StaticResource NavigationItem}">
        <TabItem.HeaderTemplate><DataTemplate><StackPanel Orientation="Horizontal"><ContentControl Width="19" Height="19" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=TabItem}}" ContentTemplate="{StaticResource DiskIcon}" /><TextBlock Text="{Binding}" Margin="11,0,0,0" VerticalAlignment="Center"/></StackPanel></DataTemplate></TabItem.HeaderTemplate>
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <DockPanel Margin="0,0,0,22">
            <ContentControl DockPanel.Dock="Right" VerticalAlignment="Center" ContentTemplate="{StaticResource UpdatedPill}"/>
            <StackPanel>
              <TextBlock Text="系统盘清理" Style="{StaticResource PageTitle}"/>
              <TextBlock  Text="只扫描可识别的内容。让每一次清理都有据可依。" Style="{StaticResource Meta}" Margin="0,6,8,0"/>
            </StackPanel>
          </DockPanel>
          <Border Grid.Row="1" Style="{StaticResource GlassCard}" Height="94" Margin="0,0,0,18">
            <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="230"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center"><TextBlock x:Name="SystemTitle" Text="系统盘" Style="{StaticResource CardTitle}"/><TextBlock x:Name="SystemFree" Text="正在读取容量…" Style="{StaticResource Meta}" Margin="0,6,0,0"/></StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <TextBlock x:Name="SystemSize" Text="—" FontSize="31" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}"/>
                <TextBlock Text="可释放" Style="{StaticResource Meta}" VerticalAlignment="Bottom" Margin="5,0,0,5"/>
              </StackPanel>
              <Button Grid.Column="2" x:Name="ScanSystemButton" Content="重新扫描" Style="{StaticResource SecondaryButton}" VerticalAlignment="Center"/>
            </Grid>
          </Border>
          <Grid Grid.Row="2" Margin="0,0,0,18">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="18"/><ColumnDefinition Width="288"/></Grid.ColumnDefinitions>
            <Border Style="{StaticResource GlassCard}" Padding="16">
              <DockPanel>
                <DockPanel DockPanel.Dock="Top" Margin="0,0,0,7">
                  <Button DockPanel.Dock="Right" x:Name="SafeSystemButton" Content="仅选安全项" IsEnabled="False" Style="{StaticResource LinkButton}"/>
                  <TextBlock Text="扫描项目" Style="{StaticResource CardTitle}" VerticalAlignment="Center"/>
                </DockPanel>
                <DataGrid x:Name="SystemGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="43"><DataGridTemplateColumn.CellTemplate><DataTemplate>
                <CheckBox HorizontalAlignment="Center" VerticalAlignment="Center" AutomationProperties.Name="{Binding Category}"
                          IsEnabled="{Binding CanClean}" IsChecked="{Binding Selected, Mode=TwoWay, UpdateSourceTrigger=PropertyChanged}"/>
              </DataTemplate></DataGridTemplateColumn.CellTemplate></DataGridTemplateColumn>
              <DataGridTextColumn Header="项目名称" Binding="{Binding Category}" Width="*" MinWidth="115" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
              <DataGridTemplateColumn Header="清理等级" Width="98" CellTemplate="{StaticResource RiskListTemplate}"/>
              <DataGridTextColumn Header="可释放" Binding="{Binding SizeText}" Width="92" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
            </DataGrid.Columns>
            </DataGrid>
              </DockPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource GlassCard}">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel>
                  <TextBlock Text="项目预览" Style="{StaticResource Meta}"/>
                  <TextBlock Text="{Binding SelectedItem.Category, ElementName=SystemGrid, TargetNullValue='请选择清理项目', FallbackValue='请选择清理项目'}" FontSize="20" FontWeight="Medium" Foreground="{StaticResource Ink}" TextWrapping="Wrap" Margin="0,12,0,9"/>
                  <ContentControl Content="{Binding SelectedItem, ElementName=SystemGrid}" ContentTemplate="{StaticResource RiskTemplate}">
                    <ContentControl.Style><Style TargetType="ContentControl"><Style.Triggers><Trigger Property="HasContent" Value="False"><Setter Property="Visibility" Value="Collapsed"/></Trigger></Style.Triggers></Style></ContentControl.Style>
                  </ContentControl>
                  <TextBlock Text="匹配位置" Style="{StaticResource Meta}" Margin="0,14,0,5"/>
                  <TextBlock Text="{Binding SelectedItem.Path, ElementName=SystemGrid, TargetNullValue='选择项目后显示位置', FallbackValue='选择项目后显示位置'}" TextWrapping="Wrap" FontSize="12"/>
                  <TextBlock Text="{Binding SelectedItem.Note, ElementName=SystemGrid, TargetNullValue='安全清理项会默认勾选，受保护项目不可勾选。', FallbackValue='安全清理项会默认勾选，受保护项目不可勾选。'}" ToolTip="{Binding SelectedItem.SkippedDetails, ElementName=SystemGrid}" TextWrapping="Wrap" Foreground="{StaticResource Muted}" Margin="0,12,0,12"/>
                  <TextBlock Text="{Binding SelectedItem.FileCount, ElementName=SystemGrid, StringFormat='匹配文件 · {0}', TargetNullValue='无文件样本'}" Style="{StaticResource Meta}" Margin="0,0,0,4"/>
                  <ItemsControl ItemsSource="{Binding SelectedItem.SampleNames, ElementName=SystemGrid}" ItemTemplate="{StaticResource PreviewSampleName}" Margin="0,0,0,6"/>
                  <Button x:Name="PreviewSystemButton" Content="查看文件样本  ↗" IsEnabled="False" Style="{StaticResource LinkButton}" HorizontalAlignment="Left" Margin="-7,0,0,0"/>
                </StackPanel>
              </ScrollViewer>
            </Border>
          </Grid>
          <Border Grid.Row="3" Style="{StaticResource GlassCard}" Padding="20,11" MinHeight="64">
            <DockPanel>
              <Button DockPanel.Dock="Right" x:Name="CleanSystemButton" Content="预览并清理  →"/>
              <TextBlock x:Name="SystemSelection" Foreground="{StaticResource Accent}" VerticalAlignment="Center" FontSize="15" TextTrimming="CharacterEllipsis"
                         Margin="0,0,10,0" ToolTip="{Binding Text, RelativeSource={RelativeSource Self}}"/>
            </DockPanel>
          </Border>
        </Grid>
      </TabItem>
      <TabItem x:Name="OtherTab" Header="其他磁盘" Style="{StaticResource NavigationItem}">
        <TabItem.HeaderTemplate><DataTemplate><StackPanel Orientation="Horizontal"><ContentControl Width="19" Height="19" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=TabItem}}" ContentTemplate="{StaticResource FolderIcon}" /><TextBlock Text="{Binding}" Margin="11,0,0,0" VerticalAlignment="Center"/></StackPanel></DataTemplate></TabItem.HeaderTemplate>
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <DockPanel Margin="0,0,0,22">
            <ContentControl DockPanel.Dock="Right" VerticalAlignment="Center" ContentTemplate="{StaticResource UpdatedPill}"/>
            <StackPanel>
              <TextBlock Text="其他磁盘清理" Style="{StaticResource PageTitle}"/>
              <TextBlock  Text="先选择磁盘，再检查可以清理的位置。" Style="{StaticResource Meta}" Margin="0,6,8,0"/>
            </StackPanel>
          </DockPanel>
          <Border Grid.Row="1" Style="{StaticResource GlassCard}" Height="94" Margin="0,0,0,18">
            <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="230"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" HorizontalAlignment="Left">
                <ComboBox x:Name="DriveCombo" Height="29" MinWidth="134" MaxWidth="205" DisplayMemberPath="Display"
                          SelectedValuePath="Root" AutomationProperties.Name="选择其他磁盘" Background="Transparent" BorderBrush="Transparent"
                          FontSize="14" FontWeight="Medium"/>
                <TextBlock Text="仅检查回收站与磁盘根目录 Temp / Tmp" Style="{StaticResource Meta}" Margin="10,1,0,0"/>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <TextBlock x:Name="OtherSize" Text="—" FontSize="31" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}"/>
                <TextBlock Text="可释放" Style="{StaticResource Meta}" VerticalAlignment="Bottom" Margin="5,0,0,5"/>
              </StackPanel>
              <Button Grid.Column="2" x:Name="ScanOtherButton" Content="重新扫描" Style="{StaticResource SecondaryButton}" VerticalAlignment="Center"/>
            </Grid>
          </Border>
          <Grid Grid.Row="2" Margin="0,0,0,18">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="18"/><ColumnDefinition Width="288"/></Grid.ColumnDefinitions>
            <Border Style="{StaticResource GlassCard}" Padding="16">
              <DockPanel>
                <DockPanel DockPanel.Dock="Top" Margin="0,0,0,7">
                  <Button DockPanel.Dock="Right" x:Name="SafeOtherButton" Content="仅选安全项" IsEnabled="False" Style="{StaticResource LinkButton}"/>
                  <TextBlock Text="扫描项目" Style="{StaticResource CardTitle}" VerticalAlignment="Center"/>
                </DockPanel>
                <DataGrid x:Name="OtherGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="43"><DataGridTemplateColumn.CellTemplate><DataTemplate>
                <CheckBox HorizontalAlignment="Center" VerticalAlignment="Center" AutomationProperties.Name="{Binding Category}"
                          IsEnabled="{Binding CanClean}" IsChecked="{Binding Selected, Mode=TwoWay, UpdateSourceTrigger=PropertyChanged}"/>
              </DataTemplate></DataGridTemplateColumn.CellTemplate></DataGridTemplateColumn>
              <DataGridTextColumn Header="项目名称" Binding="{Binding Category}" Width="*" MinWidth="115" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
              <DataGridTemplateColumn Header="清理等级" Width="98" CellTemplate="{StaticResource RiskListTemplate}"/>
              <DataGridTextColumn Header="可释放" Binding="{Binding SizeText}" Width="92" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
            </DataGrid.Columns>
            </DataGrid>
              </DockPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource GlassCard}">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel>
                  <TextBlock Text="项目预览" Style="{StaticResource Meta}"/>
                  <TextBlock Text="{Binding SelectedItem.Category, ElementName=OtherGrid, TargetNullValue='请选择清理项目', FallbackValue='请选择清理项目'}" FontSize="20" FontWeight="Medium" Foreground="{StaticResource Ink}" TextWrapping="Wrap" Margin="0,12,0,9"/>
                  <ContentControl Content="{Binding SelectedItem, ElementName=OtherGrid}" ContentTemplate="{StaticResource RiskTemplate}">
                    <ContentControl.Style><Style TargetType="ContentControl"><Style.Triggers><Trigger Property="HasContent" Value="False"><Setter Property="Visibility" Value="Collapsed"/></Trigger></Style.Triggers></Style></ContentControl.Style>
                  </ContentControl>
                  <TextBlock Text="匹配位置" Style="{StaticResource Meta}" Margin="0,14,0,5"/>
                  <TextBlock Text="{Binding SelectedItem.Path, ElementName=OtherGrid, TargetNullValue='选择项目后显示位置', FallbackValue='选择项目后显示位置'}" TextWrapping="Wrap" FontSize="12"/>
                  <TextBlock Text="{Binding SelectedItem.Note, ElementName=OtherGrid, TargetNullValue='安全清理项会默认勾选，受保护项目不可勾选。', FallbackValue='安全清理项会默认勾选，受保护项目不可勾选。'}" ToolTip="{Binding SelectedItem.SkippedDetails, ElementName=OtherGrid}" TextWrapping="Wrap" Foreground="{StaticResource Muted}" Margin="0,12,0,12"/>
                  <TextBlock Text="{Binding SelectedItem.FileCount, ElementName=OtherGrid, StringFormat='匹配文件 · {0}', TargetNullValue='无文件样本'}" Style="{StaticResource Meta}" Margin="0,0,0,4"/>
                  <ItemsControl ItemsSource="{Binding SelectedItem.SampleNames, ElementName=OtherGrid}" ItemTemplate="{StaticResource PreviewSampleName}" Margin="0,0,0,6"/>
                  <Button x:Name="PreviewOtherButton" Content="查看文件样本  ↗" IsEnabled="False" Style="{StaticResource LinkButton}" HorizontalAlignment="Left" Margin="-7,0,0,0"/>
                </StackPanel>
              </ScrollViewer>
            </Border>
          </Grid>
          <Border Grid.Row="3" Style="{StaticResource GlassCard}" Padding="20,11" MinHeight="64">
            <DockPanel>
              <Button DockPanel.Dock="Right" x:Name="CleanOtherButton" Content="预览并清理  →"/>
              <TextBlock x:Name="OtherSelection" Foreground="{StaticResource Accent}" VerticalAlignment="Center" FontSize="15" TextTrimming="CharacterEllipsis"
                         Margin="0,0,10,0" ToolTip="{Binding Text, RelativeSource={RelativeSource Self}}"/>
            </DockPanel>
          </Border>
        </Grid>
      </TabItem>
      <TabItem x:Name="AppsTab" Header="软件管理" Style="{StaticResource NavigationItem}">
        <TabItem.HeaderTemplate><DataTemplate><StackPanel Orientation="Horizontal"><ContentControl Width="19" Height="19" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=TabItem}}" ContentTemplate="{StaticResource AppsIcon}" /><TextBlock Text="{Binding}" Margin="11,0,0,0" VerticalAlignment="Center"/></StackPanel></DataTemplate></TabItem.HeaderTemplate>
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <DockPanel Margin="0,0,0,22">
            <ContentControl DockPanel.Dock="Right" VerticalAlignment="Center" ContentTemplate="{StaticResource UpdatedPill}"/>
            <StackPanel>
              <TextBlock Text="软件管理" Style="{StaticResource PageTitle}"/>
              <TextBlock  Text="查看已安装软件，通过官方卸载程序安全移除。" Style="{StaticResource Meta}" Margin="0,6,8,0"/>
            </StackPanel>
          </DockPanel>
          <DockPanel Grid.Row="1" Margin="0,0,0,18">
            <Button DockPanel.Dock="Right" x:Name="RefreshAppsButton" Content="刷新列表" Style="{StaticResource SecondaryButton}"/>
            <Border DockPanel.Dock="Left" Width="440" Height="44" Style="{StaticResource SearchShell}">
              <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="21"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                <TextBlock Text="⌕" FontSize="18" VerticalAlignment="Center" Foreground="{StaticResource Muted}"/>
                <Grid Grid.Column="1">
                  <TextBox x:Name="AppSearchBox" Background="Transparent" BorderThickness="0" Padding="0" VerticalContentAlignment="Center" Foreground="{StaticResource Ink}" CaretBrush="{StaticResource Ink}" AutomationProperties.Name="搜索名称或发布者"/>
                  <TextBlock Text="搜索软件名称或发布者"><TextBlock.Style><Style TargetType="TextBlock" BasedOn="{StaticResource SearchHint}">
                    <Style.Triggers><DataTrigger Binding="{Binding Text, ElementName=AppSearchBox}" Value=""><Setter Property="Visibility" Value="Visible"/></DataTrigger></Style.Triggers>
                  </Style></TextBlock.Style></TextBlock>
                </Grid>
                <Button Grid.Column="2" x:Name="ClearAppSearchButton" Content="×" AutomationProperties.Name="清空软件搜索" Visibility="Collapsed" Style="{StaticResource LinkButton}"/>
              </Grid>
            </Border>
            <TextBlock x:Name="AppCount" Text="正在准备软件列表…" Style="{StaticResource Meta}" VerticalAlignment="Center" Margin="12,0,4,0"/>
          </DockPanel>
          <Grid Grid.Row="2"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="20"/><ColumnDefinition Width="300"/></Grid.ColumnDefinitions>
            <Border Style="{StaticResource GlassCard}" Padding="22,20">
              <DockPanel>
                <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                  <Button DockPanel.Dock="Right" x:Name="SortAppsButton" Content="名称 ↓" Style="{StaticResource LinkButton}" AutomationProperties.Name="按软件名称排序"/>
                  <TextBlock Text="已安装软件" Style="{StaticResource CardTitle}" VerticalAlignment="Center"/>
                </DockPanel>
                <Grid>
                  <DataGrid x:Name="AppsGrid" IsReadOnly="True" RowHeight="65" HeadersVisibility="None">
                    <DataGrid.Columns>
                      <DataGridTemplateColumn Width="*" SortMemberPath="Name">
                        <DataGridTemplateColumn.CellTemplate><DataTemplate>
                          <DockPanel>
                            <Border DockPanel.Dock="Left" Width="39" Height="39" CornerRadius="10" Background="#DFEBFA" Padding="8" Margin="0,0,12,0" VerticalAlignment="Center">
                              <ContentControl Width="22" Height="22" Foreground="#5579E8" ContentTemplate="{StaticResource AppsIcon}" />
                            </Border>
                            <StackPanel VerticalAlignment="Center">
                              <TextBlock Text="{Binding Name}" FontWeight="Medium" TextTrimming="CharacterEllipsis"/>
                              <TextBlock Text="{Binding Publisher}" Style="{StaticResource Meta}" Margin="0,3,0,0"/>
                            </StackPanel>
                          </DockPanel>
                        </DataTemplate></DataGridTemplateColumn.CellTemplate>
                      </DataGridTemplateColumn>
                      <DataGridTextColumn Binding="{Binding SizeText}" Width="87" ElementStyle="{StaticResource GridText}"/>
                    </DataGrid.Columns>
                  </DataGrid>
                  <TextBlock x:Name="AppEmpty" Text="没有符合搜索条件的软件" HorizontalAlignment="Center" VerticalAlignment="Center"
                             Foreground="{StaticResource Muted}" Visibility="Collapsed" IsHitTestVisible="False"/>
                </Grid>
              </DockPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource GlassCard}" Padding="22,20">
              <DockPanel>
                <StackPanel DockPanel.Dock="Bottom" Margin="0,10,0,0">
                  <TextBlock x:Name="AppActionHint" Style="{StaticResource Meta}" TextTrimming="None" TextWrapping="Wrap" Margin="0,0,0,8"/>
                  <Button x:Name="LeftoversButton" Content="检查卸载残留  →" Margin="0,0,0,6" HorizontalAlignment="Left">
                    <Button.Style><Style TargetType="Button" BasedOn="{StaticResource LinkButton}">
                      <Style.Triggers><Trigger Property="IsEnabled" Value="False"><Setter Property="Visibility" Value="Collapsed"/></Trigger></Style.Triggers>
                    </Style></Button.Style>
                  </Button>
                  <Button x:Name="UninstallButton" Content="卸载所选软件  →" IsEnabled="False" Margin="0"/>
                </StackPanel>
                <ScrollViewer VerticalScrollBarVisibility="Auto">
                  <StackPanel x:Name="AppDetail">
                    <Border Width="51" Height="51" Background="#DFEBFA" CornerRadius="13" HorizontalAlignment="Left" Margin="0,0,0,12"><ContentControl Width="28" Height="28" Foreground="#5579E8" ContentTemplate="{StaticResource AppsIcon}" /></Border>
                    <TextBlock Text="{Binding SelectedItem.Name, ElementName=AppsGrid, TargetNullValue='请选择软件', FallbackValue='请选择软件'}" FontSize="21" FontWeight="Medium" Foreground="{StaticResource Ink}" TextWrapping="Wrap"/>
                    <TextBlock Text="{Binding SelectedItem.Publisher, ElementName=AppsGrid, TargetNullValue='—', FallbackValue='—'}" Style="{StaticResource Meta}" Margin="0,6,0,16"/>
                    <DockPanel Margin="0,0,0,10"><TextBlock DockPanel.Dock="Right" Text="{Binding SelectedItem.Version, ElementName=AppsGrid, TargetNullValue='—', FallbackValue='—'}" Style="{StaticResource Meta}"/><TextBlock Text="版本" Style="{StaticResource Meta}"/></DockPanel>
                    <DockPanel Margin="0,0,0,10"><TextBlock DockPanel.Dock="Right" Text="{Binding SelectedItem.SizeText, ElementName=AppsGrid, TargetNullValue='—', FallbackValue='—'}" Style="{StaticResource Meta}"/><TextBlock Text="占用空间" Style="{StaticResource Meta}"/></DockPanel>
                    <DockPanel Margin="0,0,0,10"><TextBlock DockPanel.Dock="Right" Text="{Binding SelectedItem.InstallDate, ElementName=AppsGrid, TargetNullValue='—', FallbackValue='—'}" Style="{StaticResource Meta}"/><TextBlock Text="安装日期" Style="{StaticResource Meta}"/></DockPanel>
                    <DockPanel Margin="0,0,0,10"><TextBlock DockPanel.Dock="Right" Text="{Binding SelectedItem.Scope, ElementName=AppsGrid, TargetNullValue='—', FallbackValue='—'}" Style="{StaticResource Meta}"/><TextBlock Text="安装范围" Style="{StaticResource Meta}"/></DockPanel>
                    <TextBlock Text="安装位置" Style="{StaticResource Meta}" Margin="0,6,0,5"/>
                    <TextBlock Text="{Binding SelectedItem.InstallLocation, ElementName=AppsGrid, TargetNullValue='—', FallbackValue='—'}" Style="{StaticResource Meta}" TextWrapping="Wrap" TextTrimming="None"/>
                  </StackPanel>
                </ScrollViewer>
              </DockPanel>
            </Border>
          </Grid>
        </Grid>
      </TabItem>
      <TabItem x:Name="UsageTab" Header="空间分析" Style="{StaticResource NavigationItem}">
        <TabItem.HeaderTemplate><DataTemplate><StackPanel Orientation="Horizontal"><ContentControl Width="19" Height="19" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=TabItem}}" ContentTemplate="{StaticResource ChartIcon}" /><TextBlock Text="{Binding}" Margin="11,0,0,0" VerticalAlignment="Center"/></StackPanel></DataTemplate></TabItem.HeaderTemplate>
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <DockPanel Margin="0,0,0,22">
            <ContentControl DockPanel.Dock="Right" VerticalAlignment="Center" ContentTemplate="{StaticResource UpdatedPill}"/>
            <StackPanel>
              <TextBlock Text="空间分析" Style="{StaticResource PageTitle}"/>
              <TextBlock  Text="从全局看空间，找到真正占用磁盘的内容。" Style="{StaticResource Meta}" Margin="0,6,8,0"/>
            </StackPanel>
          </DockPanel>
          <Grid Grid.Row="1" Margin="0,0,0,16"><Grid.ColumnDefinitions><ColumnDefinition Width="108"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <ComboBox x:Name="UsageDrive" Height="40" Margin="0,0,8,0" DisplayMemberPath="Display" SelectedValuePath="Root" AutomationProperties.Name="要分析的磁盘"/>
            <Border Grid.Column="1" Style="{StaticResource SearchShell}" Height="42">
              <DockPanel>
                <Button DockPanel.Dock="Left" x:Name="UsageRootButton" Content="此电脑  /" IsEnabled="False" Style="{StaticResource LinkButton}" AutomationProperties.Name="返回盘根目录" Margin="-4,0,6,0"/>
                <TextBox x:Name="UsagePath" IsReadOnly="True" BorderThickness="0" Background="Transparent" Foreground="{StaticResource Ink}" VerticalContentAlignment="Center"
                         ToolTip="{Binding Text, RelativeSource={RelativeSource Self}}" AutomationProperties.Name="当前分析路径"/>
              </DockPanel>
            </Border>
            <Button Grid.Column="2" x:Name="UsageUpButton" Content="↑ 上一级" IsEnabled="False" Style="{StaticResource SecondaryButton}"/>
            <Button Grid.Column="3" x:Name="UsageScanButton" Content="重新分析" Style="{StaticResource SecondaryButton}"/>
          </Grid>
          <DockPanel Grid.Row="2" Margin="0,0,0,16">
            <Border DockPanel.Dock="Left" Width="334" Height="40" Background="#8CD9E4F1" CornerRadius="12" Padding="4">
              <ListBox x:Name="UsageMode" SelectedIndex="2" Background="Transparent" BorderThickness="0" ItemContainerStyle="{StaticResource ViewSegment}"
                       AutomationProperties.Name="分析结果视图" FlowDirection="LeftToRight">
                <ListBox.ItemsPanel><ItemsPanelTemplate><Grid><Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition/><ColumnDefinition/></Grid.ColumnDefinitions></Grid></ItemsPanelTemplate></ListBox.ItemsPanel>
                <ListBoxItem Content="目录概览" Grid.Column="1"/>
                <ListBoxItem Content="大文件" Grid.Column="2"/>
                <ListBoxItem Content="空间地图"/>
              </ListBox>
            </Border>
            <TextBlock x:Name="UsageSummary" Text="选择磁盘，查看文件和文件夹占用。" Style="{StaticResource Meta}" Margin="10,0,0,0" HorizontalAlignment="Right" VerticalAlignment="Center"/>
          </DockPanel>
          <Grid Grid.Row="3"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="18"/><ColumnDefinition Width="272"/></Grid.ColumnDefinitions>
            <Border Style="{StaticResource GlassCard}">
              <DockPanel>
                <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                  <Button DockPanel.Dock="Right" x:Name="UsageFilterToggle" Content="筛选" Style="{StaticResource LinkButton}" ToolTip="筛选分析结果 (Ctrl+F)"/>
                  <TextBlock x:Name="UsageViewTitle" Text="空间地图" Style="{StaticResource CardTitle}" VerticalAlignment="Center"/>
                </DockPanel>
                <TextBlock DockPanel.Dock="Bottom" x:Name="UsageVisible" Text="按文件逻辑大小统计" Style="{StaticResource Meta}" Margin="0,8,0,0"/>
                <Grid>
                  <DataGrid x:Name="UsageGrid" IsReadOnly="True">
              <DataGrid.Columns>
                <DataGridTemplateColumn Header="名称" Width="*" MinWidth="100" SortMemberPath="Name">
                  <DataGridTemplateColumn.CellTemplate><DataTemplate>
                    <DockPanel VerticalAlignment="Center">
                      <ContentControl DockPanel.Dock="Left" Width="16" Height="16" Margin="0,0,9,0" Foreground="{StaticResource Glyph}">
                        <ContentControl.Style><Style TargetType="ContentControl">
                          <Setter Property="ContentTemplate" Value="{StaticResource FileIcon}"/>
                          <Style.Triggers><DataTrigger Binding="{Binding IsDirectory}" Value="True"><Setter Property="ContentTemplate" Value="{StaticResource FolderIcon}"/></DataTrigger></Style.Triggers>
                        </Style></ContentControl.Style>
                      </ContentControl>
                      <TextBlock Text="{Binding Name}" Style="{StaticResource GridText}" ToolTip="{Binding Path}"/>
                    </DockPanel>
                  </DataTemplate></DataGridTemplateColumn.CellTemplate>
                </DataGridTemplateColumn>
                <DataGridTextColumn Header="大小" Binding="{Binding SizeText}" SortMemberPath="Bytes" Width="82" ElementStyle="{StaticResource GridText}"/>
                <DataGridTemplateColumn Header="占比" Width="135" SortMemberPath="Share">
                  <DataGridTemplateColumn.CellTemplate><DataTemplate>
                    <Grid VerticalAlignment="Center">
                      <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="55"/></Grid.ColumnDefinitions>
                      <ProgressBar Height="5" Value="{Binding Share, Mode=OneWay}" Maximum="100" Background="#DCE6F3" Foreground="#8EACE1" BorderThickness="0"/>
                      <TextBlock Grid.Column="1" Text="{Binding ShareText}" Margin="6,0,0,0" VerticalAlignment="Center"/>
                    </Grid>
                  </DataTemplate></DataGridTemplateColumn.CellTemplate>
                </DataGridTemplateColumn>
                <DataGridTextColumn Header="修改日期" Binding="{Binding Modified, StringFormat={}{0:yyyy/MM/dd}}" Width="126" SortMemberPath="Modified">
                  <DataGridTextColumn.ElementStyle><Style TargetType="TextBlock" BasedOn="{StaticResource GridText}">
                    <Setter Property="ToolTip" Value="{Binding Path}"/>
                  </Style></DataGridTextColumn.ElementStyle>
                </DataGridTextColumn>
              </DataGrid.Columns>
              </DataGrid>
                  <Canvas x:Name="UsageMap" Background="#08FFFFFF" ClipToBounds="True" Visibility="Collapsed" AutomationProperties.Name="磁盘空间地图"/>
                  <TextBlock x:Name="UsageEmpty" Text="点击「重新分析」开始" HorizontalAlignment="Center" VerticalAlignment="Center" Foreground="{StaticResource Muted}" IsHitTestVisible="False"/>
                </Grid>
              </DockPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource GlassCard}">
              <DockPanel>
                <StackPanel DockPanel.Dock="Bottom" Margin="0,12,0,0">
                  <Button x:Name="UsageEnterButton" Content="进入所选目录  →" IsEnabled="False" Style="{StaticResource SecondaryButton}" HorizontalAlignment="Left" Margin="0,0,0,4"/>
                  <Button x:Name="UsageExplorerButton" Content="打开所在位置  ↗" IsEnabled="False" Style="{StaticResource LinkButton}" HorizontalAlignment="Left" Margin="-7,0,0,0"/>
                </StackPanel>
                <ScrollViewer VerticalScrollBarVisibility="Auto">
                  <StackPanel>
                    <TextBlock Text="所选项目" Style="{StaticResource Meta}"/>
                    <TextBlock Text="{Binding SelectedItem.Name, ElementName=UsageGrid, TargetNullValue='请选择项目', FallbackValue='请选择项目'}" TextWrapping="Wrap" FontSize="20" FontWeight="Medium" Foreground="{StaticResource Ink}" Margin="0,10,0,8"/>
                    <TextBlock Text="{Binding SelectedItem.SizeText, ElementName=UsageGrid}" FontSize="28" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}"/>
                    <TextBlock Text="{Binding SelectedItem.Path, ElementName=UsageGrid}" TextWrapping="Wrap" Style="{StaticResource Meta}" TextTrimming="None" Margin="0,8"/>
                    <TextBlock Text="{Binding SelectedItem.ShareText, ElementName=UsageGrid, StringFormat='占已统计空间 {0}'}" Style="{StaticResource Meta}" Margin="0,0,0,6"/>
                    <TextBlock Text="{Binding SelectedItem.ScanNote, ElementName=UsageGrid}" TextWrapping="Wrap" Style="{StaticResource Meta}" TextTrimming="None" Margin="0,0,0,10"/>
                    <StackPanel x:Name="UsageSearchPanel" Margin="0,8,0,0" Visibility="Collapsed">
              <Border Width="181" Height="36" HorizontalAlignment="Left" Style="{StaticResource SearchShell}">
                <Grid>
                  <TextBox x:Name="UsageFilter" BorderThickness="0" Background="Transparent" Foreground="{StaticResource Ink}"
                           CaretBrush="{StaticResource Ink}" VerticalContentAlignment="Center" AutomationProperties.Name="筛选分析结果"/>
                  <TextBlock Text="筛选分析结果"><TextBlock.Style><Style TargetType="TextBlock" BasedOn="{StaticResource SearchHint}">
                    <Style.Triggers><DataTrigger Binding="{Binding Text, ElementName=UsageFilter}" Value=""><Setter Property="Visibility" Value="Visible"/></DataTrigger></Style.Triggers>
                  </Style></TextBlock.Style></TextBlock>
                </Grid>
              </Border>
              <ComboBox x:Name="UsageKind" Width="181" Height="32" HorizontalAlignment="Left" SelectedIndex="0" Margin="0,6,0,0" AutomationProperties.Name="按项目类型筛选">
                <ComboBoxItem Content="全部类型"/>
                <ComboBoxItem Content="文件夹"/>
                <ComboBoxItem Content="文件"/>
              </ComboBox>
                    </StackPanel>
                  </StackPanel>
                </ScrollViewer>
              </DockPanel>
            </Border>
          </Grid>
          <Border Grid.Row="4" x:Name="UsageProgressPanel" Style="{StaticResource GlassCard}" Padding="20,9" Margin="0,12,0,0" Visibility="Collapsed">
            <DockPanel>
              <Button DockPanel.Dock="Right" x:Name="UsageCancelButton" Content="取消分析" Style="{StaticResource CompactButton}"/>
              <ProgressBar DockPanel.Dock="Right" x:Name="UsageProgressMeter" Width="208" Height="5" Margin="12,0" Background="#DCE6F3" Foreground="#7187EE" BorderThickness="0"/>
              <TextBlock x:Name="UsageProgressPath" VerticalAlignment="Center" Style="{StaticResource Meta}"/>
            </DockPanel>
          </Border>
        </Grid>
      </TabItem>
      <TabItem x:Name="HistoryTab" Header="清理记录" Style="{StaticResource NavigationItem}">
        <TabItem.HeaderTemplate><DataTemplate><StackPanel Orientation="Horizontal"><ContentControl Width="19" Height="19" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=TabItem}}" ContentTemplate="{StaticResource ClockIcon}" /><TextBlock Text="{Binding}" Margin="11,0,0,0" VerticalAlignment="Center"/></StackPanel></DataTemplate></TabItem.HeaderTemplate>
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <DockPanel Margin="0,0,0,22">
            <Border DockPanel.Dock="Right" Background="#8CFFFFFF" BorderBrush="#E6FFFFFF" BorderThickness="1" CornerRadius="10" Padding="12,7" VerticalAlignment="Center">
              <StackPanel Orientation="Horizontal"><ContentControl Width="15" Height="15" ContentTemplate="{StaticResource LockIcon}" /><TextBlock Text="仅保存在本机" Style="{StaticResource Meta}" FontSize="11" Margin="6,0,0,0" VerticalAlignment="Center"/></StackPanel>
            </Border>
            <StackPanel>
              <TextBlock Text="清理记录" Style="{StaticResource PageTitle}"/>
              <TextBlock  Text="每一次空间释放，都有迹可循。" Style="{StaticResource Meta}" Margin="0,6,8,0"/>
            </StackPanel>
          </DockPanel>
          <Grid Grid.Row="1" Margin="0,0,0,18"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="18"/><ColumnDefinition Width="*"/><ColumnDefinition Width="18"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Border Grid.Column="0" Style="{StaticResource GlassCard}" Height="98" Padding="22,16">
              <StackPanel><TextBlock Text="累计释放空间" Style="{StaticResource Meta}"/><TextBlock x:Name="HistoryTotal" Text="—" FontSize="27" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}" Margin="0,6,0,0"/></StackPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource GlassCard}" Height="98" Padding="22,16">
              <StackPanel><TextBlock Text="记录操作" Style="{StaticResource Meta}"/><TextBlock x:Name="HistoryCountMetric" Text="—" FontSize="27" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}" Margin="0,6,0,0"/></StackPanel>
            </Border>
            <Border Grid.Column="4" Style="{StaticResource GlassCard}" Height="98" Padding="22,16">
              <StackPanel><TextBlock Text="最近一次清理" Style="{StaticResource Meta}"/><TextBlock x:Name="HistoryLatest" Text="—" FontSize="27" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}" Margin="0,6,0,0"/></StackPanel>
            </Border>
          </Grid>
          <DockPanel Grid.Row="2" Margin="0,0,0,18">
            <Button DockPanel.Dock="Right" x:Name="HistoryRefreshButton" Content="刷新" Style="{StaticResource SecondaryButton}"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
              <ComboBox x:Name="HistoryOperation" Width="115" Height="40" SelectedIndex="0" AutomationProperties.Name="筛选清理操作">
                <ComboBoxItem Content="全部操作"/><ComboBoxItem Content="系统盘清理"/><ComboBoxItem Content="其他磁盘清理"/><ComboBoxItem Content="卸载残留"/>
              </ComboBox>
              <ComboBox x:Name="HistoryState" Width="120" Height="40" SelectedIndex="0" Margin="8,0,0,0" AutomationProperties.Name="筛选清理结果">
              <ComboBoxItem Content="全部结果"/>
              <ComboBoxItem Content="无跳过或失败"/>
              <ComboBoxItem Content="有跳过或失败"/>
            </ComboBox>
            </StackPanel>
            <Border Height="40" Style="{StaticResource SearchShell}" Margin="0,0,8,0">
              <Grid><TextBox x:Name="HistoryFilter" BorderThickness="0" Background="Transparent" Foreground="{StaticResource Ink}"
                         CaretBrush="{StaticResource Ink}" VerticalContentAlignment="Center" AutomationProperties.Name="搜索操作名称或处理路径"/>
                <TextBlock Text="⌕  搜索操作或处理路径"><TextBlock.Style><Style TargetType="TextBlock" BasedOn="{StaticResource SearchHint}">
                  <Style.Triggers><DataTrigger Binding="{Binding Text, ElementName=HistoryFilter}" Value=""><Setter Property="Visibility" Value="Visible"/></DataTrigger></Style.Triggers>
                </Style></TextBlock.Style></TextBlock></Grid>
            </Border>
          </DockPanel>
          <Border Grid.Row="3" Style="{StaticResource GlassCard}" Padding="22,20">
            <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <DockPanel Margin="0,0,0,7">
                <TextBlock DockPanel.Dock="Right" x:Name="HistorySummary" Text="清理结束后会自动保存记录。" Style="{StaticResource Meta}"/>
                <TextBlock Text="最近操作" Style="{StaticResource CardTitle}"/>
              </DockPanel>
              <Grid Grid.Row="1">
                <DataGrid x:Name="HistoryGrid" IsReadOnly="True">
              <DataGrid.Columns>
                <DataGridTextColumn Header="完成时间" Binding="{Binding Time}" Width="140" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="操作" Binding="{Binding Operation}" Width="1.4*" MinWidth="94" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="路径" Binding="{Binding Entries[0].Path}" Width="2*" MinWidth="95">
                  <DataGridTextColumn.ElementStyle><Style TargetType="TextBlock" BasedOn="{StaticResource GridText}">
                    <Setter Property="Foreground" Value="{StaticResource Muted}"/><Setter Property="ToolTip" Value="{Binding Entries[0].Path}"/>
                  </Style></DataGridTextColumn.ElementStyle>
                </DataGridTextColumn>
                <DataGridTextColumn Header="释放量" Binding="{Binding SizeText}" SortMemberPath="Bytes" Width="115" ElementStyle="{StaticResource GridText}"/>
                <DataGridTextColumn Header="处理项目" Binding="{Binding Count}" Width="84" ElementStyle="{StaticResource GridText}"/>
                <DataGridTemplateColumn Header="结果" Width="75" SortMemberPath="Failures">
                  <DataGridTemplateColumn.CellTemplate><DataTemplate>
                    <TextBlock VerticalAlignment="Center">
                      <TextBlock.Style><Style TargetType="TextBlock">
                        <Setter Property="Text" Value="部分跳过"/><Setter Property="Foreground" Value="#80602B"/>
                        <Style.Triggers><DataTrigger Binding="{Binding Failures}" Value="0"><Setter Property="Text" Value="成功"/><Setter Property="Foreground" Value="#327668"/></DataTrigger></Style.Triggers>
                      </Style></TextBlock.Style>
                    </TextBlock>
                  </DataTemplate></DataGridTemplateColumn.CellTemplate>
                </DataGridTemplateColumn>
              </DataGrid.Columns>
              </DataGrid>
                <TextBlock x:Name="HistoryEmpty" Text="暂无清理记录" HorizontalAlignment="Center" VerticalAlignment="Center" Foreground="{StaticResource Muted}" IsHitTestVisible="False"/>
              </Grid>
              <Border Grid.Row="2" Background="#80FFFFFF" CornerRadius="10" Padding="10,8" Margin="0,8,0,0">
                <TextBox x:Name="HistoryDetails" Background="Transparent" BorderThickness="0" IsReadOnly="True" TextWrapping="Wrap" MaxHeight="104"
                         VerticalScrollBarVisibility="Auto" Foreground="{StaticResource Ink}" AutomationProperties.Name="清理记录明细"/>
              </Border>
            </Grid>
          </Border>
        </Grid>
      </TabItem>
    </TabControl>
    <Border Grid.Row="1" Margin="200,0,0,0" x:Name="FlowSurface" Visibility="Collapsed" Background="Transparent" Padding="32,28,32,24">
      <Grid>
        <Grid x:Name="CleanupResultPage" Visibility="Collapsed">
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition/></Grid.RowDefinitions>
          <DockPanel Margin="0,0,0,22">
            <ContentControl DockPanel.Dock="Right" VerticalAlignment="Center" ContentTemplate="{StaticResource UpdatedPill}"/>
            <StackPanel>
              <TextBlock Text="清理完成" Style="{StaticResource PageTitle}"/>
              <TextBlock Text="释放的不只是空间，也是下一次整理的开始。" Style="{StaticResource Meta}" Margin="0,6,0,0"/>
            </StackPanel>
          </DockPanel>
          <Border Grid.Row="1" Style="{StaticResource GlassCard}" Background="{StaticResource FeatureWash}" Height="290" Margin="0,0,0,18">
            <StackPanel HorizontalAlignment="Center" VerticalAlignment="Center">
              <Border Width="60" Height="60" CornerRadius="30" BorderBrush="{StaticResource PrimaryWash}" BorderThickness="1.5" HorizontalAlignment="Center">
                <Path Data="M18,30 L27,39 L43,20" Stroke="{StaticResource Accent}" StrokeThickness="2.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
              </Border>
              <TextBlock x:Name="CleanupResultTitle" FontSize="24" FontWeight="Medium" Foreground="{StaticResource Ink}" HorizontalAlignment="Center" Margin="0,12,0,8"/>
              <TextBlock x:Name="CleanupResultAmount" FontSize="44" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}" HorizontalAlignment="Center"/>
              <TextBlock x:Name="CleanupResultSummary" Style="{StaticResource Meta}" HorizontalAlignment="Center" Margin="0,8,0,12"/>
              <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
                <Button x:Name="CleanupResultBack" Content="返回存储概览" Margin="0"/>
                <Button x:Name="CleanupResultHistory" Content="查看清理记录" Style="{StaticResource SecondaryButton}" Margin="12,0,0,0"/>
              </StackPanel>
            </StackPanel>
          </Border>
          <Grid Grid.Row="2">
            <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="20"/><ColumnDefinition Width="330"/></Grid.ColumnDefinitions>
            <Border Style="{StaticResource GlassCard}">
              <DockPanel>
                <TextBlock DockPanel.Dock="Top" Text="本次处理项目" Style="{StaticResource CardTitle}" Margin="0,0,0,8"/>
                <ScrollViewer VerticalScrollBarVisibility="Auto">
                  <ItemsControl x:Name="CleanupResultItems">
                    <ItemsControl.ItemTemplate><DataTemplate>
                      <DockPanel Margin="0,0,0,7">
                        <TextBlock DockPanel.Dock="Right" Text="{Binding Size}" Style="{StaticResource Meta}"/>
                        <TextBlock Text="{Binding Label}" Style="{StaticResource Meta}" ToolTip="{Binding Path}" Margin="0,0,8,0"/>
                      </DockPanel>
                    </DataTemplate></ItemsControl.ItemTemplate>
                  </ItemsControl>
                </ScrollViewer>
              </DockPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource GlassCard}">
              <StackPanel>
                <TextBlock x:Name="CleanupResultDisk" Style="{StaticResource CardTitle}"/>
                <TextBlock x:Name="CleanupResultFree" FontSize="29" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}" Margin="0,9,0,7"/>
                <TextBlock x:Name="CleanupResultCapacity" Style="{StaticResource Meta}"/>
                <ProgressBar x:Name="CleanupResultTrack" Height="7" Foreground="#88A7E6" Background="#DEE7F3" BorderThickness="0" Margin="0,9,0,0"/>
              </StackPanel>
            </Border>
          </Grid>
        </Grid>
        <Grid x:Name="ResidualPage" Visibility="Collapsed">
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
          <DockPanel Margin="0,0,0,22">
            <ContentControl DockPanel.Dock="Right" VerticalAlignment="Center" ContentTemplate="{StaticResource UpdatedPill}"/>
            <StackPanel>
              <TextBlock Text="软件管理" Style="{StaticResource PageTitle}"/>
              <TextBlock Text="查看已安装软件，通过官方卸载程序安全移除。" Style="{StaticResource Meta}" Margin="0,6,0,0"/>
            </StackPanel>
          </DockPanel>
          <TextBlock Grid.Row="1" Text="软件管理  /  卸载残留" Style="{StaticResource Meta}" Margin="0,0,0,18"/>
          <Border Grid.Row="2" Style="{StaticResource GlassCard}" Height="94" Margin="0,0,0,18">
            <DockPanel>
              <Button DockPanel.Dock="Right" x:Name="ResidualRefresh" Content="重新检查" Style="{StaticResource SecondaryButton}" VerticalAlignment="Center"/>
              <ContentControl DockPanel.Dock="Left" Width="28" Height="28" VerticalAlignment="Center" Margin="0,0,13,0" ContentTemplate="{StaticResource ShieldIcon}"/>
              <StackPanel VerticalAlignment="Center">
                <TextBlock x:Name="ResidualTitle" Style="{StaticResource CardTitle}" TextTrimming="CharacterEllipsis"/>
                <TextBlock x:Name="ResidualSummary" Style="{StaticResource Meta}" Margin="0,6,0,0"/>
              </StackPanel>
            </DockPanel>
          </Border>
          <Grid Grid.Row="3" Margin="0,0,0,18">
            <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="20"/><ColumnDefinition Width="284"/></Grid.ColumnDefinitions>
            <Border Style="{StaticResource GlassCard}">
              <DockPanel>
                <StackPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                  <TextBlock Text="候选残留目录" Style="{StaticResource CardTitle}"/>
                  <TextBlock Text="默认不选中，请确认目录内容后再移除。" Style="{StaticResource Meta}" Foreground="#846332" Margin="0,5,0,0"/>
                </StackPanel>
                <DataGrid x:Name="ResidualGrid" RowHeight="76" HeadersVisibility="None">
                  <DataGrid.RowStyle><Style TargetType="DataGridRow" BasedOn="{StaticResource {x:Type DataGridRow}}">
                    <Setter Property="Background" Value="#A6F2F6FD"/>
                  </Style></DataGrid.RowStyle>
                  <DataGrid.Columns>
                    <DataGridTemplateColumn Width="42"><DataGridTemplateColumn.CellTemplate><DataTemplate>
                      <CheckBox HorizontalAlignment="Center" VerticalAlignment="Center" AutomationProperties.Name="{Binding Path}" IsChecked="{Binding Selected, Mode=TwoWay, UpdateSourceTrigger=PropertyChanged}"/>
                    </DataTemplate></DataGridTemplateColumn.CellTemplate></DataGridTemplateColumn>
                    <DataGridTemplateColumn Width="*"><DataGridTemplateColumn.CellTemplate><DataTemplate>
                      <StackPanel VerticalAlignment="Center">
                        <TextBlock Text="{Binding Name}" FontWeight="SemiBold" TextTrimming="CharacterEllipsis"/>
                        <TextBlock Text="{Binding Path}" Style="{StaticResource Meta}" ToolTip="{Binding Path}" Margin="0,4,0,0"/>
                      </StackPanel>
                    </DataTemplate></DataGridTemplateColumn.CellTemplate></DataGridTemplateColumn>
                    <DataGridTextColumn Width="86" Binding="{Binding SizeText}" IsReadOnly="True" ElementStyle="{StaticResource GridText}"/>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource GlassCard}">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel>
                  <TextBlock Text="清理前，再确认一下" FontSize="18" FontWeight="SemiBold" TextWrapping="Wrap"/>
                  <TextBlock Text="这些目录可能包含个人设置、扩展或用户数据。删除前请先打开检查。" Foreground="{StaticResource Muted}" TextWrapping="Wrap" Margin="0,10,0,12"/>
                  <Button x:Name="ResidualOpen" Content="打开所选目录  ↗" Style="{StaticResource LinkButton}" IsEnabled="False" HorizontalAlignment="Left" Margin="-7,0,0,0"/>
                  <TextBlock Text="本次不会处理" Style="{StaticResource CardTitle}" Margin="0,18,0,8"/>
                  <TextBlock Text="· 其他软件的共享组件&#10;· 服务、计划任务与注册表&#10;· 与软件名称不匹配的目录" FontSize="12" Foreground="{StaticResource Muted}" TextWrapping="Wrap" LineHeight="22"/>
                  <TextBlock Text="候选目录按软件名称和安装位置匹配，请打开检查。" Style="{StaticResource Meta}" Foreground="#846332" TextWrapping="Wrap" Margin="0,16,0,0"/>
                </StackPanel>
              </ScrollViewer>
            </Border>
          </Grid>
          <Border Grid.Row="4" Style="{StaticResource GlassCard}" Padding="20,11">
            <DockPanel>
              <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button x:Name="ResidualClose" Content="完成，不删除" Style="{StaticResource SecondaryButton}"/>
                <Button x:Name="ResidualRemove" Content="删除所选残留" IsEnabled="False"/>
              </StackPanel>
              <TextBlock x:Name="ResidualSelection" Style="{StaticResource Meta}" VerticalAlignment="Center"/>
            </DockPanel>
          </Border>
        </Grid>
      </Grid>
    </Border>
    <Grid Grid.Row="1" Grid.RowSpan="2" Panel.ZIndex="2" x:Name="CleanupConfirmation" Visibility="Collapsed" Background="#497287AA"
          KeyboardNavigation.TabNavigation="Cycle" KeyboardNavigation.ControlTabNavigation="Cycle">
      <Border Width="560" MinHeight="492" MaxHeight="515" Margin="0,0,0,100" Background="#F2F6FC" CornerRadius="26" Padding="30"
              HorizontalAlignment="Center" VerticalAlignment="Center">
        <Border.Effect><DropShadowEffect Color="#516383" BlurRadius="38" ShadowDepth="8" Opacity=".22"/></Border.Effect>
        <DockPanel>
          <StackPanel DockPanel.Dock="Top">
            <DockPanel>
              <Button DockPanel.Dock="Right" x:Name="CleanupConfirmClose" Style="{StaticResource LinkButton}" AutomationProperties.Name="关闭确认">
                <ContentControl Width="17" Height="17" ContentTemplate="{StaticResource CloseIcon}"/>
              </Button>
              <TextBlock Text="确认本次清理" FontSize="23" FontWeight="Medium"/>
            </DockPanel>
            <TextBlock Text="请最后检查一次。只有下列已选内容会被处理。" Style="{StaticResource Meta}" Margin="0,14,0,17"/>
            <Border Background="#D9FFFFFF" CornerRadius="14" Padding="18,13" Margin="0,0,0,10">
              <DockPanel>
                <TextBlock DockPanel.Dock="Right" x:Name="CleanupConfirmAmount" FontSize="31" FontFamily="{StaticResource MetricFont}" Foreground="{StaticResource Accent}"/>
                <TextBlock x:Name="CleanupConfirmCount" Style="{StaticResource Meta}" VerticalAlignment="Center"/>
              </DockPanel>
            </Border>
          </StackPanel>
          <StackPanel DockPanel.Dock="Bottom" Margin="0,10,0,0">
            <Border x:Name="CleanupConfirmCaution" Background="#F1EDDF" CornerRadius="13" Padding="14,10">
              <TextBlock x:Name="CleanupConfirmCautionText" Foreground="#80602B" FontSize="12" TextWrapping="Wrap"/>
            </Border>
            <TextBlock Text="正在使用或无权限的文件会跳过。受保护目录不会处理。" Style="{StaticResource Meta}" Margin="0,15,0,12"/>
            <UniformGrid Rows="1">
              <Button x:Name="CleanupConfirmCancel" Content="返回检查" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
              <Button x:Name="CleanupConfirmAccept" Content="确认清理" Margin="6,0,0,0"/>
            </UniformGrid>
          </StackPanel>
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <ItemsControl x:Name="CleanupConfirmItems">
              <ItemsControl.ItemTemplate><DataTemplate>
                <DockPanel Margin="0,5">
                  <TextBlock DockPanel.Dock="Right" Text="{Binding SizeText}" Style="{StaticResource Meta}"/>
                  <TextBlock Text="{Binding Label}" Foreground="{Binding LabelBrush}" FontSize="12" ToolTip="{Binding Path}" TextTrimming="CharacterEllipsis" Margin="0,0,8,0"/>
                </DockPanel>
              </DataTemplate></ItemsControl.ItemTemplate>
            </ItemsControl>
          </ScrollViewer>
        </DockPanel>
      </Border>
    </Grid>
    <Border Grid.Row="2" Background="#47FFFFFF">
      <Grid>
        <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <ProgressBar Grid.ColumnSpan="4" x:Name="WorkProgress" Height="3" VerticalAlignment="Top" Background="#DFE9F3" Foreground="#7187EE" BorderThickness="0" Visibility="Collapsed"/>
        <TextBlock x:Name="StatusText" Text="●  所有操作均在本机执行" Style="{StaticResource Meta}" FontSize="10" Margin="24,0,12,0" VerticalAlignment="Center"/>
        <TextBlock Grid.Column="1" x:Name="AnalysisActivity" Visibility="Collapsed" Foreground="{StaticResource Accent}" FontSize="11" VerticalAlignment="Center" Margin="0,0,8,0"/>
        <Button Grid.Column="2" x:Name="CancelScanButton" Content="取消分析" Visibility="Collapsed" VerticalAlignment="Center"
                MinHeight="26" Margin="0,0,10,0" Style="{StaticResource CompactButton}"/>
        <TextBlock Grid.Column="3" Text="Ctrl + F  搜索     ·     F5  刷新" Style="{StaticResource Meta}" FontSize="10" Margin="0,0,24,0" VerticalAlignment="Center"/>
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
$script:CleanupDecision = $null
$script:ResidualApplication = $null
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
    $dialog.Background = '#F2F6FC'; $dialog.Foreground = $window.Resources['Ink']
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
    $files.BorderBrush = '#DCE7F4'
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
        if ($systemGrid.Items.Count) { $systemGrid.SelectedIndex = 0 }
        (Find-Control 'SystemFree').Text = "已完成扫描 · $($systemGrid.Items.Count) 个项目 · 受保护项目不会被清理"
        Update-CleanupSummary $systemGrid
        $null = $script:LoadedSections.Add('SystemTab')
        Set-CleanupScanStatus '系统盘' $script:SystemTargets
    } catch { if ($Rethrow) { throw }; Set-Status '扫描失败'; [System.Windows.MessageBox]::Show($_.Exception.Message, '扫描失败', 'OK', 'Error') | Out-Null }
}

function Scan-OtherDrive([switch]$Rethrow) {
    if ($null -eq $driveCombo.SelectedValue) { return }
    try {
        Set-Status "正在扫描 $($driveCombo.SelectedValue)…"
        $script:OtherTargets = @(Invoke-UiWork { param($root) Get-SCCleanupTargets -DriveRoot $root } @([string]$driveCombo.SelectedValue))
        Set-GridItems $otherGrid $script:OtherTargets
        if ($otherGrid.Items.Count) { $otherGrid.SelectedIndex = 0 }
        Update-CleanupSummary $otherGrid
        Set-CleanupScanStatus '磁盘' $script:OtherTargets
    } catch { if ($Rethrow) { throw }; Set-Status '扫描失败'; [System.Windows.MessageBox]::Show($_.Exception.Message, '扫描失败', 'OK', 'Error') | Out-Null }
}

function Set-CleanupScanStatus([string]$Drive, [object[]]$Targets) {
    $total = 0L
    $skipped = 0
    foreach ($target in $Targets) {
        $total += $target.Bytes
        $skipped += $target.SkippedCount
    }
    $status = "$($Drive)扫描完成 · 可检查 $(ConvertTo-SizeText $total)"
    if ($skipped) { $status += " · 已跳过 $skipped 处无法读取的位置" }
    Set-Status $status
}

function Show-CleanupConfirmation([object[]]$Selected, [long]$Total) {
    $overlay = Find-Control 'CleanupConfirmation'
    $cancel = Find-Control 'CleanupConfirmCancel'
    $priorFocus = [Windows.Input.Keyboard]::FocusedElement
    $caution = @($Selected | Where-Object Risk -EQ 'Caution')
    $safe = @($Selected | Where-Object Risk -EQ 'Safe')
    (Find-Control 'CleanupConfirmItems').ItemsSource = @(
        if ($safe.Count) {
            [pscustomobject]@{
                Label = "安全清理 · $($safe.Count) 项"
                LabelBrush = '#327668'
                SizeText = ConvertTo-SizeText ([long]($safe | Measure-Object Bytes -Sum).Sum)
                Path = ($safe | ForEach-Object Category) -join '、'
            }
        }
        foreach ($item in $caution) {
            [pscustomobject]@{
                Label = "谨慎清理 · $($item.Category)"
                LabelBrush = '#80602B'
                SizeText = $item.SizeText
                Path = $item.Path
            }
        }
    )
    (Find-Control 'CleanupConfirmAmount').Text = ConvertTo-SizeText $Total
    (Find-Control 'CleanupConfirmCount').Text = "预计释放 · $($Selected.Count) 个项目"
    (Find-Control 'CleanupConfirmAccept').Content = "确认清理 $($Selected.Count) 项"
    $warning = if ($caution.Count) {
        $details = ($caution | ForEach-Object { "$($_.Category)：$($_.Note)" }) -join "`n"
        "这些内容在删除后无法恢复。`n$details"
    } else { '这些文件会被永久删除。请确认无需保留。' }
    (Find-Control 'CleanupConfirmCautionText').Text = $warning
    $decision = @{ Frame = [Windows.Threading.DispatcherFrame]::new(); Accepted = $false }
    $script:CleanupDecision = $decision
    try {
        $mainTabs.Effect = [Windows.Media.Effects.BlurEffect]::new()
        $mainTabs.Effect.Radius = 5
        $overlay.Visibility = 'Visible'
        $mainTabs.IsHitTestVisible = $false
        $overlay.UpdateLayout()
        $null = $cancel.Focus()
        Show-Transition $overlay 0.8 0 180
        [Windows.Threading.Dispatcher]::PushFrame($decision.Frame)
        return $decision.Accepted
    } finally {
        $overlay.Visibility = 'Collapsed'
        $mainTabs.Effect = $null
        $mainTabs.IsHitTestVisible = $true
        $script:CleanupDecision = $null
        if ($null -ne $priorFocus) { $null = [Windows.Input.Keyboard]::Focus($priorFocus) }
    }
}

function Hide-FlowPage {
    $surface = Find-Control 'FlowSurface'
    $surface.Visibility = 'Collapsed'
    (Find-Control 'CleanupResultPage').Visibility = 'Collapsed'
    (Find-Control 'ResidualPage').Visibility = 'Collapsed'
    $script:ResidualApplication = $null
    if ($null -ne $surface.Tag) { $surface.Tag.Visibility = 'Visible'; $surface.Tag = $null }
}

function Show-FlowPage([string]$Name) {
    $page = Find-Control $Name
    $surface = Find-Control 'FlowSurface'
    $surface.Tag = $mainTabs.SelectedItem.Content
    $mainTabs.SelectedItem.Content.Visibility = 'Hidden'
    $page.Visibility = 'Visible'
    $surface.Visibility = 'Visible'
    Show-Transition $page 0.8 3 200
}

function Show-CleanupResult([object[]]$Outcome, [long]$Released, [int]$Failures, [string]$Root, [TimeSpan]$Elapsed) {
    (Find-Control 'CleanupResultTitle').Text = if ($Failures) { '清理结束，部分项目未处理。' } else { '清理完成，空间焕新。' }
    (Find-Control 'CleanupResultAmount').Text = "约 $(ConvertTo-SizeText $Released)"
    (Find-Control 'CleanupResultSummary').Text = "$($Outcome.Count) 个项目已处理 · 跳过或失败 $Failures 项 · 用时 $([Math]::Ceiling($Elapsed.TotalSeconds)) 秒"
    (Find-Control 'CleanupResultItems').ItemsSource = @($Outcome | ForEach-Object {
        $mark = if ($_.Failures) { '·' } else { '✓' }
        [pscustomobject]@{ Label = "$mark  $($_.Name)"; Path = $_.Path; Size = ConvertTo-SizeText $_.Bytes }
    })
    $disk = Get-SCDriveInfo | Where-Object { $_.Name.TrimEnd('\') -eq $Root.TrimEnd('\') } | Select-Object -First 1
    (Find-Control 'CleanupResultDisk').Text = "$Root 清理后的可用空间"
    (Find-Control 'CleanupResultFree').Text = if ($null -ne $disk) { $disk.FreeText } else { '—' }
    (Find-Control 'CleanupResultCapacity').Text = if ($null -ne $disk) { "当前可用空间 / 总容量 $($disk.TotalText)" } else { '暂时无法读取磁盘容量' }
    (Find-Control 'CleanupResultTrack').Value = if ($null -ne $disk -and $disk.TotalBytes -gt 0) { 100.0 * $disk.FreeBytes / $disk.TotalBytes } else { 0 }
    Show-FlowPage 'CleanupResultPage'
    $null = (Find-Control 'CleanupResultBack').Focus()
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
    if (-not (Show-CleanupConfirmation $selected $total)) { Set-Status '已取消清理'; return }
    $root = if ($Grid -eq $systemGrid) { $env:SystemDrive } else { [string]$driveCombo.SelectedValue }
    $watch = [Diagnostics.Stopwatch]::StartNew()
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
    Show-CleanupResult @($outcome) $released $failures $root $watch.Elapsed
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
    $dialog.Background = '#F2F6FC'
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
    $clear = Find-Control 'ClearAppSearchButton'
    $clear.IsEnabled = $searchBox.Text.Length -gt 0
    $clear.Visibility = if ($clear.IsEnabled) { 'Visible' } else { 'Collapsed' }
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
        elseif ($null -ne $current) { '卸载将调用软件或 Windows 的卸载程序，完成后可检查候选残留目录。' }
        else { '' }
}

function Get-SelectedApplication {
    $app = $appsGrid.SelectedItem
    if ($null -eq $app) { [System.Windows.MessageBox]::Show('请先在列表中选择一个软件。', '软件管理', 'OK', 'Information') | Out-Null; return $null }
    $app
}

function Update-ResidualSelection {
    $grid = Find-Control 'ResidualGrid'
    $selected = @($grid.Items | Where-Object Selected)
    $total = if ($selected.Count) { [long]($selected | Measure-Object Bytes -Sum).Sum } else { 0L }
    (Find-Control 'ResidualSelection').Text = "已选 $($selected.Count) 个目录 · $(ConvertTo-SizeText $total)"
    (Find-Control 'ResidualRemove').IsEnabled = $selected.Count -gt 0
    (Find-Control 'ResidualOpen').IsEnabled = $null -ne $grid.SelectedItem
}

function Refresh-ResidualReview {
    $application = $script:ResidualApplication
    $page = Find-Control 'ResidualPage'
    $items = @(Invoke-UiWork { param($app) Get-SCApplicationLeftovers $app } @($application) $page)
    foreach ($item in $items) {
        $item | Add-Member -NotePropertyName Name -NotePropertyValue ([IO.Path]::GetFileName($item.Path.TrimEnd('\')))
    }
    Set-GridItems (Find-Control 'ResidualGrid') $items
    (Find-Control 'ResidualSummary').Text = if ($items.Count) {
        "发现 $($items.Count) 个候选残留目录。它们可能是配置或缓存，请逐项确认。"
    } else { '未找到候选残留目录。' }
    Update-ResidualSelection
}

function Show-LeftoverReview($Application) {
    Set-Status "正在检查 $($Application.Name) 的残留目录…"
    $script:ResidualApplication = $Application
    (Find-Control 'ResidualTitle').Text = "$($Application.Name) 已卸载"
    Refresh-ResidualReview
    Show-FlowPage 'ResidualPage'
    $null = (Find-Control 'ResidualClose').Focus()
    Set-Status '残留检查完成'
}

function Remove-ResidualSelection {
    $application = $script:ResidualApplication
    if ($null -eq $application) { return }
    $grid = Find-Control 'ResidualGrid'
    $page = Find-Control 'ResidualPage'
    $chosen = @($grid.Items | Where-Object Selected)
    if ($chosen.Count -eq 0) { return }
    $list = $chosen.Path -join "`n"
    $message = "残留目录可能含个人配置或数据。确认后会永久删除这些目录：`n`n$list"
    if (-not (Show-Confirmation $window '删除残留' $message '确认删除')) { return }
    (Find-Control 'ResidualSummary').Text = '正在删除所选目录并刷新列表…'
    try {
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
        } @(,$chosen) $page)
    } catch {
        Set-GridItems $grid @()
        Update-ResidualSelection
        (Find-Control 'ResidualSummary').Text = "删除操作中断，请重新检查：$($_.Exception.Message)"
        return
    }
    $historyNotice = Save-UiCleanupHistory "卸载残留 · $($application.Name)" $outcome
    Clear-UsageCache
    $failed = [long]($outcome | Measure-Object Failures -Sum).Sum
    try { Refresh-ResidualReview } catch {
        Set-GridItems $grid @()
        Update-ResidualSelection
        (Find-Control 'ResidualSummary').Text = "清理结束，无法刷新残留列表：$($_.Exception.Message)$historyNotice"
    }
    Refresh-DriveChoices
    Scan-SystemDrive
    if ($null -ne $driveCombo.SelectedValue) { Scan-OtherDrive }
    Set-Status "残留清理结束 · 跳过或失败 $failed 项$historyNotice"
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
        $total = if ($script:HistoryRecords.Count) { [long]($script:HistoryRecords | Measure-Object Bytes -Sum).Sum } else { 0L }
        (Find-Control 'HistoryTotal').Text = ConvertTo-SizeText $total
        (Find-Control 'HistoryCountMetric').Text = [string]$script:HistoryRecords.Count
        (Find-Control 'HistoryLatest').Text = if ($script:HistoryRecords.Count) { $script:HistoryRecords[0].SizeText } else { '—' }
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
            $operation = Find-Control 'HistoryOperation'
            $operationName = if ($record.Operation -eq '其他盘清理') { '其他磁盘清理' } else { $record.Operation }
            if ($operation.SelectedIndex -gt 0 -and -not $operationName.StartsWith([string]$operation.SelectedItem.Content, [StringComparison]::Ordinal)) { return $false }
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
    $available = $null -ne $item -and $item.Available
    $folder = $available -and $item.IsDirectory
    $enter = Find-Control 'UsageEnterButton'
    $enter.IsEnabled = $idle -and $folder
    $enter.Visibility = if ($folder) { 'Visible' } else { 'Collapsed' }
    $explorer = Find-Control 'UsageExplorerButton'
    $explorer.IsEnabled = $available
    $explorer.Visibility = if ($available) { 'Visible' } else { 'Collapsed' }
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
    $colors = '#ACC7E5','#C4C2E6','#B2C0E0','#B3D3DC','#CBD9EB','#D7DFF0'
    foreach ($box in $layout) {
        $item = $box.Item
        $tile = [Windows.Controls.Button]::new()
        $tile.Style = $window.Resources['UsageTileButton']
        $tile.Background = if ($item.Available) { $colors[$box.Index % $colors.Length] } else { '#D8DFEA' }
        $tile.Tag = $item
        if ($item.Available -and $item -eq $usageGrid.SelectedItem) {
            $script:SelectedUsageTile = $tile
            $tile.BorderBrush = $window.Resources['Accent']
        }
        $tile.Width = [Math]::Max(0, $box.Width - 5)
        $tile.Height = [Math]::Max(0, $box.Height - 5)
        $description = "$($item.Name) · $($item.SizeText)"
        if ($item.ShareText) { $description += " · $($item.ShareText)" }
        if ($item.Path) { $description += [Environment]::NewLine + $item.Path }
        $tile.ToolTip = $description
        [Windows.Automation.AutomationProperties]::SetName($tile, $description)
        $tile.IsTabStop = $tile.Width -ge 24 -and $tile.Height -ge 18
        $label = [Windows.Controls.StackPanel]::new()
        if ($tile.Width -ge 52 -and $tile.Height -ge 32) {
            $nameText = [Windows.Controls.TextBlock]::new()
            $nameText.Text = $item.Name
            $nameText.FontWeight = 'SemiBold'
            $nameText.TextTrimming = 'CharacterEllipsis'
            $null = $label.Children.Add($nameText)
            if ($tile.Width -ge 86 -and $tile.Height -ge 49) {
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
    (Find-Control 'UsageViewTitle').Text = if ($showMap) { '空间地图' } elseif ($showLargest) { '大文件排行' } else { '目录占用排行' }
    $usageGrid.Columns[2].Visibility = if ($showLargest) { 'Collapsed' } else { 'Visible' }
    $usageGrid.Columns[3].Visibility = if ($showLargest) { 'Visible' } else { 'Collapsed' }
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
    $empty.Text = if ($null -eq $script:UsageSnapshot) { '点击「重新分析」开始' }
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
    (Find-Control 'UsageProgressPanel').Visibility = 'Visible'
    (Find-Control 'AnalysisActivity').Text = "分析中 · $count 个文件"
}

function Clear-UsageCache {
    $script:UsageRevision++
    $script:UsageCache.Clear()
    if ($null -ne $script:UsageSnapshot -and $null -eq $script:AnalysisJob) {
        (Find-Control 'UsageSummary').Text = '磁盘内容已变化，点击「重新分析」更新统计。'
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
        (Find-Control 'UsageProgressPanel').Visibility = 'Collapsed'
        (Find-Control 'UsageProgressMeter').IsIndeterminate = $false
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
            Set-Status '已显示近期分析结果，点击「重新分析」可再次扫描'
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
    $cancelScanButton.Visibility = if ($mainTabs.SelectedItem.Name -eq 'UsageTab') { 'Collapsed' } else { 'Visible' }
    (Find-Control 'UsageCancelButton').IsEnabled = $true
    (Find-Control 'UsageProgressPath').Text = "正在分析 $Path"
    (Find-Control 'UsageProgressPanel').Visibility = 'Visible'
    (Find-Control 'UsageProgressMeter').IsIndeterminate = [Windows.SystemParameters]::ClientAreaAnimation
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
        [pscustomobject]@{
            Root = $_.Name; Label = "$label  $letter"; Free = $_.FreeText; Total = "可用 / $($_.TotalText)"
            Used = "$('{0:N0}' -f $percent)% 已用"
            Health = if ($low) { '空间偏紧' } else { '空间充足' }
            HealthBrush = if ($low) { '#8B662D' } else { '#367C70' }
            UsedTrack = [Windows.GridLength]::new($percent, 'Star')
            FreeTrack = [Windows.GridLength]::new(100 - $percent, 'Star')
            MeterBrush = if ($_.IsSystem) { '#7191ED' } else { '#61B4D3' }
            ActionLabel = "分析 $letter"
        }
    })
    $empty = $Drives.Count -eq 0
    (Find-Control 'OverviewDiskCount').Text = "$($Drives.Count) 个固定磁盘"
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
    $percent = (Find-Control 'OverviewUsage').Value
    (Find-Control 'OverviewPercent').Text = if ($empty) { '—' } else { '{0:N0}%' -f $percent }
    $ring = Find-Control 'OverviewRing'
    if ($percent -le 0) {
        $ring.Data = $null
    } elseif ($percent -ge 100) {
        $ring.Data = [Windows.Media.EllipseGeometry]::new([Windows.Point]::new(75,75), 62, 62)
    } else {
        $angle = $percent * 2 * [Math]::PI / 100
        $end = [Windows.Point]::new(75 + 62 * [Math]::Sin($angle), 75 - 62 * [Math]::Cos($angle))
        $arc = [Windows.Media.ArcSegment]::new($end, [Windows.Size]::new(62,62), 0, ($percent -gt 50), 'Clockwise', $true)
        $figure = [Windows.Media.PathFigure]::new()
        $figure.StartPoint = [Windows.Point]::new(75,13)
        $figure.Segments.Add($arc)
        $geometry = [Windows.Media.PathGeometry]::new()
        $geometry.Figures.Add($figure)
        $ring.Data = $geometry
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
    if ($null -ne $script:CleanupDecision) {
        $eventArgs.Cancel = $true
        $script:CleanupDecision.Frame.Continue = $false
        return
    }
    if ($script:UiWorkActive) { $eventArgs.Cancel = $true; return }
    if ($null -ne $script:AnalysisJob) {
        $eventArgs.Cancel = $true
        $script:CloseAfterAnalysis = $true
        $mainTabs.IsEnabled = $false
        Cancel-DiskUsage
    }
})
$window.Add_Closed({ $analysisTimer.Stop(); $mapResizeTimer.Stop(); $tabLoadTimer.Stop(); Stop-UninstallTracking })

(Find-Control 'AdminBadge').Text = if (Test-IsAdministrator) { '管理员权限' } else { '普通权限' }
(Find-Control 'MinimizeButton').Add_Click({ $window.WindowState = 'Minimized' })
(Find-Control 'MaximizeButton').Add_Click({
    $window.WindowState = if ($window.WindowState -eq 'Maximized') { 'Normal' } else { 'Maximized' }
})
(Find-Control 'CloseButton').Add_Click({ $window.Close() })
(Find-Control 'CleanupConfirmAccept').Add_Click({
    $script:CleanupDecision.Accepted = $true
    $script:CleanupDecision.Frame.Continue = $false
})
foreach ($name in 'CleanupConfirmCancel', 'CleanupConfirmClose') {
    (Find-Control $name).Add_Click({ $script:CleanupDecision.Frame.Continue = $false })
}
(Find-Control 'CleanupResultBack').Add_Click({ $mainTabs.SelectedItem = Find-Control 'OverviewTab' })
(Find-Control 'CleanupResultHistory').Add_Click({ $mainTabs.SelectedItem = Find-Control 'HistoryTab' })
(Find-Control 'ResidualClose').Add_Click({ Hide-FlowPage; $null = $leftoversButton.Focus() })
(Find-Control 'ResidualRefresh').Add_Click({
    try { Refresh-ResidualReview } catch { Set-Status "残留扫描失败：$($_.Exception.Message)" }
})
(Find-Control 'ResidualRemove').Add_Click({ Remove-ResidualSelection })
(Find-Control 'ResidualOpen').Add_Click({
    $item = (Find-Control 'ResidualGrid').SelectedItem
    if ($null -ne $item -and [IO.Directory]::Exists($item.Path)) {
        Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f $item.Path) | Out-Null
    } else { Set-Status '该目录已不存在，请重新检查。' }
})
$residualGrid = Find-Control 'ResidualGrid'
$residualGrid.Add_SelectionChanged({ Update-ResidualSelection })
$residualGrid.AddHandler([Windows.Controls.Primitives.ButtonBase]::ClickEvent, [Windows.RoutedEventHandler]{
    param($sender, $eventArgs)
    if ($eventArgs.OriginalSource -is [Windows.Controls.CheckBox]) { Update-ResidualSelection }
})
$window.Add_StateChanged({
    (Find-Control 'MaximizeIcon').Data = if ($window.WindowState -eq 'Maximized') {
        [Windows.Media.Geometry]::Parse('M3,6 H11 V14 H3 Z M6,6 V3 H14 V11 H11')
    } else { [Windows.Media.Geometry]::Parse('M3,3 H14 V14 H3 Z') }
})
$mainTabs.Add_SelectionChanged({
    param($sender, $eventArgs)
    if ($eventArgs.OriginalSource -eq $sender -and $null -ne $sender.SelectedItem) {
        Hide-FlowPage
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
        if ($null -ne $script:AnalysisJob) {
            $cancelScanButton.Visibility = if ($sender.SelectedItem.Name -eq 'UsageTab') { 'Collapsed' } else { 'Visible' }
        }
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
(Find-Control 'CleanOtherButton').Add_Click({ Invoke-Cleanup $otherGrid '其他磁盘清理' })
(Find-Control 'PreviewOtherButton').Add_Click({ Show-CleanupPreview $otherGrid })
(Find-Control 'SafeOtherButton').Add_Click({ Select-SafeCleanupItems $otherGrid })
(Find-Control 'RefreshAppsButton').Add_Click({ Refresh-Applications })
(Find-Control 'SortAppsButton').Add_Click({
    param($sender, $eventArgs)
    $sort = $appsGrid.Items.SortDescriptions
    $descending = $sort.Count -eq 0 -or $sort[0].Direction -eq 'Ascending'
    $direction = if ($descending) { 'Descending' } else { 'Ascending' }
    $sort.Clear()
    $sort.Add([ComponentModel.SortDescription]::new('Name', $direction))
    $sender.Content = if ($descending) { '名称 ↑' } else { '名称 ↓' }
})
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
        try { Show-LeftoverReview $script:LastUninstalled } catch { Set-Status "残留扫描失败：$($_.Exception.Message)" }
    }
})

function Refresh-DriveChoices {
    $previous = $driveCombo.SelectedValue
    $drives = @(Get-SCDriveInfo)
    Show-OverviewDrives $drives
    $system = $drives | Where-Object IsSystem | Select-Object -First 1
    if ($null -ne $system) {
        (Find-Control 'SystemTitle').Text = "系统盘 $($env:SystemDrive)"
        $systemMeta = Find-Control 'SystemFree'
        $systemMeta.ToolTip = "可用 $($system.FreeText) · 总容量 $($system.TotalText)"
        if (-not $script:LoadedSections.Contains('SystemTab')) { $systemMeta.Text = $systemMeta.ToolTip }
    }
    $otherDrives = @($drives | Where-Object { -not $_.IsSystem } | ForEach-Object {
        [pscustomobject]@{
            Root = $_.Name
            Display = if ($_.Label) { "$($_.Label) $($_.Name.TrimEnd('\'))" } else { "本地磁盘 $($_.Name.TrimEnd('\'))" }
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
    (Find-Control 'UsageSummary').Text = '点击「重新分析」查看文件和文件夹占用。'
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
(Find-Control 'HistoryOperation').Add_SelectionChanged({ Filter-CleanupHistory })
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
(Find-Control 'UsageFilterToggle').Add_Click({
    $filters = Find-Control 'UsageSearchPanel'
    $filters.Visibility = if ($filters.Visibility -eq 'Visible') { 'Collapsed' } else { 'Visible' }
    if ($filters.Visibility -eq 'Visible') { $null = $usageFilter.Focus() }
})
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
        (Find-Control 'UsageCancelButton').IsEnabled = $false
        (Find-Control 'UsageProgressPath').Text = '正在取消分析…'
        (Find-Control 'AnalysisActivity').Text = '正在取消分析…'
    }
}
$cancelScanButton.Add_Click({ Cancel-DiskUsage })
(Find-Control 'UsageCancelButton').Add_Click({ Cancel-DiskUsage })
$analysisTimer.Add_Tick({ Update-AnalysisJob })
$window.Add_PreviewKeyDown({
    param($sender, $eventArgs)
    if ($null -ne $script:CleanupDecision) {
        if ($eventArgs.Key -eq 'Escape') {
            $script:CleanupDecision.Frame.Continue = $false
            $eventArgs.Handled = $true
        }
        return
    }
    if ((Find-Control 'FlowSurface').IsVisible) {
        if ($eventArgs.Key -eq 'Escape' -and -not $script:UiWorkActive) { Hide-FlowPage; $eventArgs.Handled = $true }
        return
    }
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
        if ($page -eq 'UsageTab') { (Find-Control 'UsageSearchPanel').Visibility = 'Visible' }
        $field = switch ($page) { 'AppsTab' { $searchBox }; 'UsageTab' { $usageFilter }; 'HistoryTab' { $historyFilter } }
        if ($null -ne $field) { $null = $field.Focus(); $field.SelectAll(); $eventArgs.Handled = $true }
    }
})
$tabLoadTimer.Add_Tick({
    $tabLoadTimer.Stop()
    if ($script:UiWorkActive -or $null -ne $script:CleanupDecision) { Schedule-InitialPageLoad; return }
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

$versionButton = Find-Control 'VersionButton'
$updateNotice = Find-Control 'UpdateNotice'
$versionButton.Content = if ($AppVersion -eq [version]'0.0.0') { 'v0.0.0 · 开发版' } else { "v$AppVersion" }
$versionButton.ToolTip = '检查更新'
[Windows.Automation.AutomationProperties]::SetName($versionButton, "$($versionButton.Content)，检查更新")

function Get-NewerStableVersion([version]$Current, $Release) {
    if ($Release.draft -or $Release.prerelease -or $Release.tag_name -cnotmatch '^v\d+\.\d+\.\d+$') { return }
    $latest = $null
    if ([version]::TryParse($Release.tag_name.Substring(1), [ref]$latest) -and $latest -gt $Current) { $latest }
}

function Update-VersionNotice([version]$Version) {
    if ($null -eq $Version) {
        $updateNotice.Visibility = 'Collapsed'
        $updateNotice.Tag = $null
    } else {
        $updateNotice.Content = "新版本 v$Version  ↗"
        $updateNotice.ToolTip = '在浏览器中打开发布页'
        $updateNotice.Tag = "https://github.com/Leaves1H/SYSclean/releases/tag/v$Version"
        $updateNotice.Visibility = 'Visible'
    }
}

$script:UpdateClient = $null
$script:UpdateRequest = $null
$updateTimer = [Windows.Threading.DispatcherTimer]::new()
$updateInterval = [TimeSpan]::FromHours(4)

function Start-VersionCheck {
    if ($null -ne $script:UpdateRequest) { return }
    $updateTimer.Stop()
    try {
        if ($null -eq $script:UpdateClient) {
            Add-Type -AssemblyName System.Net.Http
            $script:UpdateClient = [Net.Http.HttpClient]::new()
            $script:UpdateClient.Timeout = [TimeSpan]::FromSeconds(10)
            $script:UpdateClient.MaxResponseContentBufferSize = 1MB
            $script:UpdateClient.DefaultRequestHeaders.UserAgent.ParseAdd('SYSClean')
        }
        $script:UpdateRequest = $script:UpdateClient.GetStringAsync('https://api.github.com/repos/Leaves1H/SYSclean/releases/latest')
        $versionButton.ToolTip = '正在检查更新…'
        $updateTimer.Interval = [TimeSpan]::FromMilliseconds(250)
        $updateTimer.Start()
    } catch {
        $versionButton.ToolTip = '暂时无法检查更新，点击重试'
        if ($script:ManualVersionCheck) { Set-Status $versionButton.ToolTip; $script:ManualVersionCheck = $false }
        $updateTimer.Interval = $updateInterval
        $updateTimer.Start()
    }
}

$script:ManualVersionCheck = $false
$versionButton.Add_Click({
    $script:ManualVersionCheck = $true
    Start-VersionCheck
})
$updateNotice.Add_Click({
    if ($updateNotice.Tag) {
        try { Start-Process -FilePath ([string]$updateNotice.Tag) }
        catch { Set-Status '无法打开更新页面' }
    }
})
$updateTimer.Add_Tick({
    $request = $script:UpdateRequest
    if ($null -eq $request) { Start-VersionCheck; return }
    if (-not $request.IsCompleted) { return }
    $updateTimer.Stop()
    $script:UpdateRequest = $null
    try {
        $release = $request.GetAwaiter().GetResult() | ConvertFrom-Json
        $newVersion = Get-NewerStableVersion $AppVersion $release
        Update-VersionNotice $newVersion
        $versionButton.ToolTip = if ($null -ne $newVersion) { "发现新版本 v$newVersion" } else { '已是最新正式版' }
    } catch {
        $versionButton.ToolTip = '暂时无法检查更新，点击重试'
    }
    if ($script:ManualVersionCheck) { Set-Status $versionButton.ToolTip; $script:ManualVersionCheck = $false }
    $updateTimer.Interval = $updateInterval
    $updateTimer.Start()
})
$window.Add_Closed({
    $updateTimer.Stop()
    if ($null -ne $script:UpdateClient) { $script:UpdateClient.Dispose() }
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
        if ($AppVersion -ne [version]'0.0.0') { Start-VersionCheck }
    })
    $window.ShowDialog() | Out-Null
}
