; SentinelTask Windows installer (NSIS 3, Modern UI 2).
;
; Build:  makensis -DVERSION=1.2.0 -DSRCDIR=<folder with SentinelTask.exe> -DOUTFILE=<setup.exe> installer.nsi
;
; Design choices:
; * Per-user install (%LOCALAPPDATA%\Programs\SentinelTask) — no UAC prompt,
;   same as VS Code / Discord user installers. SentinelTask itself offers
;   "Restart as administrator" when a target program needs it.
; * The uninstaller removes only the files it installed, never the folder
;   recursively, so choosing an odd install folder can't delete user data.
;   Macros and settings are kept.
; * Detects a running SentinelTask (named mutex) before replacing files.
; * Auto-update: SentinelTask runs this installer as `setup.exe /S /UPDATE`
;   (plus `/RELAUNCH` to start the new version afterwards). Update mode
;   waits for SentinelTask to close instead of asking, and keeps the
;   shortcut and file-association choices of the existing install.

; SentinelTask is x64-only, so the installer is a native 64-bit program too
; (no WOW64 registry/file redirection surprises).
Unicode true
Target amd64-unicode
ManifestDPIAware true
SetCompressor /SOLID lzma

!ifndef VERSION
  !define VERSION "1.2.0"
!endif
!ifndef SRCDIR
  !define SRCDIR "..\target\release"
!endif
!ifndef OUTFILE
  !define OUTFILE "SentinelTask-${VERSION}-setup.exe"
!endif
!ifndef DOCDIR
  !define DOCDIR ".."
!endif

!define APP       "SentinelTask"
!define EXE       "SentinelTask.exe"
!define PUBLISHER "SentinelTask contributors"
!define URL       "https://github.com/GardeniaBlow/SentinelTask"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP}"
!define REGKEY    "Software\${APP}"
!define PROGID    "SentinelTask.Macro"

Name "${APP} ${VERSION}"
OutFile "${OUTFILE}"
InstallDir "$LOCALAPPDATA\Programs\${APP}"
InstallDirRegKey HKCU "${REGKEY}" "InstallDir"
RequestExecutionLevel user
BrandingText "${APP} ${VERSION}"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${APP}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "${APP} installer"
VIAddVersionKey "CompanyName" "${PUBLISHER}"
VIAddVersionKey "LegalCopyright" "MIT License"

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "Sections.nsh"

!define MUI_ICON   "..\crates\sentineltask\assets\sentineltask.ico"
!define MUI_UNICON "..\crates\sentineltask\assets\sentineltask.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP   "wizard.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "wizard.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "header.bmp"
!define MUI_ABORTWARNING
!define MUI_COMPONENTSPAGE_SMALLDESC

!define MUI_WELCOMEPAGE_TITLE "$(ST_WELCOME_TITLE)"
!define MUI_WELCOMEPAGE_TEXT "$(ST_WELCOME_TEXT)"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "$(ST_FINISH_RUN)"
!define MUI_FINISHPAGE_LINK "$(ST_FINISH_LINK)"
!define MUI_FINISHPAGE_LINK_LOCATION "${URL}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${DOCDIR}\LICENSE"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "SimpChinese"

; ---------------------------------------------------------------------------
; Installer text (English / 简体中文). The installer picks the Windows display
; language in .onInit below.

