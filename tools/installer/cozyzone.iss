; Cozy Zone installer (Inno Setup 6.3+; uses the x64compatible architecture id)
; Build:  "C:\Users\<you>\AppData\Local\Programs\Inno Setup 6\ISCC.exe" tools\installer\cozyzone.iss
; Output: build\installer\CozyZone_Setup_v{#AppVersion}.exe
;
; Two things this installer deliberately does that the portable exe cannot:
;   1. An optional "delete all existing save data" task on a FIRST install
;      (Inno "checkedonce"). Upgrades leave saves untouched - the save layer
;      migrates older formats - and the uninstaller removes user data.
;   2. Uninstall deletes the game's user data folder as well.

#define AppName "Cozy Zone"
#define AppVersion "0.5.0"
#define AppPublisher "Cozy Zone"
#define AppExeName "CozyZone.exe"
#define SourceExe "..\..\build\windows\CozyZone.exe"
#define SaveDataDir "{userappdata}\Godot\app_userdata\Cozy Zone"

[Setup]
AppId={{8C1F5A2E-5E4B-4C7D-9A31-6F2B7C1D3E44}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={localappdata}\Programs\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#AppExeName}
UninstallDisplayName={#AppName}
SetupIconFile=..\..\icon.ico
OutputDir=..\..\build\installer
OutputBaseFilename=CozyZone_Setup_v{#AppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=yes
RestartApplications=no
; Per-user install: the game keeps its saves under {userappdata}, so the
; installer must run as the player (admin elevation would redirect that path to
; the approving admin's profile and the "wipe saves" task would miss).
PrivilegesRequired=lowest

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
LaunchApp=立即启动 {#AppName}
CreateDesktopIcon=创建桌面快捷方式
WipeDataTask=删除旧版本的全部存档数据（推荐：避免新版本读到旧进度）
WipeDataHint=将清空 %APPDATA%\Godot\app_userdata\Cozy Zone 下的所有存档，操作不可恢复。
AdditionalIcons=附加快捷方式：

[Messages]
SetupAppTitle=安装程序
SetupWindowTitle=安装 - %1
WelcomeLabel1=欢迎安装 [name]
WelcomeLabel2=即将在你的电脑上安装 [name/ver]。%n%n建议在继续前关闭其他正在运行的程序。
SelectDirLabel3=安装程序将把 [name] 安装到以下文件夹。
SelectDirBrowseLabel=点击“下一步”继续；如需更换位置，点击“浏览”。
SelectTasksDesc=请选择要一并执行的附加操作
SelectTasksLabel2=选择安装 [name] 时要执行的附加操作，然后点击“下一步”。
ReadyLabel1=安装程序已准备好开始安装 [name]。
ReadyLabel2a=点击“安装”开始；若需修改设置，点击“上一步”。
FinishedHeadingLabel=[name] 安装完成
FinishedLabel=[name] 已安装到你的电脑上，可从开始菜单或桌面快捷方式启动。
ButtonBack=< 上一步(&B)
ButtonNext=下一步(&N) >
ButtonInstall=安装(&I)
ButtonCancel=取消
ButtonFinish=完成(&F)
ConfirmUninstall=确定要完全卸载 %1 及其组件吗？%n%n（游戏存档也会一并删除）

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "wipedata"; Description: "{cm:WipeDataTask}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checkedonce

[Files]
Source: "{#SourceExe}"; DestDir: "{app}"; DestName: "{#AppExeName}"; Flags: ignoreversion
Source: "..\..\build\windows\试玩说明.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{group}\卸载 {#AppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchApp}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Removing the game also removes every save / setting it created.
Type: filesandordirs; Name: "{#SaveDataDir}"

[Code]
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('wipedata') then
  begin
    DelTree(ExpandConstant('{#SaveDataDir}'), True, True, True);
  end;
end;
