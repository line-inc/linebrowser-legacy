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
; EXE to launch from the Start Menu / Desktop shortcut. Set from the caller
; when the base engine binary isn't k-meleon.exe (e.g. retrozilla.exe).
!ifndef LAUNCH_EXE
  !define LAUNCH_EXE "k-meleon.exe"
!endif
Name "${APPNAME} ${VERSION}"
OutFile "${OUTNAME}"
InstallDir "$PROGRAMFILES\${APPNAME}"
RequestExecutionLevel admin

Page directory
Page instfiles

Section "Install"
  SetOutPath "$INSTDIR"
  ; On Linux makensis the forward slash + explicit directory form is what
  ; actually globs; the Windows-style "SOURCE\*" sometimes produces
  ; "no files found" on recent nsis releases.
  File /r "${SOURCE}/"
  CreateDirectory "$SMPROGRAMS\${APPNAME}"
  CreateShortcut  "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk" "$INSTDIR\${LAUNCH_EXE}"
  CreateShortcut  "$DESKTOP\${APPNAME}.lnk" "$INSTDIR\${LAUNCH_EXE}"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir /r "$INSTDIR"
  Delete "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk"
  RMDir  "$SMPROGRAMS\${APPNAME}"
  Delete "$DESKTOP\${APPNAME}.lnk"
SectionEnd