LangString ST_WELCOME_TITLE ${LANG_ENGLISH} "Welcome to ${APP} ${VERSION} (Simplified Chinese edition)"
LangString ST_WELCOME_TITLE ${LANG_SIMPCHINESE} "欢迎安装 ${APP} ${VERSION}（简体中文版）"
LangString ST_WELCOME_TEXT ${LANG_ENGLISH} "${APP} records your mouse and keyboard and replays them exactly — a modern, reliable successor to TinyTask, unofficial Simplified Chinese fork.$\r$\n$\r$\nNo administrator rights are needed to install.$\r$\n$\r$\nDisclaimer: use this software only for lawful automation of your own mouse and keyboard on your own devices. Do not use it for online-game cheating or to bypass anti-cheat or security measures; you bear all consequences. See DISCLAIMER.md for the full text (no warranty; MIT licence).$\r$\n$\r$\nClick Next to continue."
LangString ST_WELCOME_TEXT ${LANG_SIMPCHINESE} "${APP} 录制你的鼠标和键盘并精确回放——TinyTask 的现代、可靠继任者（非官方简体中文分支）。$\r$\n$\r$\n安装无需管理员权限。$\r$\n$\r$\n免责声明：本软件仅可用于你自己设备上的合法重复操作自动化；禁止用于网络游戏作弊、绕过反作弊或安全机制等用途，由此产生的一切后果由使用者自行承担。本软件按“现状”提供、不附带任何担保，完整条款见安装目录下的 DISCLAIMER.md（MIT 许可证）。$\r$\n$\r$\n点击“下一步”继续。"
LangString ST_FINISH_RUN ${LANG_ENGLISH} "Start ${APP} now"
LangString ST_FINISH_RUN ${LANG_SIMPCHINESE} "立即运行 ${APP}"
LangString ST_FINISH_LINK ${LANG_ENGLISH} "Project page and help"
LangString ST_FINISH_LINK ${LANG_SIMPCHINESE} "项目主页与帮助"
LangString ST_RUNNING ${LANG_ENGLISH} "${APP} is running.$\r$\n$\r$\nPlease close it (stop any playback first), then click Retry."
LangString ST_RUNNING ${LANG_SIMPCHINESE} "${APP} 正在运行。$\r$\n$\r$\n请先关闭它（并停止正在进行的播放），然后点击“重试”。"
LangString ST_SHORTCUT_DESC ${LANG_ENGLISH} "Record and replay mouse and keyboard macros"
LangString ST_SHORTCUT_DESC ${LANG_SIMPCHINESE} "录制并回放鼠标键盘宏"
LangString ST_SEC_APP ${LANG_ENGLISH} "${APP} (required)"
LangString ST_SEC_APP ${LANG_SIMPCHINESE} "${APP} 主程序（必需）"
LangString ST_DESC_APP ${LANG_ENGLISH} "The ${APP} program and a Start menu shortcut."
LangString ST_DESC_APP ${LANG_SIMPCHINESE} "${APP} 主程序及开始菜单快捷方式。"
LangString ST_SEC_DESKTOP ${LANG_ENGLISH} "Desktop shortcut"
LangString ST_SEC_DESKTOP ${LANG_SIMPCHINESE} "创建桌面快捷方式"
LangString ST_DESC_DESKTOP ${LANG_ENGLISH} "Put a ${APP} shortcut on the desktop."
LangString ST_DESC_DESKTOP ${LANG_SIMPCHINESE} "在桌面放置 ${APP} 快捷方式。"
LangString ST_SEC_ASSOC ${LANG_ENGLISH} "Open .stmacro files with ${APP}"
LangString ST_SEC_ASSOC ${LANG_SIMPCHINESE} "用 ${APP} 打开 .stmacro 文件"
LangString ST_DESC_ASSOC ${LANG_ENGLISH} "Double-click a .stmacro file to open it; right-click → Play to run it."
LangString ST_DESC_ASSOC ${LANG_SIMPCHINESE} "双击 .stmacro 文件即可打开；右键 → 播放 可运行宏。"
LangString ST_SEC_REC ${LANG_ENGLISH} "Open TinyTask .rec files with ${APP}"
LangString ST_SEC_REC ${LANG_SIMPCHINESE} "用 ${APP} 打开 TinyTask .rec 文件"
LangString ST_DESC_REC ${LANG_ENGLISH} "Offer ${APP} in “Open with” for TinyTask .rec recordings."
LangString ST_DESC_REC ${LANG_SIMPCHINESE} "在 TinyTask .rec 录制的“打开方式”中提供 ${APP}。"
LangString ST_FILE_MACRO ${LANG_ENGLISH} "SentinelTask macro"
LangString ST_FILE_MACRO ${LANG_SIMPCHINESE} "SentinelTask 宏"
LangString ST_FILE_REC ${LANG_ENGLISH} "TinyTask recording"
LangString ST_FILE_REC ${LANG_SIMPCHINESE} "TinyTask 录制"
LangString ST_SHELL_PLAY ${LANG_ENGLISH} "Play with ${APP}"
LangString ST_SHELL_PLAY ${LANG_SIMPCHINESE} "用 ${APP} 播放"

; ---------------------------------------------------------------------------

