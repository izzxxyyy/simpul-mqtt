; Inno Setup script for the Windows installer (unsigned).
; Build on Windows: flutter build windows --release, then
;   iscc /DAppVersion=1.0.0 windows\installer\mqtt_client.iss
; Output: dist\MQTT-Client-<version>-windows-setup.exe

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

[Setup]
AppId={{6E3B8F0A-2C1D-4C59-9C3E-7A2F4B1D8E21}
AppName=MQTT Client
AppVersion={#AppVersion}
AppPublisher=Sidekick
DefaultDirName={autopf}\MQTT Client
DefaultGroupName=MQTT Client
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\..\dist
OutputBaseFilename=MQTT-Client-{#AppVersion}-windows-setup
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\mqtt_client_app.exe

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "indonesian"; MessagesFile: "compiler:Languages\Indonesian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\MQTT Client"; Filename: "{app}\mqtt_client_app.exe"
Name: "{autodesktop}\MQTT Client"; Filename: "{app}\mqtt_client_app.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\mqtt_client_app.exe"; Description: "{cm:LaunchProgram,MQTT Client}"; Flags: nowait postinstall skipifsilent
