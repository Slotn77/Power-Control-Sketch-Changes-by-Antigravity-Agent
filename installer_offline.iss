; Race Coordinator AI Offline Installer Script
; Bundles all dependencies (JRE, MongoDB)
; Only installs the version appropriate for the current OS

#include "installer_base.iss"

[Setup]
OutputBaseFilename=RaceCoordinatorAI_Offline_Setup

[Files]
; JREs (Conditional)
; Install JRE 17 for Windows 10 and newer
Source: "release\RaceCoordinator\jre17\*"; DestDir: "{app}\jre"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist; Check: IsWindows10OrNewer
; Install JRE 8 for legacy Windows
Source: "release\RaceCoordinator\jre8\*"; DestDir: "{app}\jre"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist; Check: not IsWindows10OrNewer

; MongoDBs (Conditional)
; Install MongoDB 4.4 for Windows 10 and newer
Source: "release\RaceCoordinator\mongodb44\*"; DestDir: "{app}\mongodb"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist; Check: IsWindows10OrNewer
; Install MongoDB 3.2 for legacy Windows
Source: "release\RaceCoordinator\mongodb32\*"; DestDir: "{app}\mongodb"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist; Check: not IsWindows10OrNewer
