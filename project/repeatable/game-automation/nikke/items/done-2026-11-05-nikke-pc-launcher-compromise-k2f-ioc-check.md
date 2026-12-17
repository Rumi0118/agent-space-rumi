# NIKKE PC launcher 遭入侵事件（k2f 遠端控制 agent）：遠端筆電 IOC 檢查結果與外部研究

> 2026-11-05 建立。使用者先前要求檢查「nikke launcher 說有木馬事件」，當時只在對話中回報，沒有存成 item；本檔補記，並附上使用者提供的外部研究。

## 外部研究（使用者 2026-11-05 提供）
- 來源：<https://gist.github.com/MotherSphere/d6c049a09ba8ac3085c51ee9df24a4e5>（NIKKE PC launcher compromise (Nov 2026)；使用者給的連結帶 `fbclid` 追蹤參數，已去掉）。
- 這是第三方研究，不是官方文件；其中「reported」標記的內容作者自己也沒驗證。內容會持續更新，我讀到的版本是 2026-11-04 23:18 GMT。
- 摘要（依該文件）：
  - 2026-09-27 起，Level Infinite CDN 上 4 個官方 JS（`aegis-fix.min.js`、`images.7fec4c32.js`、`FeedList.feb647c9.js`、`vue-bucket.min.js`）被加入載入器，載入 `insightjs.com/l.js`。
  - 最晚 2026-10-23 起，開啟 PC launcher 可能下載 `https://analytics.insightjs.com/comm/assets/insight.bundle`（約 205,135 bytes），裝上遠端控制 agent（可執行指令、讀檔、截圖、偷密碼／cookie／token）。只在部分啟動發生（一台機器約 3／19 次）。
  - 官方（@NIKKE_en）2026-11-04 表示已修，Nov 3 17:04–17:23 GMT 換掉 3 個檔，第 4 個 FeedList 到 Nov 4 03:12–03:21 GMT 才在所有 CDN 節點換掉。文件稱 Nov 4 11:20 GMT 起四個檔在其檢查的 4 台 CDN 都乾淨。
  - 文件建議：**再開 launcher 前先刪 `%APPDATA%\nikke_launcher_hmt\tbs_cache`（HMT 版）**，因為快取可能還有被改過的檔；但**刪之前先做檢查**，快取裡有部分證據。
  - 文件列的封鎖清單：`insightjs.com`、`analytics.insightjs.com`、`insightjs.org`、`89.127.233.127`、`89.126.250.172`。
  - 感染判斷：`Launcher\intl_service\debug.log` 搜尋 `k2f_chan`；`Launcher\log\tinyget\tinyget.*.log` 看 `insight.bundle` 是否下載完成；`tbs_cache\Local Storage\leveldb` 搜尋 `k2f.agent`；Windows 持久化是 `HKCU\Software\Classes\CLSID\{E77CC89B-7401-4C04-8CED-149DB35ADD04}` 與 Chrome `PlatformExperienceHelper\<64 位 hex>\platform_experience_helper.dll`。
  - 文件另提供對應檢查程式「NIKKE Launcher Check」（nikke-check）。我們沒有使用外部程式（使用者 2026-11-0x 指示：不要用網友的工具，危險），改用我們自己的 SikuliX／CRD 方式只讀檢查。

## 事實（我們自己的檢查）
- 檢查對象：遠端 NIKKE 筆電（ASUS-BX303U），安裝在 `C:\NIKKE_HMT`（HMT 版）。
- 方式：用我們的 SikuliX＋CRD，在遠端工作列搜尋開 CMD，把只讀檢查腳本打進去；全程只讀，沒有改動遠端設定。實跑時間 2026-11-05 10:02:37，有螢幕截圖。檢查完已刪除我的 `NikkeCheck.sikuli`、截圖與 log，遠端 CMD 已關，鎖已釋放。
- 結果（IOC 全部未命中）：

