# Rime 蝦米輸入方案

**[安裝指引](./INSTALL.md)** · [Windows](./INSTALL.md#windows) · [macOS](./INSTALL.md#macos) · [Linux](./INSTALL.md#linux)

第一次安裝請先依系統選擇一個發行檔。Windows 和 macOS 提供離線雙擊安裝，Linux 可選 DEB、RPM 或手動安裝。只有要自行製作安裝包時才需要下方的建置工具。

Windows 內含[小狼毫 Weasel](https://github.com/rime/weasel)，macOS 雙擊版內含[鼠鬚管 Squirrel](https://github.com/rime/squirrel/releases/tag/1.1.2)。Linux 及 macOS 手動版需先有支援 Lua 的 Rime 引擎，再安裝本專案打包的 [rime-liur](https://github.com/ryanwuson/rime-liur) 方案和字體。

> 本專案並非上述專案或行易有限公司（嘸蝦米輸入法）的官方產品。
> 本專案僅為學術研討使用。

## Windows 使用

按 `Win + 空白鍵` 切換到「小狼毫」，輸入蝦米字碼後按空白鍵送字。例如輸入 `a` 再按空白鍵，會出現「對」。其他候選字用數字鍵選，**從 0 開始**。

| 按鍵 | 功能 |
|:--|:--|
| `Shift` | 中文／英文切換 |
| `Ctrl + '` | 嘸蝦米 |
| `Ctrl + Shift + '` | 注音 |
| `Ctrl + ;` | 英文 |
| `Ctrl + Shift + ;` | 拼音 |
| `Ctrl + /` | 查字碼 |
| `,,h` | 顯示全部按鍵說明 |

造詞、同音字、符號清單等進階功能，請見 [rime-liur 完整使用說明](https://ryanwuson.github.io/rime-liur/)。

### 自己加詞

1. 開始功能表 → 小狼毫輸入法 → 用戶文件夾。
2. 編輯 `openxiami_CustomWord.dict.yaml`，每行一個詞，格式為 `詞條<Tab>編碼`，中間必須是 Tab。
3. 執行「重新部署」。

## 目錄結構

- `dist/windows/`、`dist/macos/`、`dist/linux/` 分別存放各平台安裝檔。在 `dist/` 執行 `sha256sum -c SHA256SUMS` 可驗證當次發行。
- `packaging/windows/`、`packaging/macos/` 放置各平台專用檔案。跨平台腳本和固定版本資訊放在 `packaging/`。
- `tests/` 放置引擎與套件測試。
- `.cache/` 存放本機建置快取。

## 從原始碼建置

### 一次建置全部平台

Windows 安裝 Git、Docker Desktop，切換至 Linux 容器並啟動 Docker。在專案根目錄執行以下指令。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\release.ps1
```

發行時取 `dist/SHA256SUMS` 列出的九個安裝包、安裝指引及該校驗檔。腳本在 Debian 容器安裝 deb、檢查 RPM 路徑與架構、部署字典、測試重裝與各前端路徑，並檢查 macOS ZIP 的執行權限與內含檔案。這些測試不會操作主機輸入法。成品未簽章，公開散布前請先確認下方第三方授權。

### 僅建置 macOS 或 Linux

macOS 需 Git、Bash、tar、curl、zip 和 shasum。建置雙擊版時會驗證官方 pkg 的 SHA-256，可預先放在 `.cache/Squirrel-1.1.2.pkg`。Linux 全套建置另需 dpkg-deb、rpmbuild 和 file，在 Debian 可用 `sudo apt install git rpm dpkg file curl zip libdigest-sha-perl`。以下指令擇一執行。

```sh
bash packaging/build.sh macos
bash packaging/build.sh linux   # tar.gz、deb、rpm
bash packaging/build.sh deb
bash packaging/build.sh rpm
bash packaging/build.sh         # 所有非 Windows 檔案
```

### 僅建置 Windows

需要 Windows、git 和網路連線。在 PowerShell 執行：

```powershell
powershell -ExecutionPolicy Bypass -File ./packaging/windows/build.ps1
```

預設產生四個 Windows 離線安裝檔到 `dist/windows/`。可指定 `-Arch x86`、`-Arch amd64`、`-Arch arm64`，或用 `-Arch universal` 單獨產生通用版。建置時會下載以下固定版本到 `.cache\`，之後重複使用：

| 相依項目 | 版本 | 驗證方式 |
|:--|:--|:--|
| 小狼毫 | 0.18.0 | SHA-256 |
| Inno Setup | 7.1.1（NuGet 套件） | SHA-256 |
| rime-liur | `c0b417c` | git commit |

參數：

- `-Cache <路徑>`：改用其他下載快取資料夾。
- `-TestDir <路徑>`：改為產生 `dist/windows/test-setup.exe`。這個安裝檔只把方案檔案裝到指定的絕對路徑，不碰小狼毫、字體和語言設定。

更新相依版本時，請修改 `packaging/windows/build.ps1` 的網址、雜湊或共用的 `packaging/liur.commit`。更換小狼毫版本時，還要同步修改 `packaging/windows/setup.iss` 的 `WeaselVer`。發行版號是 `packaging/windows/setup.iss` 的 `AppVer`。

### 測試

`tests/test_engine.py` 直接載入小狼毫的 `rime.dll`，部署方案並模擬打字，不會改動系統設定。需要與 rime.dll 位元數相同的 Python，以及已安裝的小狼毫。先執行過一次 `packaging/windows/build.ps1`，再執行：

```powershell
$weasel = "$env:ProgramFiles\Rime\weasel-0.18.0"
$user = "$env:TEMP\rime-liur-test"
New-Item -ItemType Directory -Force $user | Out-Null
Copy-Item .cache\liur\* $user -Recurse -Force
Copy-Item .cache\liur\configs\liur.schema.yaml $user -Force
python -I tests/test_engine.py "$weasel\rime.dll" "$weasel\data" $user
```

最後顯示「失敗數 0」即為通過。過程中出現的 `module 'wordninja' not found` 訊息不影響測試結果。

只想查看語言設定會怎麼變更而不套用：

```powershell
powershell -ExecutionPolicy Bypass -File ./packaging/windows/enable-ime.ps1 -DryRun
```

### 檔案

| 檔案 | 用途 |
|:--|:--|
| `release.ps1` | 一鍵建置全部平台、測試及產生校驗檔 |
| `packaging/windows/build.ps1` | 下載、驗證 Windows 相依項目並編譯安裝檔 |
| `packaging/build.sh` | 建置 macOS 與 Linux 發行檔 |
| `packaging/macos/Install.command` | macOS 雙擊安裝入口 |
| `packaging/install.sh` | macOS 和 Linux 共用的使用者安裝腳本 |
| `packaging/windows/setup.iss` | Inno Setup 安裝腳本 |
| `packaging/windows/enable-ime.ps1` | 把小狼毫加入目前使用者的輸入法 |
| `tests/test_engine.py` | 輸入方案測試 |
| `packaging/windows/使用說明.txt` | 安裝完成後可開啟的簡易說明 |

## 第三方作品與授權

本安裝程式整合下列第三方作品，權利屬於各原作者：

| 作品 | 授權 |
|:--|:--|
| [小狼毫 Weasel](https://github.com/rime/weasel) 0.18.0（未修改的官方安裝檔） | GPL-3.0 |
| [鼠鬚管 Squirrel](https://github.com/rime/squirrel/tree/1.1.2) 1.1.2（未修改的官方安裝檔） | GPL-3.0 |
| [librime](https://github.com/rime/librime) | BSD-3-Clause |
| [rime-liur](https://github.com/ryanwuson/rime-liur) 輸入方案 | 原 repo 未附授權條款 |
| Maple Mono Normal、Plangothic P1／P2 字體 | [SIL OFL 1.1](https://openfontlicense.org) |
