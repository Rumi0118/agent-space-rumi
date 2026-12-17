# 補齊漫畫：內容偏好與可用來源

> 使用者 2026-11-05 指示：把偏好與可用網站來源記進專案。補齊缺漏前先讀本頁。

## 內容優先順序（使用者原話整理）
1. **繁體中文優先**
2. **單行本優先**（有單行本的作品，以單行本為主，單話只補單行本之後尚未出書的部分）

套用順序（兩條衝突時，先看語言再看形式）：
繁體單行本 > 繁體單話 > 簡體單行本 > 簡體單話。
- 這個衝突排序是依「1、2」的先後推出，使用者沒有逐項確認；若遇到實際取捨（例如只有簡體單行本 vs 繁體單話）再用 AskUserQuestion 問。
- 站名「tw.manhuagui」是繁體版站台（標題、章名為繁體）；圖片本身是否為繁體譯本沒有逐一核對，抽查再確認。
- 已有單行本涵蓋的範圍，不再以單話重複下載；既有單話與卷重疊時只列清單，之後依下節封存到 OldData，不刪除。

## 重複內容的留存優先順序（使用者 2026-11-05 指示，與下載優先順序相同）
同一內容有多份時，留存順序：
1. **繁體中文最優先**
2. **單行本次優先**

即：繁體單行本 > 繁體單話 > 簡體單行本 > 簡體單話（同上，排序為依先後推得）。
- 只用來決定「留哪份」。**沒有刪除這個選項**：落選的重複內容一律**搬移封存**到 `\\192.168.14.14\OldData\00 Old Books\`（Comic 放 `comic\` 子夾、保留原相對路徑），並寫 manifest（舊路徑→新路徑）以便回滾。
- 搬移前仍先 dry-run 出清單（沿用 `runtime/B3_dryrun_*.md` 的作法）。
- 例：海賊王單話 368–513 與既有 01–52 卷重疊、514 話以後與新卷重疊 → 落選的單話封存到 `OldData\00 Old Books\comic\…`，不刪。
- 繁簡判斷不出來（例如圖片是否為繁體譯本）時列入清單問使用者，不自行猜。

## 可用來源
| 優先 | 站台 | 語言 | 內容 | 狀態 |
|---|---|---|---|---|
| 1 | `https://tw.manhuagui.com/comic/<作品id>/`（看漫畫） | 繁體 | 單行本 + 單話 + 番外篇；海賊王 id=1128，單行本到第 113 卷，單話 1120/1150/1176/1181/741 都有 | 已驗證可抓（海賊王 1120 話 19 張成功） |
| 2 | `https://www.manhuaren.com/manhua-<slug>/`（漫畫人） | 簡體（模組會把名稱轉繁體） | 單話為主，海賊王 1–367 話只有卷（1–89 卷）；缺 741、1120、1150、1176、1181 | 已驗證，用 JComicDownloader `ParseManhuaren` |
| 2' | `https://m.dm5.com/manhua-<slug>/` | 簡體 | 與 manhuaren 清單**完全相同**，不是獨立來源 | 只當 manhuaren 備援 |

### 抓取方式
- **manhuagui**：章節頁 `/comic/<id>/<章節id>.html`，圖片清單在 `window["eval"]` 的 packed script，內含 LZString（base64）壓縮的 token 表；解開後得 `imgData`（`path`、`files`、`sl.e`、`sl.m`）。圖片 URL = `https://i.hamreus.com` + `path` + `file` + `?e=<e>&m=<m>`（path 要 percent-encode），必須帶 `Referer: https://tw.manhuagui.com/`。
  - 腳本：`C:\ClaudeCode\work-script\comic\mhg\mhg.js`（`node mhg.js <章節id> <輸出資料夾>`）。
  - 章節 id 從系列頁 `<a href="/comic/<id>/<章節id>.html" title="第N卷|第N話">` 取得。
- **manhuaren / dm5**：見 `runtime/JComicDownloader_manhuaren_fix.md`（行動 UA + Referer + 完整 percent-encoding）。

### 命名
- 單行本 zip：`[comic][海賊王][One.Piece][看漫畫][尾田榮一郎].Vol.NN.zip`（既有 01–52 卷是小良HMM版資料夾，沿用其作品根資料夾）。
- 單話 zip：`單話\海賊王NNNN.zip`（四位數）。

## 海賊王現況（2026-11-06）
- 單行本：01–52（小良HMM版）、53–113（看漫畫，61 zip，已驗證）。三版（看漫畫卷、小良HMM卷、manhuaren 單話）抽查皆為繁體字。
- 卷→話對照：`runtime/onepiece_volume_chapter_map.json`（第 113 卷 ＝ 1145–1155 話）。
- 單話：已把 368–1155（788 個）封存到 `OldData\00 Old Books\comic\One Piece(jpg+png)\單話\`（manifest：`runtime/manifest_onepiece_dup_archive_2026-11-06.tsv`，無刪除）；`單話\` 現只剩 1156–1197（42 個，第 114 卷起尚未持有）。
- 之後補到第 114 卷以上時：先查 tw.manhuagui 有無該卷，有卷就收卷，並把對應單話依對照表封存。
