; 由 build.ps1 呼叫。定義 TestDir 時只測檔案安裝，不碰小狼毫、字體、語言設定。
#define AppVer "1.0.0"
#define WeaselVer "0.18.0.0"
#ifdef TestDir
  #define Id "RimeLiurSetupTest"
#else
  #define Id "RimeLiurSetup"
#endif

[Setup]
#if TargetArch == "amd64"
SetupArchitecture=x64
ArchitecturesAllowed=x64os
#elif TargetArch == "arm64"
SetupArchitecture=x86
ArchitecturesAllowed=arm64
#elif TargetArch == "x86"
SetupArchitecture=x86
ArchitecturesAllowed=x86os
#endif
AppId={#Id}
AppName=Rime 蝦米輸入方案
AppVersion={#AppVer}
AppPublisher=EricBoxiami
DefaultDirName={localappdata}\Programs\{#Id}
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
#if (TargetArch == "x86") || (TargetArch == "universal")
MinVersion=6.3
#else
MinVersion=10.0.17763
#endif
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
OutputDir=..\..\dist\windows
#ifdef TestDir
OutputBaseFilename=test-setup
#elif TargetArch == "universal"
OutputBaseFilename=RimeLiur-{#AppVer}-Windows-Offline
#elif TargetArch == "x86"
OutputBaseFilename=RimeLiur-{#AppVer}-Windows-Offline-32bit-x86
#elif TargetArch == "amd64"
OutputBaseFilename=RimeLiur-{#AppVer}-Windows-Offline-64bit-amd64
#else
OutputBaseFilename=RimeLiur-{#AppVer}-Windows-Offline-arm64
#endif

[Languages]
Name: "cht"; MessagesFile: "compiler:Languages\ChineseTraditional.isl"

[Tasks]
Name: full; Description: "完整版：打字時也會提示英文單字（推薦）"; GroupDescription: "選擇版本："; Flags: exclusive
Name: lite; Description: "基礎版：只出現中文候選字"; GroupDescription: "選擇版本："; Flags: exclusive unchecked

[Files]
Source: "{#Weasel}"; DestName: "weasel-setup.exe"; Flags: dontcopy
Source: "enable-ime.ps1"; DestDir: "{app}"
Source: "..\..\README.md"; DestDir: "{app}"
Source: "..\..\INSTALL.md"; DestDir: "{app}"
Source: "使用說明.txt"; DestDir: "{app}"; Flags: isreadme
; installation.yaml 是上游作者電腦的識別碼，不可散布
Source: "{#Liur}\*"; DestDir: "{code:RimeDir}"; Excludes: "\.git,\.gitignore,\docs,\configs,\fonts,\README.md,\installation.yaml,\squirrel.custom.yaml,\rime_liur_installer.*,\openxiami_CustomWord.dict.yaml,\default.custom.yaml,\weasel.custom.yaml"; Flags: recursesubdirs ignoreversion
Source: "{#Liur}\configs\liur.schema.yaml"; DestDir: "{code:RimeDir}"; Flags: ignoreversion; Tasks: full
Source: "{#Liur}\configs\liur.chinese-only.schema.yaml"; DestDir: "{code:RimeDir}"; DestName: "liur.schema.yaml"; Flags: ignoreversion; Tasks: lite
; 使用者可能改過的檔案：重裝時不覆蓋
Source: "{#Liur}\default.custom.yaml"; DestDir: "{code:RimeDir}"; Flags: ignoreversion; Check: IsFirstInstall
Source: "{#Liur}\weasel.custom.yaml"; DestDir: "{code:RimeDir}"; Flags: ignoreversion; Check: IsFirstInstall
Source: "{#Liur}\openxiami_CustomWord.dict.yaml"; DestDir: "{code:RimeDir}"; Flags: onlyifdoesntexist uninsneveruninstall
#ifndef TestDir
#ifdef LegacyFonts
Source: "{#LegacyFonts}"; DestName: "legacy-fonts.exe"; Flags: dontcopy
#endif
#define FontMin "10.0.17763"
#include "fonts.iss"

[Registry]
Root: HKCU; Subkey: "Software\Rime\Weasel"; ValueType: string; ValueName: "Profile"; ValueData: "hant"
Root: HKCU; Subkey: "Software\Rime\Weasel"; ValueType: dword; ValueName: "Hant"; ValueData: "1"
#endif

[UninstallDelete]
Type: filesandordirs; Name: "{code:RimeDir}\build"

[Code]
var
  FirstInstall, Upgraded: Boolean;

function IsFirstInstall: Boolean;
begin
  Result := FirstInstall;
end;

function RimeDir(Param: String): String;
begin
#ifdef TestDir
  Result := '{#TestDir}';
#else
  if not RegQueryStringValue(HKCU, 'Software\Rime\Weasel', 'RimeUserDir', Result) or (Result = '') then
    Result := ExpandConstant('{userappdata}\Rime');
#endif
end;

function InitializeSetup: Boolean;
begin
  FirstInstall := not RegKeyExists(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{#Id}_is1');
  Result := True;
end;

function WeaselRoot: String;
begin
  if not RegQueryStringValue(HKLM32, 'Software\Rime\Weasel', 'WeaselRoot', Result) then
    Result := '';
end;

function WeaselCurrent: Boolean;
var
  S: String;
  Have, Want: Int64;
begin
  Result := (WeaselRoot <> '') and FileExists(WeaselRoot + '\WeaselDeployer.exe')
    and RegQueryStringValue(HKLM32, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\Weasel', 'DisplayVersion', S)
    and StrToVersion(S, Have) and StrToVersion('{#WeaselVer}', Want)
    and (ComparePackedVersion(Have, Want) >= 0);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Code: Integer;
  Backup: String;
begin
  Result := '';
  { 已有 Rime 設定的人：先整份備份（robocopy 回傳 8 以上才是失敗） }
  if FirstInstall and DirExists(RimeDir('')) then begin
    Backup := RimeDir('') + '-backup-' + GetDateTimeString('yyyymmdd-hhnnss', #0, #0);
    if not Exec(ExpandConstant('{sys}\robocopy.exe'), '"' + RimeDir('') + '" "' + Backup + '" /E /XD build /R:1 /W:1',
        '', SW_HIDE, ewWaitUntilTerminated, Code) or (Code >= 8) then begin
      Result := '無法備份現有的 Rime 設定，已停止安裝，沒有變更任何檔案。';
      Exit;
    end;
  end;
#ifndef TestDir
  #ifdef LegacyFonts
  { Windows 10 1809 之前只支援系統字型，僅提升字型安裝程式的權限。 }
  if GetWindowsVersion < ((10 shl 24) or 17763) then begin
    ExtractTemporaryFile('legacy-fonts.exe');
    if not ShellExec('runas', ExpandConstant('{tmp}\legacy-fonts.exe'),
      '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART', '', SW_SHOWNORMAL, ewWaitUntilTerminated, Code)
      or (Code <> 0) then begin
      Result := '此版本 Windows 需要管理員授權安裝系統字型。請重新執行並允許安裝。';
      Exit;
    end;
  end;
  #endif
  if not WeaselCurrent then begin
    Upgraded := WeaselRoot <> '';
    ExtractTemporaryFile('weasel-setup.exe');
    if not ShellExec('runas', ExpandConstant('{tmp}\weasel-setup.exe'), '/S /T', '', SW_SHOWNORMAL, ewWaitUntilTerminated, Code)
      or not WeaselCurrent then
      Result := '小狼毫輸入法引擎沒有安裝成功。請重新執行，並在 Windows 詢問是否允許變更時選「是」。';
  end;
#endif
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Code: Integer;
  Ok: Boolean;
begin
#ifndef TestDir
  if CurStep = ssPostInstall then begin
    WizardForm.StatusLabel.Caption := '正在啟用輸入法並建立字典，約需 10～60 秒…';
    Ok := Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
      '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + ExpandConstant('{app}\enable-ime.ps1') + '"',
      '', SW_HIDE, ewWaitUntilTerminated, Code) and (Code = 0);
    if not Ok then
      SuppressibleMsgBox('無法自動啟用輸入法。請到「設定 → 時間與語言 → 語言」，在「中文（臺灣）」的鍵盤中加入「小狼毫」。', mbError, MB_OK, IDOK);
    Exec(WeaselRoot + '\WeaselServer.exe', '/q', '', SW_HIDE, ewWaitUntilTerminated, Code);
    DeleteFile(RimeDir('') + '\build\liur.schema.yaml');
    Exec(WeaselRoot + '\WeaselDeployer.exe', '/deploy', '', SW_HIDE, ewWaitUntilTerminated, Code);
    if not FileExists(RimeDir('') + '\build\liur.schema.yaml') then
      SuppressibleMsgBox('字典建立失敗。請從開始功能表執行「【小狼毫】重新部署」。', mbError, MB_OK, IDOK);
    Exec(WeaselRoot + '\WeaselServer.exe', '', '', SW_HIDE, ewNoWait, Code);
  end;
#endif
end;

function NeedRestart: Boolean;
begin
  Result := Upgraded;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Code: Integer;
  Root: String;
begin
#ifndef TestDir
  Root := WeaselRoot;
  if Root = '' then Exit;
  if CurUninstallStep = usUninstall then
    Exec(Root + '\WeaselServer.exe', '/q', '', SW_HIDE, ewWaitUntilTerminated, Code);
  if CurUninstallStep = usPostUninstall then
    if SuppressibleMsgBox('是否一併移除「小狼毫」輸入法？' + #13#10 + '若你還有使用其他 Rime 輸入方案，請選「否」。',
        mbConfirmation, MB_YESNO, IDNO) = IDYES then
      ShellExec('runas', Root + '\uninstall.exe', '/S', '', SW_SHOWNORMAL, ewWaitUntilTerminated, Code)
    else begin
      Exec(Root + '\WeaselDeployer.exe', '/deploy', '', SW_HIDE, ewWaitUntilTerminated, Code);
      Exec(Root + '\WeaselServer.exe', '', '', SW_HIDE, ewNoWait, Code);
    end;
#endif
end;
