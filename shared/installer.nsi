; LineBrowser Legacy installer template.
; Invoked by per-OS build.sh with: makensis -DVERSION=... -DSOURCE=...
!define APPNAME "LineBrowser"
!define COMPANY "Line Inc."
!ifndef VERSION
  !define VERSION "1.0.7"
!endif
!ifndef SOURCE
  !define SOURCE "linebrowser"
!endif
!ifndef OUTNAME
  !define OUTNAME "${APPNAME}-${VERSION}-Setup.exe"
!endif
Name "${APPNAME} ${VERSION}"
OutFile "${OUTNAME}"
InstallDir "$PROGRAMFILES\${APPNAME}"
RequestExecutionLevel admin

Page directory
Page instfiles

Section "Install"
  SetOutPath "$INSTDIR"
  File /r "${SOURCE}\*"
  CreateDirectory "$SMPROGRAMS\${APPNAME}"
  CreateShortcut  "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk" "$INSTDIR\k-meleon.exe"
  CreateShortcut  "$DESKTOP\${APPNAME}.lnk" "$INSTDIR\k-meleon.exe"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir /r "$INSTDIR"
  Delete "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk"
  RMDir  "$SMPROGRAMS\${APPNAME}"
  Delete "$DESKTOP\${APPNAME}.lnk"
SectionEnd
