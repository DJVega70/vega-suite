; Vega Productions Suite installer (built by GitHub Actions)
#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

[Setup]
AppId={{7E3A6C1D-5B2F-4C8A-9E11-VEGA00SUITE01}
AppName=Vega Productions Suite
AppVersion={#AppVersion}
AppPublisher=Vega Productions (DJ Vega)
DefaultDirName={commonpf64}\Vega Productions\Suite
DisableDirPage=yes
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
OutputDir=output
OutputBaseFilename=VegaProductions-Suite-Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName=Vega Productions Suite

[Files]
; Every plugin goes to the standard VST3 folder that FL Studio, Ableton etc. scan
Source: "stage\VST3\*"; DestDir: "{commoncf64}\VST3"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "stage\SUMMARY.md"; DestDir: "{app}"; DestName: "Included plugins.md"; Flags: ignoreversion

[Messages]
FinishedLabel=The Vega Productions plugins are installed in C:\Program Files\Common Files\VST3.%n%nIn FL Studio: Options > Manage plugins > Find plugins.