| 檢查項 | 結果 |
|---|---|
| [1] 登錄 CLSID `{E77CC89B-…}`（HKCU） | 不存在 |
| [2] `PlatformExperienceHelper` 底下的 dll | 0 個 |
| [3] `%TEMP%\k2f*` | 0 個 |
| [4] `C:\NIKKE_HMT` 的 `tinyget` | 1 個資料夾，只有 `tinyget.*.log` 和 `memlog`；無 `k2f.lua`、無 insight 命中 |
| [5] `Launcher\intl_service\debug.log`（507,330 行）、`NIKKE\game\debug.log`（8,003 行） | IOC 命中 0 |
| [6] `nikke_launcher_hmt\tbs_cache` | 存在；leveldb 搜尋 `k2f` 0、Code Cache 搜尋 `insightjs` 0 |
| [7] hosts 檔 `insightjs` | 無（尚未封鎖） |

- ALLYX_R（本機另一台，沒裝 NIKKE）：先前給過通用掃描指令（檔名比對 `k2f|tinyget|insightjs|insight.bundle|platform_experience_helper`），使用者尚未回報結果；「三角洲（Delta Force）也會中」只是傳聞，沒有可驗證的來源。

## 不能說
- 不能說「沒有被感染」：只能說已知的這幾項 IOC 在檢查當下沒有命中。其他變種、或被清掉的痕跡（`debug.log` 會隨資料夾重裝消失）無法排除。
- 不能說「遠端筆電安全」：agent 的指令不在 launcher 日誌留下紀錄（外部文件的說法，我們未驗證）。
- 外部文件的細節（時間線、各指令能力、CDN 狀態）是第三方內容，我只轉述，沒有獨立驗證。
- 官方公告「已修」≠ 遠端筆電上的 `tbs_cache` 已乾淨：快取是否還留舊檔，我們沒查（[6] 只搜 `k2f` 與 `insightjs`，未做文件建議的 gzip 解開後搜 `String.fromCharCode(111,114,103)`）。

## 與自動化的關聯（這次不處理，記為待裁示）
- 我們的 `EnterGame` 每次都會用 `RunCMD` 啟動 `C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe`，也就是每天排程多次開 launcher；若 `tbs_cache` 仍帶舊檔，每次開啟都可能再載入。這點是依外部文件推論，沒有我們自己的證據顯示快取內有舊檔。

## 待裁示（皆需使用者決定，這次沒有動）
1. 要不要在遠端筆電 hosts 加入封鎖 `insightjs.com`、`analytics.insightjs.com`、`insightjs.org`（及兩個 IP）。屬系統設定變更，Claude 不代做。
2. 要不要刪遠端筆電的 `%APPDATA%\nikke_launcher_hmt\tbs_cache`。外部文件建議刪；刪除前我們已留下檢查結果（上表）。這是遠端系統檔案的刪除，Claude 不代做。
3. 是否補做較深的檢查（解開 `tbs_cache\Cache` 的 gzip 後搜尋載入器特徵）。
4. NAS 上的 `nikke-check.ps1`（ALLYX_R 那次用過）保留或刪除。
5. ALLYX_R／Delta Force：需要使用者提供啟動器安裝路徑或貼回先前通用掃描結果，才能繼續。

## 相關
- 同日遠端畫面異常的另一件事：[[todo-2026-11-01-windows10-eol-fullscreen-notice-blocks-remote-desktop-HIGH]]（互不相關，僅同在遠端筆電）。

## 裁示結果（2026-11-21 /game-fix --all 階段 B）
- 問題：這項要不要列「本輪不動」？使用者選「都要處理」＝本輪不得跳過。做法：先做我能做的部分（唯讀查證、取證、規劃），需使用者在遠端 PC 動手／提供資料／走 game-shared-change-guard 的部分寫進 `待裁示`，收尾集中問。

## 裁示結果（2026-11-22 /game-fix --all 階段 B）
- 使用者：「不做了」（針對封鎖 insightjs 網域、刪啟動器快取等遠端筆電檢查動作）。**本 item 結案、不做**；待裁示 1～5 全部作廢。依 game-fix 規則 8(b) 這是文件封存，不是刪檔。

## 結案（2026-11-27 /game-fix --all NIKKE 階段 A）
- 11-22 使用者已裁示「不做了」，待裁示 1～5 作廢；本輪不再問。已檢查事實（IOC 7 項未命中）保留供查。改名為 `done-`。


- 2026-12-04：領域規則已搬至 `agent/AGENT.md` 規則 3e。
