; Inno Setup script for Market POS System
; Open this file in Inno Setup Compiler and press Build > Compile (or the green Run/Compile button).
; The finished installer will be created in the "installer_output" folder next to this script.

#define MyAppName "Market POS System"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Market POS"
#define MyAppExeName "market_pos_system.exe"
; Folder produced by: flutter build windows --release
#define BuildDir "build\windows\x64\runner\Release"

[Setup]
; A unique ID for this app. Keep it the same across versions so upgrades work.
AppId={{A7F3C2E1-9B4D-4E8A-8C1F-2D6E5A0B7C93}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=installer_output
OutputBaseFilename=MarketPOS-Setup-{#MyAppVersion}
SetupIconFile=windows\runner\resources\app_icon.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Installs for all users -> needs admin. Use "lowest" to install per-user without admin.
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Copies the ENTIRE Release folder (exe + dlls + data) into the install directory.
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
