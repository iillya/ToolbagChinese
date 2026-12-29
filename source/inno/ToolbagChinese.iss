; Inno Setup is the sole supported installer. Runtime payload is allowlisted.
#ifndef PayloadInclude
  #error Build using source\build_inno.bat
#endif
#define ProductId "ToolbagChinese.Inno"
#define ProductName "Toolbag 中文补丁"
#ifdef TestMode
  #define ProductId "ToolbagChinese.Inno.IsolatedTests"
  #define ProductName "Toolbag Inno Isolated Tests"
#endif

[Setup]
AppId={code:InstallInstanceId}
UsePreviousLanguage=no
AppName={#ProductName}
UninstallDisplayName={#ProductName}{code:ShortcutSuffix}
AppVersion={#PackageVersion}
VersionInfoVersion={#PackageVersion}
VersionInfoProductVersion={#PackageVersion}
AppPublisher=神说要凑数
AppPublisherURL=https://space.bilibili.com/281243426
AppSupportURL=https://github.com/iillya/ToolbagChinese
DefaultDirName={autopf}\Marmoset\Toolbag 5
AppendDefaultDirName=no
DisableDirPage=no
DirExistsWarning=no
DisableProgramGroupPage=yes
UsePreviousTasks=no
UninstallFilesDir={app}\ChineseLauncher\.inno
; Replace the previous log: the 1.0.2 release logged a recursive delete of
; ChineseLauncher. Appending that log would delete user dictionaries on uninstall.
UninstallLogMode=overwrite
UninstallDisplayIcon={app}\ChineseLauncher\ToolbagChineseLauncher.exe
OutputDir={#PackageOutput}
OutputBaseFilename=ToolbagChineseInstaller
SetupIconFile=..\..\icon\toolbag.ico
SetupArchitecture=x64
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
MinVersion=10.0.14393
WizardStyle=modern light windows11
WizardSizePercent=110
WizardImageFile=
WizardSmallImageFile=
Compression=lzma2
SolidCompression=yes
CloseApplications=no
RestartApplications=no
RestartIfNeededByRun=no
ChangesAssociations=yes
SetupLogging=yes
UninstallLogging=no
#ifdef TestMode
PrivilegesRequired=lowest
#else
PrivilegesRequired=admin
#endif

[Languages]
Name: "chinesesimp"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"

[LangOptions]
DialogFontName=Microsoft YaHei UI
DialogFontSize=10

[Messages]
SelectDirLabel3=请选择包含 toolbag.exe 的软件目录。补丁只写入其下的 ChineseLauncher 文件夹。
FinishedLabel=中文补丁已安装。请通过“Toolbag 中文版”快捷方式启动软件。%n%n卸载请使用 Windows“已安装的应用”。用户修改的词典、设置和额外文件将保留。

[Tasks]
Name: "desktopicon"; Description: "创建公共桌面快捷方式"
Name: "startmenuicon"; Description: "创建开始菜单快捷方式（所有用户）"
Name: "fileassoc"; Description: "通过中文启动器打开工程（不更改默认应用选择）"

[Files]
Source: "{#SupportDll}"; DestDir: "{app}\ChineseLauncher\.inno"; DestName: "support.dll"; Flags: ignoreversion
#include PayloadInclude

[Icons]
#ifndef TestMode
Name: "{autodesktop}\Toolbag 中文版{code:ShortcutSuffix}"; Filename: "{app}\ChineseLauncher\ToolbagChineseLauncher.exe"; WorkingDir: "{app}"; IconFilename: "{app}\ChineseLauncher\ToolbagChineseLauncher.exe"; IconIndex: 0; Tasks: desktopicon
Name: "{autoprograms}\Toolbag 中文版{code:ShortcutSuffix}"; Filename: "{app}\ChineseLauncher\ToolbagChineseLauncher.exe"; WorkingDir: "{app}"; IconFilename: "{app}\ChineseLauncher\ToolbagChineseLauncher.exe"; IconIndex: 0; Tasks: startmenuicon
#endif

; Associations are handled by the native, ownership-checked proxy journal.
; Do not create a new default ProgID or write UserChoice.

[Code]
var
  LegacySid: String;
  ProxySid: String;
  PayloadNames, PayloadHashes: TArrayOfString;

function CheckTargetEx(Directory: String; CheckVersion, CheckRunning: Boolean; Message: String; Capacity: Cardinal): Boolean;
external 'CheckTargetEx@files:support.dll stdcall setuponly';
function QueryInstallProcesses(Directory: String): Integer;
external 'QueryInstallProcesses@files:support.dll stdcall setuponly';
function StopInstallProcesses(Directory: String; var Stopped: Cardinal; Message: String; Capacity: Cardinal): Boolean;
external 'StopInstallProcesses@files:support.dll stdcall setuponly';

function CheckTarget(Directory: String; CheckVersion: Boolean; Message: String; Capacity: Cardinal): Boolean;
external 'CheckTarget@files:support.dll stdcall setuponly';
function LegacyOwnerEx(Launcher, Owner: String; OwnerCapacity: Cardinal; Message: String; Capacity: Cardinal): Boolean;
external 'LegacyOwnerEx@files:support.dll stdcall setuponly';
function CheckTargetUninstall(Directory: String; CheckVersion: Boolean; Message: String; Capacity: Cardinal): Boolean;
external 'CheckTarget@{app}\ChineseLauncher\.inno\support.dll stdcall uninstallonly delayload';
function RestoreLegacySetup(Sid, Launcher: String): Boolean;
external 'RestoreLegacy@files:support.dll stdcall setuponly';
function RestoreLegacy(Sid, Launcher: String): Boolean;
external 'RestoreLegacy@{app}\ChineseLauncher\.inno\support.dll stdcall uninstallonly delayload';
function PlanProxy(Directory, Owner: String; OwnerCapacity: Cardinal; Message: String; Capacity: Cardinal): Boolean;
external 'PlanProxy@files:support.dll stdcall setuponly';
function ApplyProxy(Directory, Owner, Message: String; Capacity: Cardinal): Boolean;
external 'ApplyProxy@files:support.dll stdcall setuponly';
function RemoveProxy(Directory, Owner, Message: String; Capacity: Cardinal): Boolean;
external 'RemoveProxy@{app}\ChineseLauncher\.inno\support.dll stdcall uninstallonly delayload';

procedure InitPayload;
begin
  { Generated from the same explicit payload allowlist as the native packer. }
  #include PayloadCode
end;

function InstallRoot: String;
begin
  Result := AddBackslash(ExpandConstant('{app}')) + 'ChineseLauncher';
end;

function StateFile: String;
begin
  Result := InstallRoot + '\.inno\install-state.ini';
end;

function CheckFontSetupPaths(Directory: String): Boolean;
external 'CheckFontSetupPaths@files:support.dll stdcall setuponly delayload';

function IsDictionary(Name: String): Boolean;
begin
  Result := (Pos('translations\', Lowercase(Name)) = 1) or
    (CompareText(Name, 'dictionary_zh.json') = 0);
end;

function IsUserSetting(Name: String): Boolean;
begin
  Result := CompareText(Name, 'settings.ini') = 0;
end;

function IsReleasedDefault(Name, Digest: String): Boolean;
begin
  { 1.0.2 deleted the hash journal. Its published dictionary is still a known
    unmodified default, so it may be updated without touching custom files. }
  Result := (CompareText(Name, 'dictionary_zh.json') = 0) and
    (CompareText(Digest, '13e73005560f501a4b6337dcacf4879affcc8edd6c4ffbb126f0ec1994ec7031') = 0);
end;

function ShouldInstallDictionary(Name, NewHash: String): Boolean;
var
  Target, CurrentHash, PreviousHash: String;
begin
  Target := InstallRoot + '\' + Name;
  Result := True;
  if not FileExists(Target) then Exit;
  if IsUserSetting(Name) then begin
    Result := False;
    Log('Preserving user settings: ' + Target);
    Exit;
  end;
  CurrentHash := GetSHA256OfFile(Target);
  PreviousHash := GetIniString('Hashes', Name, '', StateFile);
  Result := (CompareText(CurrentHash, NewHash) = 0) or
    ((PreviousHash <> '') and (CompareText(CurrentHash, PreviousHash) = 0)) or
    IsReleasedDefault(Name, CurrentHash);
  if not Result then
    Log('Preserving modified dictionary: ' + Target + '; latest default is in .inno\defaults.');
end;

function BufferText(Buffer: String): String;
var
  Terminator: Integer;
begin
  Terminator := Pos(#0, Buffer);
  if Terminator > 0 then Result := Copy(Buffer, 1, Terminator - 1)
  else Result := Buffer;
end;

#include "install_instance.iss"
#define ManagedPathLibrary "support.dll"
#include "install_paths.iss"
#include "install_policy.iss"

function ValidateDirectory(Directory: String): String;
var
  Message: String;
begin
  SetLength(Message, 1024);
  if CheckTargetEx(Directory, True, False, Message, 1024) then Result := ''
  else Result := BufferText(Message);
end;

#include "product_options.iss"

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Error: String;
begin
  Result := True;
  if CurPageID <> wpSelectDir then Exit;
  Error := ValidateDirectory(WizardDirValue);
  Result := Error = '';
  if not Result then SuppressibleMsgBox(Error, mbError, MB_OK, IDOK);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ExistingOwner: String;
  #ifndef TestMode
  Owner, Message: String;
  #endif
begin
  InstallWarnings := '';
  AssociationReady := True;
  LegacyReady := True;
  Result := ValidateDirectory(ExpandConstant('{app}'));
  if Result <> '' then Exit;
  ExistingOwner := GetIniString('Install', 'Owner', '', StateFile);
  if (ExistingOwner <> '') and (ExistingOwner <> '{#ProductId}') and
       (Pos('ToolbagChinese.Inno', ExistingOwner) <> 1) then begin
    Result := 'ChineseLauncher 的安装记录属于另一安装器，已停止覆盖。';
    Exit;
  end;
  SelectInstallInstance;
  LegacySid := GetIniString('Install', 'LegacyOwnerSid', '', StateFile);
  ProxySid := GetIniString('Install', 'ProxyOwnerSid', '', StateFile);
  #ifndef TestMode
  if SharedAssociationAvailable and WizardIsTaskSelected('fileassoc') then begin
    SetLength(Owner, 185);
    SetLength(Message, 1024);
    if not PlanProxy(ExpandConstant('{app}'), Owner, 185, Message, 1024) then begin
      AddInstallWarning(BufferText(Message));
      AssociationReady := False;
    end;
    if AssociationReady and (ProxySid <> '') and (ProxySid <> BufferText(Owner)) then begin
      AddInstallWarning('工程关联属于另一用户，已保留原关联并跳过此次关联设置。');
      AssociationReady := False;
    end;
    if AssociationReady then ProxySid := BufferText(Owner);
  end;
  if LegacySid = '' then begin
    SetLength(Owner, 185);
    SetLength(Message, 1024);
    if not LegacyOwnerEx(InstallRoot + '\ToolbagChineseLauncher.exe', Owner, 185, Message, 1024) then begin
      AddInstallWarning(BufferText(Message));
      LegacyReady := False;
    end;
    if LegacyReady then LegacySid := BufferText(Owner);
  end;
  #endif
  Result := EnsureInstallReady(ExpandConstant('{app}'));
end;

procedure BackupExistingPayload;
var
  I, Suffix: Integer;
  Source, Target, Base, Backup: String;
begin
  Backup := '';
  for I := 0 to GetArrayLength(PayloadNames) - 1 do begin
    Source := InstallRoot + '\' + PayloadNames[I];
    if FileExists(Source) then begin
      if Backup = '' then begin
        Base := InstallRoot + '\.inno\backups\' + GetDateTimeString('yyyymmdd-hhnnss', '-', ':');
        Backup := Base;
        Suffix := 0;
        while DirExists(Backup) do begin
          Suffix := Suffix + 1;
          Backup := Base + '-' + IntToStr(Suffix);
        end;
      end;
      RequireInstallDirectory(Backup);
      Target := Backup + '\' + PayloadNames[I];
      if not ForceDirectories(ExtractFileDir(Target)) or not CopyFile(Source, Target, True) or
        (GetSHA256OfFile(Source) <> GetSHA256OfFile(Target)) then
        RaiseException('无法完成升级前备份，未开始替换汉化文件：' + Source);
    end;
  end;
  if (Backup <> '') and FileExists(StateFile) then
    if not CopyFile(StateFile, Backup + '\install-state.ini', True) then
      RaiseException('无法备份旧安装记录，未开始替换汉化文件。');
  if Backup <> '' then Log('Pre-install recovery snapshot: ' + Backup);
end;

#include "cleanup.iss"

procedure CurStepChanged(CurStep: TSetupStep);
var
  I: Integer;
  #ifndef TestMode
  Message: String;
  #endif
begin
  if CurStep = ssInstall then begin
    RequireInstallReady(ExpandConstant('{app}'));
    #ifndef TestMode
    if (InstallShortcutSuffix = '') and FileExists(ExpandConstant('{userdesktop}\Toolbag 中文版.lnk')) and
      not DeleteFile(ExpandConstant('{userdesktop}\Toolbag 中文版.lnk')) then
      AddInstallWarning('无法清理旧版当前用户桌面快捷方式，请关闭占用程序后重试。');
    if (InstallShortcutSuffix = '') and FileExists(ExpandConstant('{userprograms}\Toolbag 中文版.lnk')) and
      not DeleteFile(ExpandConstant('{userprograms}\Toolbag 中文版.lnk')) then
      AddInstallWarning('无法清理旧版当前用户开始菜单快捷方式，请关闭占用程序后重试。');
    #endif
    BackupExistingPayload;
  end;
  if CurStep = ssPostInstall then begin
    if not SetIniString('Install', 'Owner', '{#ProductId}', StateFile) or
      not SetIniString('Install', 'LegacyOwnerSid', LegacySid, StateFile) then
      RaiseException('文件已安装，但安装记录无法保存；请保留日志并重新运行安装器。');
    for I := 0 to GetArrayLength(PayloadNames) - 1 do
      if FileExists(InstallRoot + '\' + PayloadNames[I]) and
        (CompareText(GetSHA256OfFile(InstallRoot + '\' + PayloadNames[I]), PayloadHashes[I]) = 0) then begin
        if not SetIniString('Hashes', PayloadNames[I], PayloadHashes[I], StateFile) then
          RaiseException('文件已安装，但文件校验记录无法保存；请重新运行安装器。');
      end else if not (IsDictionary(PayloadNames[I]) or IsUserSetting(PayloadNames[I])) then
        RaiseException('补丁文件缺失或校验失败：' + PayloadNames[I]);
      #ifndef TestMode
      { Remove alternate uninstall records from other installer IDs for the
        same product so they cannot later delete this shared ChineseLauncher. }
      if CompareText('{#ProductId}', 'ToolbagChinese.Inno') <> 0 then
        RemoveMatchingLegacyRegistration('Software\Microsoft\Windows\CurrentVersion\Uninstall\ToolbagChinese.Inno_is1');
      RemoveMatchingLegacyRegistration('Software\Microsoft\Windows\CurrentVersion\Uninstall\ToolbagChinese.Inno.Experimental_is1');
      #endif
    if CheckFontSetupPaths(ExpandConstant('{app}')) then begin
      try
        ApplyProductOptions;
      except
        AddInstallWarning(GetExceptionMessage);
        try RestoreProductOptions; except AddInstallWarning('字体恢复未完成：' + GetExceptionMessage); end;
      end;
    end else
      AddInstallWarning('字体目录不可安全写入或 Toolbag 仍在运行，已保留原字体。部分中文可能显示不全。');
    #ifndef TestMode
    if SharedAssociationAvailable and LegacyReady and (LegacySid <> '') and not RestoreLegacySetup(LegacySid, InstallRoot + '\ToolbagChineseLauncher.exe') then
      AddInstallWarning('旧版工程关联恢复失败，已保留恢复记录。');
    if SharedAssociationAvailable and WizardIsTaskSelected('fileassoc') and AssociationReady then
      if not SetIniString('Install', 'ProxyOwnerSid', ProxySid, StateFile) then begin
        AssociationReady := False;
        AddInstallWarning('无法保存工程关联恢复记录，已保留原关联。');
      end;
    if SharedAssociationAvailable and WizardIsTaskSelected('fileassoc') and AssociationReady then begin
      SetLength(Message, 1024);
      if not ApplyProxy(ExpandConstant('{app}'), ProxySid, Message, 1024) then
        AddInstallWarning(BufferText(Message) + #13#10 + '汉化文件已安装；请保留安装目录和日志，请勿删除安装目录。')
      else Log('Verified official command proxy installed for user: ' + ProxySid);
    end;
    #endif
    try
      if BackupCleanupAllowed(InstallRoot) then CleanupInstallerBackups
      else AddInstallWarning('旧备份目录结构异常，已保留备份。');
    except
      AddInstallWarning(GetExceptionMessage);
    end;
    if not SharedAssociationAvailable and WizardIsTaskSelected('fileassoc') then
      AddInstallWarning('已保留其他安装目录的工程关联，可用此目录的中文快捷方式启动。');
    FinishInstallPolicy;
  end;
end;

procedure InitializeWizard;
begin
  WizardForm.WelcomeLabel1.Alignment := taLeftJustify;
  WizardForm.WelcomeLabel2.Alignment := taLeftJustify;
  WizardForm.FinishedHeadingLabel.Alignment := taLeftJustify;
  WizardForm.FinishedLabel.Alignment := taLeftJustify;
  WizardForm.WelcomeLabel1.Left := ScaleX(24);
  WizardForm.WelcomeLabel1.Width := WizardForm.WelcomePage.ClientWidth - ScaleX(48);
  WizardForm.WelcomeLabel2.Left := ScaleX(24);
  WizardForm.WelcomeLabel2.Width := WizardForm.WelcomePage.ClientWidth - ScaleX(48);
  WizardForm.FinishedHeadingLabel.Left := ScaleX(24);
  WizardForm.FinishedHeadingLabel.Width := WizardForm.FinishedPage.ClientWidth - ScaleX(48);
  WizardForm.FinishedLabel.Left := ScaleX(24);
  WizardForm.FinishedLabel.Width := WizardForm.FinishedPage.ClientWidth - ScaleX(48);
  InitPayload;
end;

function CheckUninstallTarget: Boolean;
var
  Message: String;
begin
  SetLength(Message, 1024);
  Result := CheckTargetUninstall(ExpandConstant('{app}'), False, Message, 1024);
  if not Result then SuppressibleMsgBox(BufferText(Message), mbError, MB_OK, IDOK);
end;

function InitializeUninstall: Boolean;
begin
  InitPayload;
  try
    Result := CheckUninstallTarget;
  finally
    UnloadDLL(InstallRoot + '\.inno\support.dll');
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  I: Integer;
  Name, Target, InstalledHash, Sid, Message: String;
begin
  if CurUninstallStep = usUninstall then begin
    try
      if not CheckUninstallTarget then RaiseException('请先正常关闭 Toolbag 后重试。');
      RestoreProductOptions;
      SetLength(Message, 1024);
      Sid := GetIniString('Install', 'ProxyOwnerSid', '', StateFile);
      if not RemoveProxy(ExpandConstant('{app}'), Sid, Message, 1024) then
        RaiseException(BufferText(Message));
      Sid := GetIniString('Install', 'LegacyOwnerSid', '', StateFile);
      if not RestoreLegacy(Sid, InstallRoot + '\ToolbagChineseLauncher.exe') then
        RaiseException('无法恢复旧版工程关联。请登录原安装用户后重试；汉化文件尚未删除。');
    finally
      UnloadDLL(InstallRoot + '\.inno\support.dll');
    end;

    CleanupInstallerBackups;
    CleanupProductBackups;
    for I := 0 to GetArrayLength(PayloadNames) - 1 do begin
      Name := PayloadNames[I];
      Target := InstallRoot + '\' + Name;
      if IsDictionary(Name) and FileExists(Target) then begin
        InstalledHash := GetIniString('Hashes', Name, '', StateFile);
        if (InstalledHash <> '') and
          (CompareText(GetSHA256OfFile(Target), InstalledHash) = 0) then
          DeleteOwnedFile(Target)
        else Log('Keeping modified/unknown dictionary: ' + Target);
      end;
    end;
  end;
  if CurUninstallStep = usPostUninstall then begin
    CleanupInstallerDefaults;
    DeleteOwnedFile(StateFile);
    RemoveDir(InstallRoot + '\translations');
    RemoveDir(InstallRoot + '\.inno');
    RemoveDir(InstallRoot);
  end;
end;
