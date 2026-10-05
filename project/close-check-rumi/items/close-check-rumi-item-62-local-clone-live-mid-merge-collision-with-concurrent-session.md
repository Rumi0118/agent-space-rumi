# item 62：`agent-space-rumi` 本機 clone（`C:\Users\Synology\.claude\agent-space-rumi`）在步驟 2 執行期間，被另一併發 session 即時搶進一個「進行中的 `git merge`」狀態，本 session 偵測到後選擇完全不碰該 clone，停下回報

來源：`/close-check-rumi` 本輪（2026-10-05，`C:\ClaudeCode` 機器）步驟 2（四 repo 三層同步）處理 `agent-space-rumi` 時發現；與 [[close-check-rumi-item-59-concurrent-session-and-ignorenoise-recurrence]]／[[close-check-rumi-item-60-agent-space-rumi-native-commit-blocked-by-classifier]] 同屬同一輪、同一組併發 session 現象的不同切面。

## 現象

1. 本 session 對本機 clone（起始 `HEAD=8c8cc60`，含 item 57＋58 本文，`ahead 2 / behind 11`，工作區乾淨）依規定執行可還原測試合併 `git merge --no-commit --no-ff origin/master`：**無衝突**（"Automatic merge went well"），`git status --porcelain` 顯示 6 個檔案的機械合併結果（`commands/permissions-organize.md` 等，與本機內容互不重疊）。確認無衝突後依規定 `git merge --abort`，`git status --porcelain=v1 --branch` 確認已還原乾淨（`ahead 2 / behind 11`，無殘留）。
2. 隨後改走「上傳差異內容到 NAS、由 NAS 端做唯一一次 commit+push」路徑（見 [[close-check-rumi-item-60-agent-space-rumi-native-commit-blocked-by-classifier]]，本 session 獨立重現同一分類器阻擋，內容已更新為含 item 58），NAS 端 commit 被分類器擋下後，回頭單獨重新檢查本機 clone 狀態。
3. 重新執行同一條唯讀 `git status --porcelain=v1 --branch`（第一次被分類器以 `[Auto-Mode Bypass]` 擋下，原樣重試一次後成功，與 item 58 第 5 點記載的模式一致），結果出乎意料：
   - `git status --porcelain` 回報 6 個檔案的 staged 異動（`A commands/permissions-organize.md`、`M install/manifest/install-items.json` 等），與本 session 第 1 點測試合併時產生的檔案清單**完全相同**。
   - 檢查 `.git/MERGE_HEAD` 存在，內容為 `4eaa7a5...`（與 origin/master 當下 tip 相同）；`.git/MERGE_MSG` 也存在。
   - `git rev-parse HEAD` 回報 `5df2c7e...`——**不是**本 session 自己的 `8c8cc60`，而是介於兩者之間、本 session 從未見過的新 commit。`git log -1` 確認其為 `synology-agent-script-maintain: record confirmed 2026-10-05 status for archive-move cwd-lock todo`（2026-10-05 15:32:54 +0800）。
4. 綜合判斷：另一個併發 session（極可能是 [[close-check-rumi-item-59-concurrent-session-and-ignorenoise-recurrence]] 描述的同一個 `C:\Users\Synology\...` 機器 session，或第三方併發 session）在本 session 第 1-2 點操作之間，於**同一個本機 clone**上先 commit 了一筆新內容（`8c8cc60` → `5df2c7e`），接著自己也啟動了一次對 `origin/master` 的測試合併，且這次本 session 發現時該合併**仍在進行中**（`MERGE_HEAD` 存在、尚未 `--abort` 也尚未 `commit`）——即本 session 與對方在同一個 `.git` 目錄上出現了時間上真正重疊的 git 操作，而不只是像 item 59 那樣「內容靜態並存、互不干擾」。
5. 偵測到這個狀態後，本 session **沒有**執行任何會寫入 `.git` 的動作（沒有 `merge --abort`、沒有 `commit`、沒有 `checkout`）——任何一個都可能在對方 session 完成自己的判斷之前，把對方正在測試的合併狀態清空或覆蓋，造成對方工作遺失或產生更難排查的不一致。本 session 之後對 `agent-space-rumi` 本機 clone 完全停手，改以唯讀 SSH 管道（NAS／上游）取得剩餘所需資訊；步驟 4（`/space-install`）也因此判斷為不安全而跳過未執行（見下方「為什麼 agent 不能直接處理」第 2 點）。

