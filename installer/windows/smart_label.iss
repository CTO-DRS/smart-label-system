; Smart Label — Windows installer (Inno Setup 6.3+ / 7, free).
; Build (CI does this):  ISCC /DAppVersion=0.4.0 /DSourceDir=<Release folder> smart_label.iss
; Per-user install by default (no admin); the first page lets the user pick "all users".
; The setup is NOT code-signed (no paid certificate): Windows SmartScreen will warn.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\app\build\windows\x64\runner\Release"
#endif
#define AppExe "SmartLabel.exe"
#define AppIcon "..\..\app\windows\runner\resources\app_icon.ico"
#define ProgId "SmartLabel.Design"

[Setup]
AppId={{CB45D2B9-C7C1-497D-A681-F76A2D901803}
AppName=Smart Label
AppVersion={#AppVersion}
AppVerName=Smart Label {#AppVersion}
AppPublisher=cto-drs
AppPublisherURL=https://github.com/CTO-DRS/smart-label-system
AppSupportURL=https://github.com/CTO-DRS/smart-label-system/issues
AppUpdatesURL=https://github.com/CTO-DRS/smart-label-system/releases
AppCopyright=Copyright (C) 2026 cto-drs. MIT License.
VersionInfoVersion={#AppVersion}
VersionInfoProductName=Smart Label
VersionInfoDescription=Smart Label Setup
UninstallDisplayName=Smart Label – نظام الملصقات الذكي
UninstallDisplayIcon={app}\{#AppExe}
DefaultDirName={autopf}\Smart Label
DefaultGroupName=Smart Label
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog commandline
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
SetupIconFile={#AppIcon}
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
OutputDir=Output
OutputBaseFilename=SmartLabel-Setup-{#AppVersion}
ChangesAssociations=yes
CloseApplications=yes
RestartApplications=no
ShowLanguageDialog=auto
LanguageDetectionMethod=uilanguage

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
#if FileExists(AddBackslash(CompilerPath) + "Languages\Arabic.isl")
Name: "arabic"; MessagesFile: "compiler:Languages\Arabic.isl"
#else
Name: "arabic"; MessagesFile: "Arabic.isl"
#endif

[CustomMessages]
english.ShortcutName=Smart Label
arabic.ShortcutName=نظام الملصقات الذكي
english.AssocTask=Open .slabel design files with Smart Label
arabic.AssocTask=فتح ملفات التصميم ‎.slabel‎ ببرنامج نظام الملصقات الذكي
english.AssocGroup=File types:
arabic.AssocGroup=أنواع الملفات:
english.AssocDesc=Smart Label design
arabic.AssocDesc=تصميم ملصق
english.DeleteData=Also delete your designs, backups and settings?%n%n%1%n%nChoose "No" to keep them (recommended).
arabic.DeleteData=هل تريد حذف تصاميمك ونسخك الاحتياطية وإعداداتك أيضاً؟%n%n%1%n%nاختر «لا» للاحتفاظ بها (موصى به).

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "assoc"; Description: "{cm:AssocTask}"; GroupDescription: "{cm:AssocGroup}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#AppIcon}"; DestDir: "{app}"; DestName: "SmartLabel.ico"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{cm:ShortcutName}"; Filename: "{app}\{#AppExe}"; IconFilename: "{app}\SmartLabel.ico"; AppUserModelID: "cto-drs.SmartLabel"
Name: "{autodesktop}\{cm:ShortcutName}"; Filename: "{app}\{#AppExe}"; IconFilename: "{app}\SmartLabel.ico"; Tasks: desktopicon

[Registry]
; HKA = HKCU for a per-user install, HKLM for an all-users install.
Root: HKA; Subkey: "Software\Classes\.slabel"; ValueType: string; ValueName: ""; ValueData: "{#ProgId}"; Flags: uninsdeletevalue; Tasks: assoc
Root: HKA; Subkey: "Software\Classes\.slabel\OpenWithProgids"; ValueType: string; ValueName: "{#ProgId}"; ValueData: ""; Flags: uninsdeletevalue; Tasks: assoc
Root: HKA; Subkey: "Software\Classes\{#ProgId}"; ValueType: string; ValueName: ""; ValueData: "{cm:AssocDesc}"; Flags: uninsdeletekey; Tasks: assoc
Root: HKA; Subkey: "Software\Classes\{#ProgId}\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\SmartLabel.ico,0"; Tasks: assoc
Root: HKA; Subkey: "Software\Classes\{#ProgId}\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""; Tasks: assoc
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".slabel"; ValueData: ""; Flags: uninsdeletekey

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{cm:ShortcutName}}"; Flags: nowait postinstall skipifsilent

[Code]
// User data lives in Documents\SmartLabel (database, exports, backups, logs).
// It is kept on uninstall unless the user explicitly says "Yes".
// A silent uninstall never deletes it.
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  DataDir: String;
begin
  if CurUninstallStep = usPostUninstall then
  begin
    DataDir := ExpandConstant('{userdocs}\SmartLabel');
    if (not UninstallSilent) and DirExists(DataDir) then
      if SuppressibleMsgBox(FmtMessage(CustomMessage('DeleteData'), [DataDir]),
           mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDNO) = IDYES then
        DelTree(DataDir, True, True, True);
  end;
end;
