#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
AppId={{6E0B1F0C-5D0E-4C7B-9C55-1E29A1290129}
AppName=Dofus Emu129
AppVersion={#AppVersion}
AppPublisher=Emu129
; Installation par utilisateur : aucun droit administrateur, et le client peut écrire dans son dossier.
PrivilegesRequired=lowest
DefaultDirName={localappdata}\Emu129\Client
DisableProgramGroupPage=yes
DefaultGroupName=Emu129
OutputDir=..\dist
OutputBaseFilename=Emu129-Client-Setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\Dofus.exe

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"

[Files]
Source: "..\client\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Dofus Emu129"; Filename: "{app}\Dofus.exe"; WorkingDir: "{app}"
Name: "{userdesktop}\Dofus Emu129"; Filename: "{app}\Dofus.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\Dofus.exe"; WorkingDir: "{app}"; Description: "{cm:LaunchProgram,Dofus Emu129}"; Flags: nowait postinstall skipifsilent unchecked
