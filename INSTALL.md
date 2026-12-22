# Rime 蝦米安裝指引

[Windows](#windows) · [macOS](#macos) · [Linux](#linux) · [確認安裝](#確認安裝) · [更新與移除](#更新與移除)

只需取得符合系統的一個安裝檔。若拿到完整的發行目錄，請開啟對應的 `windows/`、`macos/` 或 `linux/` 資料夾。以下檔名以 1.0.0 為例，其他版本請換成下載的實際檔名。

> 本專案並非上述專案或行易有限公司（嘸蝦米輸入法）的官方產品。
> 本專案僅為學術研討使用。

## 選擇安裝檔

| 系統 | 1.0.0 發行檔 |
|---|---|
| Windows 離線通用版（推薦） | `RimeLiur-1.0.0-Windows-Offline.exe` |
| Windows 舊裝置 32 位元（x86） | `RimeLiur-1.0.0-Windows-Offline-32bit-x86.exe` |
| Windows 64 位元 Intel 或 AMD（x64 / AMD64） | `RimeLiur-1.0.0-Windows-Offline-64bit-amd64.exe` |
| Windows ARM64 | `RimeLiur-1.0.0-Windows-Offline-arm64.exe` |
| macOS Intel 或 Apple Silicon，雙擊安裝 | `RimeLiur-1.0.0-macos.zip` |
| macOS 手動安裝 | `RimeLiur-1.0.0-macos.tar.gz` |
| Debian、Ubuntu | `rime-liur_1.0.0-1_all.deb` |
| RHEL、Rocky、AlmaLinux、Fedora | `rime-liur-1.0.0-1.noarch.rpm` |
| Linux 手動安裝 | `RimeLiur-1.0.0-linux.tar.gz` |

Windows 請在「設定 → 系統 → 關於」查看系統類型。ARM64 版限定 ARM64 Windows，以 [Inno Setup x86 相容模式](https://jrsoftware.org/ishelp/topic_setup_setuparchitecture.htm) 啟動，由[小狼毫官方安裝程式](https://github.com/rime/weasel/blob/0.18.0/output/install.nsi)選擇元件。Windows 不提供 ARM32 版。

兩個 tar.gz 共用同一份跨平台腳本及資料。Linux 的 all / noarch 表示方案本身不含 CPU 專用程式，可用於 x86、AMD64、ARM32、ARM64，前提是系統有對應的 Rime 和 Lua 套件。

## Windows

### 離線雙擊安裝

四款皆已內含小狼毫、完整版與基礎版方案、字典來源和三套字體。可將單一檔案複製至沒有網路的電腦，不需要另裝 PowerShell 模組、Python、Git 或 Docker。

* 不確定系統類型時選通用版。它用 32 位元啟動程式，交由小狼毫選擇相符的元件。
* 32 位元 Windows 請選檔名含 `32bit-x86` 的版本或通用版。這兩款的安裝門檻為 Windows 8.1，適用於舊版 Windows 10。Windows 7、8.0、XP 不符合[小狼毫 0.18.0 安裝條件](https://github.com/rime/weasel/blob/0.18.0/output/install.nsi)。
* AMD64 和 ARM64 專用版需要 Windows 10 1809（組建 17763）以上。舊版 x64 Windows 8.1 或 Windows 10 可選通用版。
* Windows 10 1809 以前的系統會另要求管理員授權安裝全機共用的字體。32 位元引擎已通過模擬打字測試，舊版 Windows 實機相容性仍待驗證。

1. 雙擊選好的 EXE。
2. 選擇版本：
   - **完整版**（推薦）：打字時也會提示英文單字
   - **基礎版**：只出現中文候選字
3. 若電腦上沒有小狼毫 0.18.0 以上版本，安裝程式會安裝它，並要求系統管理員權限，請選「是」。
4. 建立字典約需 10～60 秒。如果是從舊版小狼毫升級，完成後需重新開機。

### 安裝程式會變更什麼

| 項目 | 說明 |
|:--|:--|
| 小狼毫 | 未安裝或版本低於 0.18.0 時，安裝官方 0.18.0 版 |
| Rime 使用者資料夾 | 寫入輸入方案。預設為 `%APPDATA%\Rime`，若小狼毫已設定其他位置則沿用 |
| 字體 | 安裝 Maple Mono Normal、Plangothic P1／P2，Windows 10 1809 起只安裝給目前使用者 |
| 語言設定 | 在「中文（臺灣）」加入小狼毫；沒有該語言時會一併新增 |

**已有 Rime 設定的人**：首次安裝會先把整個資料夾（不含 `build`）備份到旁邊的 `Rime-backup-日期-時間`，備份失敗就停止安裝。接著 `default.custom.yaml` 和 `weasel.custom.yaml` 會被本方案的版本取代，需要時請從備份取回。

**重新安裝或更新**：不會覆蓋上述兩個檔案，也不會覆蓋自訂詞庫 `openxiami_CustomWord.dict.yaml`。

## macOS

### 雙擊安裝完整版（推薦）

1. 解壓縮 `RimeLiur-1.0.0-macos.zip`，開啟 `RimeLiur-1.0.0` 資料夾。請讓 `Resources` 和 `Install.command` 留在一起。
2. 雙擊 **Install.command**。終端機會自動開啟，不用輸入指令。若未安裝鼠鬚管，請在系統對話框授權安裝內附的官方 1.1.2 版。已有鼠鬚管時會沿用現有版本。
3. 等待安裝方案、字體和送出啟用及部署要求。首次安裝請登出再登入。若未出現鼠鬚管，請在「系統設定 → 鍵盤 → 輸入來源」手動加入。若未出現蝦米，請檢查下方 schema_list 說明並從選單重新部署。

可離線執行。外層腳本未經 Apple 簽章及公證，若 macOS 阻擋開啟，請先確認來源及校驗碼，參考 [Apple 的開啟說明](https://support.apple.com/zh-tw/102445)。可改用下方手動方式。

### 手動安裝或選擇基礎版

先從 [Rime 官網](https://rime.im/download/) 安裝鼠鬚管，依提示登出再登入，在系統設定的鍵盤輸入來源加入鼠鬚管。在下載目錄執行以下指令。

```sh
tar xzf RimeLiur-1.0.0-macos.tar.gz
sh rime-liur/install.sh  # 基礎版請改用 sh rime-liur/install.sh lite
```

從鼠鬚管選單執行「重新部署」。方案存放在 `~/Library/Rime`。

## Linux

以下以 IBus 為例。請在安裝檔所在目錄開啟終端機。先安裝系統套件，再用自己的桌面帳號執行最後一行，勿加 sudo。

### Debian / Ubuntu

```sh
sudo apt update
sudo apt install ibus-rime librime-plugin-lua ./rime-liur_1.0.0-1_all.deb
rime-liur-install ibus
```

### RHEL 系 / Fedora

先確認已啟用的套件庫提供 IBus Rime 和 [librime-lua](https://packages.fedoraproject.org/pkgs/librime/librime-lua/)。部分企業版需要 EPEL，且各版本提供的套件不同。若查不到，需先另行安裝支援 Lua 的 Rime 前端。

```sh
dnf info ibus-rime librime-lua
sudo dnf install ibus-rime librime-lua ./rime-liur-1.0.0-1.noarch.rpm
rime-liur-install ibus
```

### 手動安裝與部署

已有支援 Lua 的 Rime 時，可跳過 deb / rpm，直接執行以下指令。

```sh
tar xzf RimeLiur-1.0.0-linux.tar.gz
sh rime-liur/install.sh ibus
```

使用 Fcitx5 時請先裝好 Fcitx5 的 Rime 模組，把上述使用者指令的 `ibus` 改成 `fcitx5`。在桌面輸入來源或 Fcitx5 設定加入 Rime，切換到 Rime 後從選單重新部署。IBus 預設寫入 `~/.config/ibus/rime`，Fcitx5 寫入 `~/.local/share/fcitx5/rime`，支援 XDG 路徑。

## 確認安裝

1. 開啟文字編輯器。Windows 按 `Win + 空白鍵` 切換到小狼毫，macOS 選鼠鬚管，Linux 選 Rime。
2. 切換到蝦米的中文輸入模式，輸入 `a` 再按空白鍵。看到「對」就表示基本輸入正常。
3. 若只出現英文字母，先按一次 `Shift` 再試。若清單中沒有蝦米，請確認已重新部署。macOS 和 Linux 若保留舊設定，請參考下方的方案清單說明。

### Windows 疑難排解

| 狀況 | 處理方式 |
|:--|:--|
| 已開啟的程式無法輸入 | 關閉程式後重開；仍不行就登出再登入 |
| 找不到小狼毫 | 到「設定 → 時間與語言 → 語言」，在「中文（臺灣）」的鍵盤中加入「小狼毫」 |
| 字典建立失敗 | 從開始功能表執行「【小狼毫】重新部署」 |
| 引擎沒有安裝成功 | 重新執行安裝檔，在 Windows 詢問是否允許變更時選「是」 |

## 更新與移除

### Windows 更新與移除

更新時執行新版 EXE 即可。要移除時，請依下列路徑操作。

設定 → 應用程式 → 已安裝的應用程式 →「Rime 蝦米輸入方案」→ 解除安裝。

過程中會詢問是否一併移除小狼毫；若還有使用其他 Rime 輸入方案，請選「否」。自訂詞、打字紀錄和字體會保留。

### macOS / Linux 更新與還原

- **更新**　macOS 雙擊版請重新執行新版 `Install.command`。使用命令列安裝時，更新套件後需再次執行使用者安裝指令。預設為完整版，基礎版可在指令最後加 `lite`。
- **備份**　安裝程式會先將既有資料夾完整備份到同層的 `Rime-backup-*` 或 `rime-backup-*`，再更新同名方案檔。既有的 `default.custom.yaml`、`squirrel.custom.yaml`、自訂詞庫及字體會保留。
- **方案清單**　若選不到蝦米，請在既有 `default.custom.yaml` 的 `schema_list` 下加入 `- schema: liur`，縮排與其他方案一致，儲存後重新部署。

Linux 移除系統套件用 `sudo apt remove rime-liur` 或 `sudo dnf remove rime-liur`。使用者資料和字體會保留。需要還原時先退出輸入法，將目前資料夾改名保存，再將備份改回原名，重新部署。
