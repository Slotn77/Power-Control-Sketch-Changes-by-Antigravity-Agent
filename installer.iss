; Race Coordinator AI Installer Script
; For use with Inno Setup (iscc.exe)

#define MyAppName "Race Coordinator AI"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Antigravity"
#define MyAppURL "http://localhost:7070"
#define MyAppExeName "RaceCoordinator.jar"

[Setup]
AppId={{C6F6F6F6-E6E6-4E4E-A7A7-9D9D9D9D9D9D}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputBaseFilename=RaceCoordinatorAI_Setup
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Server JAR
Source: "release\RaceCoordinator\RaceCoordinator.jar"; DestDir: "{app}"; Flags: ignoreversion
; Web Client Files
Source: "release\RaceCoordinator\web\*"; DestDir: "{app}\web"; Flags: ignoreversion recursesubdirs createallsubdirs

; JREs (Versioned)
Source: "release\RaceCoordinator\jre8\*"; DestDir: "{app}\jre8"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist
Source: "release\RaceCoordinator\jre17\*"; DestDir: "{app}\jre17"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist

; MongoDBs (Versioned)
Source: "release\RaceCoordinator\mongodb32\*"; DestDir: "{app}\mongodb32"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist
Source: "release\RaceCoordinator\mongodb44\*"; DestDir: "{app}\mongodb44"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist

[Icons]
; Headless Server Shortcut
; Modern Windows (10+) - Use JRE 17
Name: "{autodesktop}\Race Coordinator Server (Headless)"; Filename: "{app}\jre17\bin\java.exe"; \
    Parameters: "-Dapp.data.dir=""{commonappdata}\{#MyAppName}"" -jar ""{app}\{#MyAppExeName}"" --headless"; \
    IconFilename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; \
    Check: IsWindows10OrNewer

; Legacy Windows (XP/7/8) - Use JRE 8
Name: "{autodesktop}\Race Coordinator Server (Headless)"; Filename: "{app}\jre8\bin\java.exe"; \
    Parameters: "-Dapp.data.dir=""{commonappdata}\{#MyAppName}"" -jar ""{app}\{#MyAppExeName}"" --headless"; \
    IconFilename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; \
    Check: not IsWindows10OrNewer

; Client Shortcut (opens browser)
Name: "{autodesktop}\Race Coordinator Client"; Filename: "cmd.exe"; \
    Parameters: "/c start {#MyAppURL}"; IconFilename: "{app}\web\favicon.ico"

[Dirs]
; Writable data directory in ProgramData
Name: "{commonappdata}\{#MyAppName}"; Permissions: users-full
Name: "{commonappdata}\{#MyAppName}\mongodb_data"; Permissions: users-full
Name: "{commonappdata}\{#MyAppName}\server_temp"; Permissions: users-full
Name: "{app}\mongodb"; Permissions: users-full

[Code]
function IsWindows10OrNewer: Boolean;
var
  Version: TWindowsVersion;
begin
  GetWindowsVersionEx(Version);
  // Windows 10 is version 10.0
  Result := (Version.Major >= 10);
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  SourceDir: String;
  TargetDir: String;
  ResultCode: Integer;
begin
  if CurStep = ssPostInstall then
  begin
    TargetDir := ExpandConstant('{app}\mongodb');
    
    // Create the 'mongodb' folder if it doesn't exist
    if not DirExists(TargetDir) then
      ForceDirectories(TargetDir);

    // Determine correct source based on Windows version
    if IsWindows10OrNewer then
      SourceDir := ExpandConstant('{app}\mongodb44')
    else
      SourceDir := ExpandConstant('{app}\mongodb32');

    // Clean target first to avoid mixing versions during upgrade
    DelTree(TargetDir + '\*', False, True, True);

    // Copy version-specific files to the generic folder
    // Note: /s /y /i /q are standard xcopy flags
    Exec('cmd.exe', '/c xcopy /s /y /i /q "' + SourceDir + '\*" "' + TargetDir + '\"', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;
