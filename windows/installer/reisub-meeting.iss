; Setup program for REISUB Meeting on Windows (Inno Setup 6).
; Built by tool/build_windows_installer.py, which passes the defines below
; from pubspec.yaml and app.env; see that script.
;
; It installs for the current user, without administrator rights, so the
; app can update itself: the app runs a newer setup with /VERYSILENT, which
; closes it, replaces it and starts the new version (the [Run] entry runs
; in silent mode too).

#ifndef AppVersion
  #error Build with tool/build_windows_installer.py
#endif

[Setup]
AppId={{{#AppGuid}}
AppName=REISUB Meeting
AppVersion={#AppVersion}
AppVerName=REISUB Meeting {#AppVersion}
AppPublisher=REISUB
AppPublisherURL={#SourceUrl}
AppSupportURL={#SourceUrl}
DefaultDirName={localappdata}\Programs\REISUB Meeting
DefaultGroupName=REISUB Meeting
DisableProgramGroupPage=yes
DisableDirPage=auto
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutputDir}
OutputBaseFilename={#OutputName}
SetupIconFile={#IconFile}
UninstallDisplayIcon={app}\REISUB Meeting.exe
UninstallDisplayName=REISUB Meeting
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[InstallDelete]
; The previous version's assets; the new ones replace them.
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#BundleDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; The Visual C++ runtime beside the app, for computers without it.
Source: "{#VcRuntimeDir}\msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#VcRuntimeDir}\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#VcRuntimeDir}\vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{autoprograms}\REISUB Meeting"; Filename: "{app}\REISUB Meeting.exe"
Name: "{autodesktop}\REISUB Meeting"; Filename: "{app}\REISUB Meeting.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\REISUB Meeting.exe"; Description: "{cm:LaunchProgram,REISUB Meeting}"; Flags: nowait postinstall
