; The Windows installer, built by tool/package_windows.ps1 with Inno Setup 6:
;   ISCC.exe /DAppVersion=x.y.z /DSourceDir=<the built app> /DOutputDir=<folder> dwaneeq.iss
;
; It installs for the current user only, so neither installing nor updating
; asks for an administrator. The user chooses the folder, which must be one
; they can write to without an administrator. The app's data is in %APPDATA%\Dwaneeq, not in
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
; Only the first install asks where to put the app. An update goes to the
; same folder without asking.
DefaultDirName={localappdata}\Programs\Dwaneeq
DisableDirPage=auto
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

// Without an administrator, folders such as Program Files cannot be used, and
// the app could not update itself there.
function CanWriteTo(Folder: String): Boolean;
var
  Created: Boolean;
  Probe: String;
begin
  Created := not DirExists(Folder);
  Result := ForceDirectories(Folder);
  if Result then
  begin
    Probe := AddBackslash(Folder) + 'dwaneeq-write-test.tmp';
    Result := SaveStringToFile(Probe, 'test', False);
    DeleteFile(Probe);
  end;
  if Created then
    DelTree(Folder, True, False, False);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (CurPageID = wpSelectDir) and not CanWriteTo(WizardDirValue) then
  begin
    MsgBox('Dwaneeq cannot be installed in this folder without an administrator, and could not update itself there.'
      + #13#10#13#10 + 'Choose a folder of your own, for example D:\Apps\Dwaneeq.', mbError, MB_OK);
    Result := False;
  end;
end;
