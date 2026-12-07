# Mac7zip

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [한국어](README.ko.md) | [日本語](README.ja.md)

macOS 上的原生 7-Zip 圖形介面 —— 忠實重現 **Windows 7-Zip File Manager**，並由**官方 7-Zip 引擎**（`7zz`）驅動。雙擊壓縮檔即可瀏覽、單獨解壓縮某個檔案或資料夾、建立或測試壓縮檔——操作方式與熟悉的 7-Zip 介面一致。

> **可能是世界上最好用、最穩定的 Mac 壓縮／解壓縮工具之一，而且完全免費、開放原始碼。**

> 最新安裝檔請至 [Releases](https://github.com/git8e/Mac7zip/releases) 頁面下載（DMG）。

## 為什麼要做這個

macOS 上的 7-Zip 只提供命令列工具（`7zz`）：

- 無法預覽壓縮檔內的檔案樹；
- 無法只解壓縮其中某個檔案或資料夾；
- 建立／新增／測試都需要手動輸入參數。

Mac7zip 以原生 SwiftUI/AppKit 補上這些功能，介面與操作方式對照 Windows 版 7-Zip File Manager：選單列、工具列（Add / Extract / Test / Delete / Info）、路徑列、**左側資料夾樹 + 右側詳細資料清單**，以及狀態列。

## 功能

- **開啟／瀏覽壓縮檔**：7z、zip、rar、tar、gz、bz2、xz、iso、wim、cab、rpm、deb、jar…（只要 7-Zip 引擎支援即可）
- **檔案樹預覽**：左側資料夾樹，右側為包含熟悉欄位（名稱／大小／壓縮後／修改時間／屬性／CRC／方法／加密）的詳細資料清單；雙擊即可進入資料夾
- **三種檢視模式**——圖示、清單與詳細資料——加上可收合的資料夾樹面板與**可編輯路徑列**（輸入資料夾後按 Return 即可跳轉）
- **可排序欄位**（點擊欄位標題）與 **Flat View**（一次列出所有項目）
- **開啟壓縮檔內的檔案**：雙擊會解壓縮並以預設應用程式開啟（巢狀壓縮檔會在 Mac7zip 內開啟），另有 **Open Outside / View / Edit**
- **右鍵內容選單**與完整的 **File / Edit / View** 選單（全選、取消全選、反向選取、選擇欄位）
- 直接在壓縮檔內 **重新命名** 項目，以及 **Create Folder / Create File**
- **Copy To… / Move To…**：將選取項目複製或移動到磁碟上的資料夾
- **只解壓縮選取項目**：可選取檔案或資料夾，遞迴處理，並自動合併「父資料夾 + 子項目」的重複選取；支援路徑模式（完整／不保留路徑）、覆寫模式、*消除根目錄重複*、密碼與顯示密碼
- **新增壓縮檔／加入壓縮檔**：格式、壓縮等級、壓縮方法、字典大小、CPU 執行緒、固實壓縮、更新模式（add & replace / update & add / freshen / synchronize）、路徑模式、分卷、密碼 + 檔案名稱加密，以及 *壓縮後刪除檔案*
- **測試完整性**、**刪除壓縮檔內項目**，以及 **Checksum**（CRC32 / CRC64 / SHA1 / SHA256 / BLAKE2sp）
- 拖放開啟、將項目**拖出**壓縮檔即解壓縮、Finder「打開方式」、從命令列開啟壓縮檔
- 操作進度與取消

## 與同類工具比較

Mac7zip 最大的優勢是**價格：完全免費且開放原始碼**。以下是它與 macOS 上常見壓縮／解壓縮工具的比較（價格取自各官方網站，2026 年 10 月）：

| 工具 | 價格 | 開放原始碼 | 原生 macOS 圖形介面 | 官方 7-Zip 引擎 | 建立／更新 7z | 免解壓縮瀏覽 |
| --- | --- | --- | --- | --- | --- | --- |
| **Mac7zip** | **免費** | ✅ | ✅ | ✅ 官方 `7zz` | ✅ | ✅ |
| 7-Zip 官方（macOS） | 免費 | ✅（LGPL） | ❌ 僅命令列（`7zz`） | ✅ | ✅（命令列） | ❌ |
| macOS 封存實用工具 | 免費（系統內建） | ❌ | ✅ 僅解壓縮 | ❌ | ❌ | ❌ |
| The Unarchiver | 免費 | ❌ | ✅ 僅解壓縮 | ❌ | ❌ | ⚠️ 有限 |
| Keka | 官網免費 / Mac App Store $6.49 | ❌ | ✅ | ❌ | ✅ | ✅ |
| Bandizip for Mac | $21.99 | ❌ | ✅ | ❌ | ✅ | ✅ |
| BetterZip 6 | $35（一次買斷） | ❌ | ✅ | ❌ | ✅ | ✅ |
| WinZip Mac | 付費（年訂閱） | ❌ | ✅ | ❌ | ❌（僅 Zip/ZipX） | ✅ |

**為什麼 Mac7zip 更划算**

- **價格優先**：完全免費且開放原始碼——不需購買、不需訂閱。上表其他工具不是付費（Keka App Store $6.49、Bandizip $21.99、BetterZip $35、WinZip Mac 按年訂閱），就是免費但只能解壓縮／只能命令列。
- **完整圖形體驗**：原生 SwiftUI/AppKit 檔案管理器視窗（資料夾樹 + 詳細資料清單、三種檢視模式、可編輯路徑列）——官方 7-Zip 在 macOS 上完全沒有圖形介面。
- **永遠是最新的 7-Zip**：直接驅動官方 `7zz` 引擎，7z/LZMA2 支援與格式涵蓋範圍永遠跟上上游 7-Zip。
- **直接操作壓縮檔**：免解壓縮瀏覽、開啟／重新命名／建立／刪除單一項目，並可將項目拖出即解壓縮。

> 「官方 7-Zip 引擎」指直接呼叫 Igor Pavlov 官方發佈的 `7zz`/`7z` 二進位檔。價格為各官方網站（2026 年 10 月）整理，可能隨時調整。各產品名稱與商標歸其各自所有者所有。

## 檔案關聯

首次啟動已安裝的 Mac7zip 時，它會自動成為常見壓縮檔格式（7z、zip、rar、tar、gz、bz2、xz、zst 等）的預設開啟程式，雙擊壓縮檔會直接在 Mac7zip 中瀏覽，而不是自動解壓縮。磁碟映像檔（.dmg/.iso）仍交給系統處理。

隨時可以用 **Associate ▸ Open Archives with Mac7zip by Default** 重新關聯，或用 **Associate ▸ Restore System Default Handlers** 將關聯交還給 macOS。

## 多語言

應用程式預設跟隨系統語言（英文／簡體中文），也可以隨時從 **Language** 選單手動切換，立即生效。

## 安裝

Mac7zip 以 DMG 形式發佈。**系統需求：** macOS 13 或以上——Apple Silicon 與 Intel 皆支援（內建通用版 `7zz` 引擎）。

1. **下載**：在 [Releases](https://github.com/git8e/Mac7zip/releases) 頁面下載最新的 `Mac7zip-<版本>.dmg`。
2. **開啟 DMG**（雙擊）。會開啟一個安裝視窗：左邊是 Mac7zip 圖示，右邊是 **Applications** 資料夾捷徑，中間的箭頭提示你該怎麼做。
3. **安裝**：將 **Mac7zip** 拖到 **Applications** 資料夾上即可完成安裝。
4. **退出**：安裝完成後將 DMG 拖到垃圾桶退出，不再需要它。
5. **啟動**：從 *Applications* 開啟。首次啟動可能會被系統攔截，請任選一種方式放行：
   - 在 *Applications* 中 **按住 Control 點擊（右鍵）Mac7zip → 打開 → 再點「打開」**；或
   - 開啟 **系統設定 ▸ 隱私權與安全性**，向下捲動並在 Mac7zip 提示旁點 **仍要打開**。

首次成功啟動後，之後就可以正常雙擊開啟。

> **提示「Mac7zip 已損壞，無法打開」？** 這只表示下載被 macOS 加上了隔離標記。執行一次下列命令移除標記，再重新開啟即可：
>
> ```bash
> xattr -dr com.apple.quarantine /Applications/Mac7zip.app
> ```
>
> 請只對本儲存庫 Releases 頁面下載的版本執行此操作。

想自己建置？請見下方 [從原始碼建置](#從原始碼建置)。

## 從原始碼建置

需要 macOS 13+ 與 Xcode 命令列工具（Swift 6）。

```bash
make build   # 編譯
make run     # 直接執行（使用 Vendor/7zz）
make app     # 打包成 build/Mac7zip.app
make dmg     # 打包並產生 build/Mac7zip-1.2.4.dmg
open build/Mac7zip.app
```

如果 `Vendor/7zz` 不存在：

```bash
make engine  # 從官方 GitHub 下載（Scripts/fetch_engine.sh）
```

### 引擎自動更新

內建引擎會自動保持最新。定時執行的 GitHub Actions 工作流程（[`update-engine.yml`](.github/workflows/update-engine.yml)）會檢查[上游 7-Zip 發佈](https://github.com/ip7z/7zip/releases)；一旦有更新的 macOS `7zz`，就會自動替換引擎、遞增修補版本號、建置 DMG 並發佈新的 Release。

## 架構

```
Sources/Mac7zip/
  Engine/     封裝官方 7zz：程序呼叫、-slt 解析、進度、密碼偵測
  Models/     資料模型與目錄樹建置
  State/      AppModel：導覽、選取、解壓縮/壓縮/測試/刪除
  Views/      SwiftUI 外殼 + NSOutlineView / NSTableView 封裝
Vendor/7zz     官方 7-Zip 引擎（通用二進位檔）
Resources/     應用程式圖示 + en.lproj / zh-Hans.lproj 語言檔
Scripts/       建置、封裝與引擎下載腳本
Tests/         引擎與檢視模型測試（Swift Testing）
```

關鍵實作說明：

- **不重寫壓縮演算法**：所有壓縮／解壓縮／測試都交給 `7zz`，格式支援永遠跟隨官方引擎。
- **檔案樹**：解析 `7zz l -slt`（機器可讀）輸出並建成目錄樹。
- **進度**：以 `-bb1` 的「每個檔案一行」輸出驅動進度列與目前檔案名稱。
- **加密壓縮檔不會卡住**：子程序的 stdin 一律接到 `/dev/null`；從輸出文字判斷「需要密碼／密碼錯誤」，並顯示密碼對話框重試。

## 測試

```bash
swift test
```

涵蓋：引擎定位、建立／列出／**解壓縮單一檔案**／測試、加密壓縮檔密碼處理、`-slt` 解析，以及驅動介面的導覽與選取邏輯。

## 診斷（無需圖形介面）

```bash
./build/Mac7zip.app/Contents/MacOS/Mac7zip --check-engine
./build/Mac7zip.app/Contents/MacOS/Mac7zip --list /path/to/archive.7z
./build/Mac7zip.app/Contents/MacOS/Mac7zip --strings          # 目前語言的在地化字串
```

## 授權

- 7-Zip 引擎（`Vendor/7zz`）：© Igor Pavlov，GNU LGPL 授權，請見 `THIRD_PARTY/7-Zip-License.txt`。
- 應用程式圖示：7-Zip 官方圖示，由 Wikimedia Commons 向量化——LGPL——請見 `THIRD_PARTY/7-Zip-Icon-License.txt`。
- Mac7zip 本身：MIT 授權，請見 `LICENSE`。