!macro EnsureNotRunning UN
Function ${UN}EnsureNotRunning
  retry:
    System::Call 'kernel32::OpenMutexW(i 0x00100000, i 0, w "SentinelTask.Running") p .r0'
    ${If} $0 P<> 0
      System::Call 'kernel32::CloseHandle(p r0)'
      MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION $(ST_RUNNING) /SD IDCANCEL IDRETRY retry
      Abort
    ${EndIf}
FunctionEnd
!macroend
!insertmacro EnsureNotRunning ""
!insertmacro EnsureNotRunning "un."

Var UpdateMode
Var Relaunch

; Update mode: SentinelTask has just been asked to close; give it up to a
; minute (it finishes saving and releases held keys first).
Function WaitUntilClosed
  StrCpy $1 0
  wait:
    System::Call 'kernel32::OpenMutexW(i 0x00100000, i 0, w "SentinelTask.Running") p .r0'
    ${If} $0 P<> 0
      System::Call 'kernel32::CloseHandle(p r0)'
      IntOp $1 $1 + 1
      ${If} $1 > 240
        Abort
      ${EndIf}
      Sleep 250
      Goto wait
    ${EndIf}
  ; The program file is unlocked a moment after the process ends.
  Sleep 500
FunctionEnd

Function un.onInit
  ; Match the Windows display language (Chinese Windows → Simplified Chinese).
  System::Call 'kernel32::GetUserDefaultUILanguage() i .r0'
  IntOp $1 $0 & 0x3FF
  ${If} $1 == 0x04
    StrCpy $LANGUAGE ${LANG_SIMPCHINESE}
  ${Else}
    StrCpy $LANGUAGE ${LANG_ENGLISH}
  ${EndIf}
  Call un.EnsureNotRunning
FunctionEnd

; ---------------------------------------------------------------------------

Section "$(ST_SEC_APP)" SecApp
  SectionIn RO
  SetOutPath "$INSTDIR"
  File "${SRCDIR}\${EXE}"
  File "/oname=README.md" "${DOCDIR}\README.md"
  File "/oname=LICENSE.txt" "${DOCDIR}\LICENSE"
  File "/oname=DISCLAIMER.md" "${DOCDIR}\DISCLAIMER.md"
  WriteUninstaller "$INSTDIR\Uninstall ${APP}.exe"

  CreateShortCut "$SMPROGRAMS\${APP}.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0 \
    SW_SHOWNORMAL "" "$(ST_SHORTCUT_DESC)"

  WriteRegStr HKCU "${REGKEY}" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayName" "${APP}"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTKEY}" "Publisher" "${PUBLISHER}"
  WriteRegStr HKCU "${UNINSTKEY}" "URLInfoAbout" "${URL}"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayIcon" "$INSTDIR\${EXE},0"
  WriteRegStr HKCU "${UNINSTKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTKEY}" "UninstallString" '"$INSTDIR\Uninstall ${APP}.exe"'
  WriteRegStr HKCU "${UNINSTKEY}" "QuietUninstallString" '"$INSTDIR\Uninstall ${APP}.exe" /S'
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${UNINSTKEY}" "EstimatedSize" "$0"
SectionEnd

Section "$(ST_SEC_DESKTOP)" SecDesktop
  CreateShortCut "$DESKTOP\${APP}.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0
SectionEnd

Section "$(ST_SEC_ASSOC)" SecAssoc
  WriteRegStr HKCU "Software\Classes\.stmacro" "" "${PROGID}"
  WriteRegStr HKCU "Software\Classes\${PROGID}" "" "$(ST_FILE_MACRO)"
  WriteRegStr HKCU "Software\Classes\${PROGID}\DefaultIcon" "" "$INSTDIR\${EXE},0"
  WriteRegStr HKCU "Software\Classes\${PROGID}\shell\open\command" "" '"$INSTDIR\${EXE}" "%1"'
  WriteRegStr HKCU "Software\Classes\${PROGID}\shell\play" "" "$(ST_SHELL_PLAY)"
  WriteRegStr HKCU "Software\Classes\${PROGID}\shell\play\command" "" '"$INSTDIR\${EXE}" play "%1"'
  WriteRegStr HKCU "${REGKEY}" "AssocStmacro" "1"
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)'
SectionEnd

