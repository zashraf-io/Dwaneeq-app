; The Windows installer, built by tool/package_windows.ps1 with Inno Setup 6:
;   ISCC.exe /DAppVersion=2.0.0 /DSourceDir=<the built app> /DOutputDir=<folder> dwaneeq.iss
;
; It installs for the current user only, so neither installing nor updating
; asks for an administrator. The app's data is in %APPDATA%\Dwaneeq, not in
; the install folder, so updating and uninstalling leave it alone.
;
; The app updates itself by running this installer with
;   /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /CLOSEAPPLICATIONS /relaunch=1
; which closes the app, installs the new version and opens it again.

#ifndef AppVersion
  #error Pass /DAppVersion=x.y.z
#endif
#ifndef SourceDir
  #error Pass /DSourceDir=<folder of the built app>
#endif
#ifndef OutputDir
  #define OutputDir "."
#endif

[Setup]
; Never change AppId: a new installer finds the installed app by it.
AppId={{3ADD8596-2F2A-4C2B-9AFB-66E85A1E610E}
AppName=Dwaneeq
AppVersion={#AppVersion}
AppVerName=Dwaneeq {#AppVersion}
AppPublisher=Ziad Ashraf Mostafa
AppPublisherURL=https://github.com/zashraf-io/Dwaneeq-app
AppUpdatesURL=https://github.com/zashraf-io/Dwaneeq-app/releases
VersionInfoVersion={#AppVersion}
PrivilegesRequired=lowest
DefaultDirName={localappdata}\Programs\Dwaneeq
DisableDirPage=yes
DisableProgramGroupPage=yes
DefaultGroupName=Dwaneeq
UninstallDisplayName=Dwaneeq
UninstallDisplayIcon={app}\dwaneeq.exe
SetupIconFile=..\runner\resources\app_icon.ico
LicenseFile=..\..\LICENSE
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
CloseApplications=force
RestartApplications=no
OutputDir={#OutputDir}
OutputBaseFilename=Dwaneeq-{#AppVersion}-setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[InstallDelete]
; Files of an older version that the new one no longer has.
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Dwaneeq"; Filename: "{app}\dwaneeq.exe"
Name: "{autodesktop}\Dwaneeq"; Filename: "{app}\dwaneeq.exe"; Tasks: desktopicon

[Run]
; After an install by hand: a box to open the app.
Filename: "{app}\dwaneeq.exe"; Description: "{cm:LaunchProgram,Dwaneeq}"; Flags: nowait postinstall skipifsilent
; After the app updated itself.
Filename: "{app}\dwaneeq.exe"; Flags: nowait; Check: IsRelaunch

[Code]
function IsRelaunch: Boolean;
begin
  Result := ExpandConstant('{param:relaunch|0}') = '1';
end;
