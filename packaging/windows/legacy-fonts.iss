; Install only fonts system-wide on Windows before per-user font support.
[Setup]
AppName=Rime Liur Fonts
AppVersion=1
SetupArchitecture=x86
MinVersion=6.3
PrivilegesRequired=admin
CreateAppDir=no
Uninstallable=no
OutputBaseFilename=legacy-fonts
SolidCompression=yes

[Files]
#define FontMin "6.3"
#include "fonts.iss"