Section /o "$(ST_SEC_REC)" SecRec
  WriteRegStr HKCU "Software\Classes\.rec\OpenWithProgids" "${PROGID}.Rec" ""
  WriteRegStr HKCU "Software\Classes\${PROGID}.Rec" "" "$(ST_FILE_REC)"
  WriteRegStr HKCU "Software\Classes\${PROGID}.Rec\DefaultIcon" "" "$INSTDIR\${EXE},0"
  WriteRegStr HKCU "Software\Classes\${PROGID}.Rec\shell\open\command" "" '"$INSTDIR\${EXE}" "%1"'
  WriteRegStr HKCU "${REGKEY}" "AssocRec" "1"
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)'
SectionEnd

; .onInit comes after the sections so it can refer to their ids.
Function .onInit
  ; Follow the Windows display language (Chinese Windows → Simplified Chinese).
  System::Call 'kernel32::GetUserDefaultUILanguage() i .r0'
  IntOp $1 $0 & 0x3FF
  ${If} $1 == 0x04
    StrCpy $LANGUAGE ${LANG_SIMPCHINESE}
  ${Else}
    StrCpy $LANGUAGE ${LANG_ENGLISH}
  ${EndIf}

  ${GetParameters} $R0
  ClearErrors
  ${GetOptions} $R0 "/UPDATE" $R1
  ${IfNot} ${Errors}
    StrCpy $UpdateMode 1
  ${EndIf}
  ClearErrors
  ${GetOptions} $R0 "/RELAUNCH" $R1
  ${IfNot} ${Errors}
    StrCpy $Relaunch 1
  ${EndIf}

  ${If} $UpdateMode == 1
    Call WaitUntilClosed
    ; Keep what the user chose when they first installed.
    ${IfNot} ${FileExists} "$DESKTOP\${APP}.lnk"
      SectionSetFlags ${SecDesktop} 0
    ${EndIf}
    ReadRegStr $0 HKCU "${REGKEY}" "AssocStmacro"
    ${If} $0 != "1"
      SectionSetFlags ${SecAssoc} 0
    ${EndIf}
    ReadRegStr $0 HKCU "${REGKEY}" "AssocRec"
    ${If} $0 == "1"
      SectionSetFlags ${SecRec} ${SF_SELECTED}
    ${EndIf}
  ${Else}
    Call EnsureNotRunning
  ${EndIf}
FunctionEnd

Function .onInstSuccess
  ${If} $Relaunch == 1
    Exec '"$INSTDIR\${EXE}"'
  ${EndIf}
FunctionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecApp} "$(ST_DESC_APP)"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesktop} "$(ST_DESC_DESKTOP)"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecAssoc} "$(ST_DESC_ASSOC)"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecRec} "$(ST_DESC_REC)"
!insertmacro MUI_FUNCTION_DESCRIPTION_END

; ---------------------------------------------------------------------------

Section "Uninstall"
  ; Only the files we installed — never a recursive delete of the folder.
  Delete "$INSTDIR\${EXE}"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\LICENSE.txt"
  Delete "$INSTDIR\DISCLAIMER.md"
  Delete "$INSTDIR\Uninstall ${APP}.exe"
  RMDir "$INSTDIR"

  Delete "$SMPROGRAMS\${APP}.lnk"
  Delete "$DESKTOP\${APP}.lnk"

  ReadRegStr $0 HKCU "${REGKEY}" "AssocStmacro"
  ${If} $0 == "1"
    ReadRegStr $1 HKCU "Software\Classes\.stmacro" ""
    ${If} $1 == "${PROGID}"
      DeleteRegKey HKCU "Software\Classes\.stmacro"
    ${EndIf}
    DeleteRegKey HKCU "Software\Classes\${PROGID}"
  ${EndIf}
  ReadRegStr $0 HKCU "${REGKEY}" "AssocRec"
  ${If} $0 == "1"
    DeleteRegValue HKCU "Software\Classes\.rec\OpenWithProgids" "${PROGID}.Rec"
    DeleteRegKey HKCU "Software\Classes\${PROGID}.Rec"
  ${EndIf}
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)'

  DeleteRegKey HKCU "${UNINSTKEY}"
  DeleteRegKey HKCU "${REGKEY}"
  ; Your macros (Documents\SentinelTask) and settings (%APPDATA%\SentinelTask) are kept.
SectionEnd
