# mpv-keys-zh

mpv 快捷鍵**中英對照表** + [uosc](https://github.com/tomasklaen/uosc) 台灣繁體中文介面。

A bilingual (Traditional Chinese / English) key-binding cheat sheet for [mpv](https://mpv.io), shown as a searchable [uosc](https://github.com/tomasklaen/uosc) menu — plus a Taiwan-style zh-TW translation for uosc.

![快捷鍵分類](docs/keys-menu.png)

## 功能

- **按 F1 開出快捷鍵對照表**：讀取 mpv 目前「實際生效」的所有快捷鍵（包含 mpv 預設值、你的 `input.conf`、其他腳本），依類別分組，每一行顯示「中文說明｜英文原指令」與對應按鍵。
- **可搜尋**：直接打字，中文或英文都能找到（例如打「字幕」或 `sub-delay`）。
- **點一下就執行**該指令。
- **按鍵名稱也中文化**：`SPACE` → 空白鍵、`WHEEL_UP` → 滾輪↑、`A` → Shift+A、`g-a` → g 然後 a。
- **自動翻譯有數值的指令**：`seek -60` → 倒轉 1 分鐘、`add sub-delay 0.1` → 字幕延後 0.1 秒，所以你自己改過的快捷鍵也大多能翻到。
- **uosc 右鍵選單中英對照**（`examples/input.conf`），右鍵改開 uosc 選單。
- **uosc 介面 zh-TW 翻譯**（`uosc-intl/zh-TW.json`）：以 uosc 內建的 zh-HK 為基礎改為台灣用語並修正混入的簡體字。

![播放控制](docs/keys-playback.png)

![右鍵選單](docs/context-menu.png)

## 需求

- mpv 0.38 以上（在 0.42.0 測試）
- uosc 5.x

## 安裝

### Windows

```powershell
git clone https://github.com/Ayesy/mpv-keys-zh
cd mpv-keys-zh
.\install.ps1
```

`install.ps1` 會依序尋找設定資料夾：`$env:MPV_CONFIG_DIR` → `mpv.exe` 旁的 `portable_config`（Scoop 版即此）→ `%APPDATA%\mpv`。已經有 `input.conf` / `mpv.conf` 的話不會覆蓋，會另存成 `*.keys-zh-example` 讓你自己合併。

### 手動（任何平台）

把檔案複製到 mpv 設定資料夾（Windows `%APPDATA%\mpv`、Linux/macOS `~/.config/mpv`，Scoop 版是 `~\scoop\persist\mpv\portable_config`）：

| 來源 | 目的地 |
|---|---|
| `scripts/keys_zh.lua` | `scripts/keys_zh.lua` |
| `uosc-intl/zh-TW.json` | `zh-TW.json` |
| `examples/input.conf` | `input.conf`（或把內容合併進你的） |
| `examples/mpv.conf` | 參考用，按需求合併 |

然後在 `script-opts/uosc.conf` 設定：

```ini
languages=~~/zh-TW.json,zh-hk,en
```

## 使用

| 動作 | 方式 |
|---|---|
| 開啟對照表 | `F1`，或右鍵選單「工具 Utils → 快捷鍵中英對照」 |
| 直接開某個類別 | `script-message-to keys_zh open <類別>` |
| 綁到自己的按鍵 | `input.conf`：`F1 script-binding keys_zh/open` |

類別 id：`play` 播放控制、`seek` 跳轉、`list` 播放清單／章節、`audio` 音量／音訊、`sub` 字幕、`video` 畫面調整、`zoom` 縮放／平移／旋轉、`window` 視窗、`shot` 截圖、`tools` 資訊／選單、`other` 其他。

例如 `F2 script-message-to keys_zh open sub` 會直接打開字幕類的快捷鍵。

## 自訂翻譯

翻譯都在 `scripts/keys_zh.lua` 前半段：

- `T`：完整指令 → 中文（例如 `['cycle pause'] = {'播放／暫停', 'play'}`）
- `ADD`：`add <屬性> <數值>` 類指令的翻譯規則
- `SELECT` / `UOSC`：`script-binding select/...`、`script-binding uosc/...`
- `KEYN`：按鍵名稱

沒翻到的指令會放在「其他」類並標示「（未翻譯）」，歡迎發 issue / PR 補上。

## 限制

- mpv 本體沒有多語系，`?` 的原生快捷鍵頁、`i` 的影片資訊、音量等 OSD 提示仍是英文。
- uosc 的 `input.conf` 選單格式中，說明註解不能出現「井號緊接驚嘆號」，否則會被當成選單項目。

## English

`keys_zh.lua` reads mpv's active `input-bindings`, translates each command to Traditional Chinese (exact matches plus pattern rules for numeric commands such as `seek`, `add volume`, `add sub-delay`), groups them by category and opens them via uosc's `open-menu` script message. Each row shows `Chinese description | original command` with human-readable keys as the hint. The menu is searchable in both languages and activating a row runs the command. Press **F1** to open it.

Install on Windows with `.\install.ps1`, or copy the files manually as described above. Requires mpv ≥ 0.38 and uosc 5.x.

## 授權 License

- `scripts/keys_zh.lua`、`install.ps1`、`examples/`：[MIT](LICENSE)
- `uosc-intl/zh-TW.json`：衍生自 uosc 的 `zh-hk.json`，依 uosc 授權為 [LGPL-2.1](LICENSES/LGPL-2.1.txt)，見 [`uosc-intl/NOTICE.md`](uosc-intl/NOTICE.md)

選出「目前生效快捷鍵」的判斷規則參考了 uosc 的 `find_active_keybindings`（其本身改編自 mpv 的 `stats.lua`），為獨立重寫。

## 致謝 Credits

- [mpv](https://github.com/mpv-player/mpv)
- [uosc](https://github.com/tomasklaen/uosc) by tomasklaen — 選單介面與 zh-HK 原始翻譯
