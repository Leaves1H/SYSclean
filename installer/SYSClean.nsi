Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "WinVer.nsh"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\SYSClean"
!define SITE "https://github.com/Leaves1H/SYSclean"

Name "SYSClean ${APP_VERSION}"
OutFile "${SETUP_OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\SYSClean"
InstallDirRegKey HKCU "${UNINSTALL_KEY}" "InstallLocation"
RequestExecutionLevel user
SetCompressor /SOLID lzma

VIProductVersion "${APP_VERSION}.0"
VIAddVersionKey /LANG=2052 "ProductName" "SYSClean"
VIAddVersionKey /LANG=2052 "FileDescription" "SYSClean Windows 安装向导"
VIAddVersionKey /LANG=2052 "FileVersion" "${APP_VERSION}"
VIAddVersionKey /LANG=2052 "ProductVersion" "${APP_VERSION}"
VIAddVersionKey /LANG=2052 "LegalCopyright" "SYSClean contributors"

!define MUI_ICON "${APP_ICON}"
!define MUI_UNICON "${APP_ICON}"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "欢迎安装 SYSClean"
!define MUI_WELCOMEPAGE_TEXT "此向导会为当前用户安装 SYSClean，并创建桌面和开始菜单快捷方式。"
!define MUI_FINISHPAGE_RUN "$INSTDIR\SYSClean.exe"
!define MUI_FINISHPAGE_RUN_TEXT "打开 SYSClean"
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!define MUI_FINISHPAGE_TEXT "安装已完成。可以从桌面或开始菜单打开 SYSClean，也可以在 Windows 设置中卸载。"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "SimpChinese"

Function .onInit
  SetShellVarContext current
  ${IfNot} ${AtLeastWin10}
    MessageBox MB_ICONSTOP "SYSClean 需要 Windows 10 或 Windows 11。" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
FunctionEnd

Section "SYSClean"
  ReadRegStr $0 HKCU "${UNINSTALL_KEY}" "InstallLocation"
  ${If} $0 != ""
  ${AndIf} $0 != $INSTDIR
    MessageBox MB_ICONSTOP "请使用原安装目录 $0，或先卸载旧版再选择新目录。" /SD IDOK
    SetErrorLevel 1
    Abort
  ${ElseIf} $0 == ""
    IfFileExists "$INSTDIR\SYSClean.exe" ownership_error
    IfFileExists "$INSTDIR\Uninstall.exe" ownership_error
  ${EndIf}
  Goto install_files
ownership_error:
  MessageBox MB_ICONSTOP "这个目录已有同名文件。请选择另一个安装目录。" /SD IDOK
  SetErrorLevel 1
  Abort

install_files:
  SetOutPath "$INSTDIR"
  ClearErrors
  File /oname=SYSClean.exe "${APP_BINARY}"
  IfErrors install_error
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  IfErrors install_error
  CreateDirectory "$SMPROGRAMS\SYSClean"
  CreateDirectory "$DESKTOP"
  CreateShortCut "$SMPROGRAMS\SYSClean\SYSClean.lnk" "$INSTDIR\SYSClean.exe"
  CreateShortCut "$DESKTOP\SYSClean.lnk" "$INSTDIR\SYSClean.exe"
  IfErrors install_error
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "SYSClean"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${APP_VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "SYSClean"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\SYSClean.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "QuietUninstallString" '$\"$INSTDIR\Uninstall.exe$\" /S'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "URLInfoAbout" "${SITE}"
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
  IfErrors install_error
  Goto install_done
install_error:
  MessageBox MB_ICONSTOP "无法完成安装。请关闭 SYSClean，并检查安装目录和快捷方式目录的权限。" /SD IDOK
  SetErrorLevel 1
  Abort
install_done:
SectionEnd

Function un.onInit
  SetShellVarContext current
  ReadRegStr $0 HKCU "${UNINSTALL_KEY}" "InstallLocation"
  ${If} $0 == ""
  ${OrIf} $0 != $INSTDIR
    MessageBox MB_ICONSTOP "未能核对 SYSClean 的安装位置，卸载已停止。" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
FunctionEnd

Section "Uninstall"
  ClearErrors
  Delete "$INSTDIR\SYSClean.exe"
  IfErrors uninstall_error
  Delete "$DESKTOP\SYSClean.lnk"
  Delete "$SMPROGRAMS\SYSClean\SYSClean.lnk"
  RMDir "$SMPROGRAMS\SYSClean"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Goto uninstall_done
uninstall_error:
  MessageBox MB_ICONSTOP "无法删除程序文件。请关闭 SYSClean 后重新卸载。" /SD IDOK
  SetErrorLevel 1
  Abort
uninstall_done:
SectionEnd