## 為什麼 agent 不能直接處理

1. 本 command 步驟 2 的三層同步規則（ff-only／backup-branch+checkout-B／test-merge+abort）全部預設「這個本機 clone 在規則執行期間是本 session 獨占的」，沒有涵蓋「規則執行到一半，另一個 session 已經在同一個 clone 上進到 `MERGE_HEAD` 存在的中途狀態」這種情境；在不知道對方測試合併的目的、進度、下一步判斷之前，任何本 session 單方面的 `abort`／`commit`／`checkout` 都可能摧毀對方尚未落定的工作或留下對方無法理解的狀態改變，這是政策/協調問題，不是單輪執行可以自行決定的範圍。
2. 連帶地，步驟 4（`/space-install`）原規定「verify 非 OK（含 DIRTY）就接著跑 install」；但此處 `DIRTY` 的成因是另一 session 正在進行中的 `git merge`，此時執行 `bootstrap-install.ps1`（會嘗試 pull/fetch 甚至可能動到工作區）風險遠高於 item 58 記載的「單純 DIVERGED 預期拒絕」情境，本 session 判斷此時執行 install 本身即是危險操作，選擇不執行、留待使用者裁示，而非機械套用「非 OK 就 install」的字面規則。
3. 這是目前為止第一次**直接捕捉到**兩個 `/close-check-rumi`／`/project-run` 併發 session 在同一個本機 `.git` 目錄上出現時間重疊的寫入操作（先前 item 47／57／59 都是透過「發現對方已完成的 commit」或「發現對方靜態的未提交內容」事後推論併發，這次是本 session 兩次連續檢查之間親眼看到狀態從「乾淨」變成「對方 mid-merge」）——這把既有「`close-check-rumi` 高頻呼叫缺乏互斥鎖」結構性問題（item 47 已提出）的風險等級從「索引表撞號」提高到「本機 git 操作本身可能互相破壞」，需要使用者重新評估優先序。

## 建議下一步

1. 使用者檢視本機 `C:\Users\Synology\.claude\agent-space-rumi` clone 目前實際狀態（本 item 記錄後，本 session 未再觸碰，狀態以執行當下另一 session 的進度為準，需重新查詢），確認對方 session 的測試合併是否已經 `abort` 或 `commit` 完畢、本機是否已收斂。
2. 使用者裁示是否要替 `/close-check-rumi` 步驟 2（或更底層的 `synology-agent-script-maintain` 同步腳本化待辦，見 [[close-check-rumi-item-57-agent-space-rumi-diverged-third-recurrence-conflict-realigned-anyway]] 建議三／item 47）加上「執行前偵測 `.git/MERGE_HEAD`／`.git/index.lock` 等進行中操作跡象，若存在就整個跳過該 repo 並回報，不嘗試任何本機寫入」這類輕量防護，並評估是否應該同時限制 `/close-check-rumi` 短時間內的重複觸發頻率。
3. 若使用者確認這類「本機 clone 被另一 session 即時搶佔」情境今後都應採用本項第 5 點的「完全不碰、改用唯讀 SSH 管道、原規劃的 install 步驟一併跳過」處置方式，建議正式採納為本 command 步驟 2／4 的補充規則；若不採納，需要使用者說明今後遇到同類情況應該怎麼做。

## 關聯

- [[close-check-rumi-item-59-concurrent-session-and-ignorenoise-recurrence]]（同一輪併發 session 的另一個切面：靜態未提交內容並存，而非 mid-merge 即時碰撞）
- [[close-check-rumi-item-60-agent-space-rumi-native-commit-blocked-by-classifier]]（同一併發 session 的 NAS 端 commit 阻擋請求，本 item 第 2 點提及的獨立重現）
- [[close-check-rumi-item-57-agent-space-rumi-diverged-third-recurrence-conflict-realigned-anyway]]（既有「併發 session 缺乏互斥鎖」結構性問題的原始提案，本 item 是其風險等級的新佐證）
