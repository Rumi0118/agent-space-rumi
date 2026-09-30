# space-verify 判定 DIRTY：agent-space-rumi 本機 clone 有來源不明的 STATE.md.remote-latest 殘留檔

## 現象

本輪（2026-09-30，本機 C:\Users\User\...）執行 `/space-verify` 步驟1同步層檢查，
`sync-status.ps1 -ClonePath C:\Users\User\.claude\agent-space-rumi -IgnorePatterns
(*.basehash, publish-ignorenoise-audit.log, auto-sync-cache.json)` 回報 `DIRTY`。
`git status --porcelain` 顯示唯一一筆未追蹤項目：

```
?? project/close-check-rumi/STATE.md.remote-latest
```

檔案 mtime 為當日 23:40（發現當下的幾分鐘前），大小 53294 bytes，內容與同目錄現行
`STATE.md` 逐段比對後確認「有差異」（`diff` 非 identical）。接著執行 `/space-install`
（`bootstrap-install.ps1`），如預期正確判斷 `sync-status=DIRTY` 後拒絕並中止，未觸碰
任何部署目標（`RESULT: REFUSED (sync-status=DIRTY)`）——這一步行為正確，不是本項目要
記錄的問題本身。

## 為什麼 agent 不能直接處理

- 這個檔名（`.remote-latest` 後綴）研判是某次 `close-check-rumi` 執行為了核對「NAS 端
  STATE.md 最新內容」而暫存下載到本機的比較用副本，但無法確認：(a) 是哪一次執行、
  哪個 session 建立的；(b) 建立當下是否仍在使用中、比對流程是否已完成。
- `project/close-check-rumi/` 這個目錄本身已有多筆既有紀錄（[[close-check-rumi-item-4-host-repo-peer-inprogress]]、
  [[close-check-rumi-item-15-fe8c65b-bundled-commit]]、
  [[close-check-rumi-item-18-state-md-stash-conflict-corruption]]）證實同一天內有多個
  session 併發對這個目錄做 git 操作，且已發生過併發覆寫、stash 衝突標記混入 commit 等
  實際事故。在無法排除「這是另一個仍在進行中的 session 的比對用暫存檔」之前，依補充
  規則 3（只刪零價值本地檔，需先確認無額外價值），不能自行判定刪除。
- 檔案本身不影響 `agent-framework`/其他三個 repo 的同步狀態，只卡住這一台機器
  `agent-space-rumi` 的 `/space-verify`／`/space-install` 判定為 `OK`；`bootstrap-install.ps1`
  的拒絕分流本身運作正常（設計上就是遇到 DIRTY 先拒絕不動作），不是這個腳本的缺陷。

## 建議下一步

使用者確認以下兩者之一後即可解決：
1. 若確定目前沒有其他 session 正在使用這份比較檔（例如已完成的舊比對、或使用者自己
   知道是哪次操作留下的），可授權直接刪除 `project/close-check-rumi/STATE.md.remote-latest`，
   刪除後 `/space-verify` 步驟1 應會回到 `OK`。
2. 若這份檔案其實是某個仍在進行中的比對流程的一部分，應保留，並在該流程完成後由
   當事 session 自行清理；本項目屆時可標記已解決。

## 來源

2026-09-30 `/close-check-rumi` 步驟4 執行時發現（本機 C:\Users\User\...）。

## 解決記錄（2026-09-30，本輪 `/close-check-rumi` 核對）

本輪查明：此殘留檔正是本 session 稍早在本輪執行中，對同一台機器（`C:\Users\User\...`）
`agent-space-rumi` clone 執行 `synology-git-backend.ps1 write-commit`（欲更新
`project/close-check-rumi/STATE.md`）時，因本機檔案帶有 CRLF 換行符號、與遠端登記的
基準雜湊不符而被腳本拒絕、自動下載的比較用副本——不是其他仍在進行中的 session 遺留物。
問題已排除（改用正規化為 LF 的暫存檔重新登記基準、成功完成 write-commit），殘留檔
已從本機刪除。建議下一步第 1 點的判斷成立，予以關閉。
