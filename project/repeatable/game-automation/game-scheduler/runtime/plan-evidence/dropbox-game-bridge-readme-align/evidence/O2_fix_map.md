# O2(e) 修正對照（fix map）— 每個 disposition=fix 的發現 → 實際落點

新檔行號為修改後 README.md（155 行）。新側全文逐字見下，來源核對見 O1_line_audit.md。

| 發現 | 舊行號 | hunk（old→new，git diff --patience -U0） | 落實後新檔行 |
|---|---|---|---|
| F-01 | 4 | -4 +4 | L4 |
| F-02 | 6 | -6,2 +6,2 | L6 |
| F-03 | 7 | -6,2 +6,2（與 F-02 同 hunk） | L7 |
| F-05 | 14–20 區塊 | -14,0 +15,2；-16 +18,2；-17,0 +21,6；-20,0 +30 | L14–L33（區塊＝磁碟檔） |
| F-06 | 26 | -26 +36 | L36 |
| F-07 | 28 | -28 +38 | L38 |
| F-08 | 31–37 區塊 | -32 +42,3；-34 +46,2；-36 +49 | L41–L51 |
| F-09 | 42 | -42,0 +56,2 | L56–L57 |
| F-10 | 58、82 | -58,0 +74,3；-82,0 +101,2 | L74–L76、L101–L102 |
| F-11 | 69–70 | -69,2 +87,2 | L87–L88 |
| F-13 | 111 | -111 +131 | L131 |
| F-14 | 125 | -125 +145 | L145 |
| F-15 | 130 | -130 +150 | L150 |

disposition=defer（無 hunk，已確認 hunk 清單不含舊行 9、84）：F-04（L9）、F-12（L84）→ 見 O1_out_of_scope.md。
hunk 總數 18；每個 hunk 皆對應上表至少一個發現，每個 fix 發現皆有 ≥1 個 hunk。

## 修改後的散文行全文（逐字）

L4:
```
在「腳本運作資料夾」(`<DROPBOX-ROOT>\Game\`) 與「NAS Cloud Sync 同步資料夾」(`<NAS-DROPBOX-ROOT>\Game\`) 之間做兩條獨立的單向橋接，取代 2026-07-24 因造成 Ankulua/Nox 當機而移除的「寫在 RebootV4.py 執行緒裡的 robocopy /MIR」做法：
```

L6:
```
- **推送（out）**：`Ankulua\0AutoLog`（含 Detail、含 Keep）→ `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog` 鏡像（`/MIR`），供離家用手機看 log。
```

L7:
```
- **拉回（in）**：`<NAS-DROPBOX-ROOT>\Game`（排除 `Ankulua\0AutoLog`）→ 運作資料夾，供偶爾遠端改稿/圖片同步回本機，只在來源比本機新時才複製（`/XO`），不會蓋掉正在本機工作中的檔案。
```

L36:
```
步驟 1 `/MIR`＝把整個 `0AutoLog` 鏡像到 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（NAS Cloud Sync 監控路徑→Dropbox cloud→手機），是今日 log 遠端可視的唯一路徑，不可移除；頻率由 Task Scheduler 控制（現為每 10 分鐘），過頻上傳會導致 NAS Cloud Sync auth 被撤銷。步驟 2 `/MOV /MINAGE:1`＝只搬昨日（含）以前的舊 log，今日 log 留在 Dropbox 供遠端瀏覽；Detail 先搬、主目錄後搬，避免抓到半寫子檔案；`Test-Path` 守門確保 NAS 不通時靜默跳過。
```

L38:
```
（v1.3.0 移除的是指向 `D:\DropboxRealSync` 的舊鏡像段——該目錄未連接任何 Dropbox 客戶端，每次執行為死程式碼；現行步驟 1 的 `/MIR` 目的端是 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，不是被移除的那一段。）
```

L131:
```
- **自動**：`GameLogBridge_Push` 與 `GameLogBridge_Pull` 皆每 10 分鐘，登入期間持續執行（跟桌面捷徑無關，各自獨立運作）。
```

L145:
```
- `Keep` 子資料夾（含密碼等敏感資訊）會被 `/MIR` 鏡像到 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（即會上雲端），這是使用者明確選擇的決策，不是預設安全建議。
```

L150:
```
**涵蓋**：`Ankulua\0AutoLog` 單向推送（含 NAS 封存 `/MOV /MINAGE:1`）、`Game`(排除0AutoLog) 單向拉回、排程自動觸發、手動立即觸發（桌面合併版+工具資料夾內個別方向版）。
```
