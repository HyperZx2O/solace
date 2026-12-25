; Solace — Inno Setup installer.
; Build: ISCC.exe /DAppVersion=1.0.0 tools\installer\solace.iss
; Override source dir with /DSolaceSourceDir=... (default: Flutter Release output).
#ifndef SolaceSourceDir
  #define SolaceSourceDir "..\..\apps\mobile\build\windows\x64\runner\Release"
#endif
#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

[Setup]
AppId={{7B8E3F41-2D6A-4C19-9E0B-5A0CE0010001}
AppName=Solace
AppVersion={#AppVersion}
AppPublisher=Solace contributors
DefaultDirName={autopf}\Solace
DefaultGroupName=Solace
DisableProgramGroupPage=yes
LicenseFile=..\..\LICENSE
OutputDir=..\..\apps\mobile\build\windows-local
OutputBaseFilename=Solace-Setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"; Flags: unchecked

[Files]
Source: "{#SolaceSourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Solace"; Filename: "{app}\solace.exe"
Name: "{autodesktop}\Solace"; Filename: "{app}\solace.exe"; Tasks: desktopicon

[Registry]
; solace:// deep-link handler (OAuth callback). Removed on uninstall by default.
Root: HKCU; Subkey: "Software\Classes\solace"; ValueType: string; ValueName: ""; ValueData: "URL:Solace Protocol"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\solace"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKCU; Subkey: "Software\Classes\solace\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\solace.exe"" ""%1"""

[Run]
Filename: "{app}\solace.exe"; Description: "Launch Solace"; Flags: nowait postinstall skipifsilent
