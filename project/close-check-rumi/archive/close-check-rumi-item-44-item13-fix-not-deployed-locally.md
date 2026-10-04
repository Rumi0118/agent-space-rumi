# item 44：item 13 修復未落地到本機部署副本——`close-check-rumi.md` 仍讀到過期路徑

## 現象

2026-10-02 本次 `/close-check-rumi` 執行到步驟 1「Session 收尾要求」規則 1 時，依本 session 載入的
`close-check-rumi` command 文字，要把 Intent 2 固定動作待辦存到
`/home/jenkins/agent-workspace/personal/Rumi/synology-agent-script-maintain`——這正是
[[close-check-rumi-item-13-stale-script-maintain-path]] 已於 2026-10-01 標記「已解決」的那個過期路徑
（commit `733e90b` 理應已訂正為 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`）。

實際用 `synology-git-backend.ps1 -Action read` 直接讀取 NAS 端
`agent-space-rumi/commands/close-check-rumi.md` 現況確認：**NAS 端內容已經是訂正後的新路徑**
（第 16 行確實寫 `agent-space-rumi/project/synology-agent-script-maintain`），commit `733e90b`
的修復本身沒有問題、也確實在 NAS 上生效。

但本機（Windows）兩份副本都還是訂正前的舊路徑文字：
- `C:\Users\Synology\.claude\commands\close-check-rumi.md`（Claude Code 實際載入執行的部署副本）
- `C:\Users\Synology\.claude\agent-space-rumi\commands\close-check-rumi.md`（本機 clone 的工作副本）

也就是說，問題不是 item 13 的修復本身失敗或回歸，而是**本機這台機器的 agent-space-rumi 三層同步
（NAS → 本機 clone → 本機部署副本）沒有把 2026-10-01 之後 NAS 的新 commit 拉下來、裝回部署位置**。
本次 session 一開始載入 command 文字時，吃到的就是本機這份落後的部署副本，因此才又誤判要寫到已過期的
`agent-workspace/personal/Rumi/...` 路徑——本次已自行用 grep/list 驗證並改用正確現存路徑執行
（詳見 [[todo-backlog-stop-manual-identity-params]] 同輪的 Intent 2 記錄），未實際寫入錯誤位置。

## 為什麼 agent 不能直接處理

本機三層同步（NAS↔本機 clone↔本機部署副本）的拉齊動作本身就是 `/close-check-rumi` 步驟 2
（`agent-space-rumi` 三層完全同步）與步驟 4（`/space-verify` → 非 `OK` 時 `/space-install`）
所涵蓋的職責，不應該在步驟 1（純只讀的 session 收尾檢查）階段就動手改本機檔案——步驟執行順序是
先讀出問題現象、記錄下來，實際拉齊同步要等到後續步驟 2／4 執行時才做，避免跳過步驟順序直接修改。
另外，即使本步驟內同步完 commands 目錄，**本次 session 已經載入到 context 裡的 close-check-rumi
command 文字本身也不會因為本機檔案事後更新而重新整理**——同一個 session 內沒有「重新讀取已載入的
command/skill 文字」的機制，這部分屬於 agent 執行環境本身的限制，不是光靠同步本機檔案就能在本次
session 內解決的事。

## 建議下一步

1. 執行本 command 步驟 2／4 時，確認 `agent-space-rumi` 本機 clone 與 NAS 的三層同步狀態，若本機落後
   NAS（预期至少落後 commit `733e90b` 這一筆），依步驟 2「本地 clone 純落後 NAS」處理原則
   `fetch` 後 `git merge --ff-only` 收斂；收斂後需確認本機部署副本
   （`C:\Users\Synology\.claude\commands\close-check-rumi.md`）是否有獨立的安裝/部署步驟
   （類似 `/framework-install`／`/space-install`）要重跑，才會把 clone 的新內容複製到實際部署位置，
   不能只同步 clone 卻漏了部署這一步。
2. 建議使用者裁示：是否要在 `/space-verify` 或 `/framework-verify` 的檢查範圍內，新增一項「本機部署
   副本 vs 本機 clone 內容雜湊比對」，才能在三層同步「完全一致」的既有判準裡，把「clone 已同步但部署
   副本沒跟著更新」這個子狀態也納入判定，否則未來同類治理資產修復仍可能重演本次「NAS 已修好、本機
   執行時仍讀到舊版」的落差。
3. 本次已確認實際影響範圍有限——本 session 全程改用 grep/list 驗證過的現存路徑執行，未誤寫入已過期
   位置，此項僅為記錄部署落差本身，不代表本次 Intent 2 待辦記錄有誤。

## 補充（2026-10-02，另一輪 `/close-check-rumi` 執行，接續上一輪之後）

本輪步驟 2 複查 `agent-space-rumi` 本機 clone（`C:\Users\Synology\.claude\agent-space-rumi`）時，
重新確認上一輪記錄的 `DIRTY` 狀態（`skill/synology-agent-script/script/synology-agent-script.ps1`
未提交修改＋未追蹤測試檔 `skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1`）依然
存在，並補上一個上一輪未及核對的面向：這批未提交內容**不是單純的部署落差殘留**，而是實質的
in-progress 功能開發——

- `git log` 顯示本機獨有、尚未推送的 2 個 commit：`2f0fce6`（"sync-script mechanization:
  git-sync-status classifier, local-side convergence, NAS-side actions (WIP)"）、`f931f4b`
  （"synology-agent-script-maintain: 新增待辦 - close-check-rumi 步驟2機械部分腳本化"）。
- `git status --short --branch` 為 `## master...origin/master [ahead 2, behind 62]`——同時「領先」
  與「落後」，是 `DIVERGED`，不是上一輪建議步驟所假設的單純「本機落後 NAS」。
- 未提交的修改/新檔內容（`Get-AheadFileClassification`／`Do-GitSyncUploadAhead` 兩個函式、測試檔頭
  註解 "Branch 4 (local-ahead-upload-glue, 2026-10-02)"）與
  `project/synology-agent-script-maintain/items/todo-close-check-rumi-step2-sync-script-20261001.md`
  第 3 點「`LOCAL_AHEAD` 的收斂」描述的機械化邏輯直接對應，應是有人正在依該既有待辦進行實作。

**修正上一輪建議下一步第 1 點**：上一輪建議「本機落後 NAS → `fetch` 後 `git merge --ff-only` 收斂」
不適用於目前狀態——`DIVERGED` 加上工作區有未提交內容，依步驟 2 處理原則「本地有未提交/未追蹤內容
導致無法安全快轉，不強制清除」，本輪同樣判斷為不可自動 fetch/merge/測試合併，避免與他人（很可能是
使用者本人）正在進行中的功能開發混在一起、事後難以乾淨分離。本輪對此 clone 未做任何操作。

**狀態更新**：上一輪「建議下一步」第 1 點描述的「本機落後 NAS → ff-only 收斂」情境需等這批 WIP 的
作業者自行決定提交或捨棄之後才會成立，在那之前維持現狀、不強制處理；第 2、3 點建議不變。

## 關聯（本輪新增）

- `project/synology-agent-script-maintain/items/todo-close-check-rumi-step2-sync-script-20261001.md`：
  本輪確認這批未提交內容正是該待辦第 3 點的進行中實作雛形。
- [[close-check-rumi-item-35-agent-space-rumi-local-clone-conflict]] /
  [[close-check-rumi-item-37-agent-space-rumi-uncommitted-nas-rev-sync]]：同樣是 agent-space-rumi
  本機 clone 的落差，但分屬不同機器（`C:\Users\User\...`）、不同時間點、已解決的另一個實例，與本項
  是同一支 clone 但不同時間切面的觀察，不要合併視為同一件事。

## 補充（2026-10-03，重新執行 `/close-check-rumi` 核對）

重新核對本機 `agent-space-rumi` clone（`C:\Users\Synology\.claude\agent-space-rumi`）：上一輪記載的
2 個未提交 commit（`2f0fce6`、`f931f4b`）已不再是「未提交」狀態——同一批 `git-sync-status` 系列
機械化開發已持續進行並全部提交完成，目前是 7 筆本機獨有 commit（`f931f4b`→`47c02f2`，由舊到新），
工作區完全乾淨（無未提交/未追蹤內容）。`DIVERGED` 本身沒有解決，反而因為本機持續開發、NAS/上游
也持續有新 commit 落地，分歧從上一輪的「ahead 2, behind 62」擴大為「ahead 7, behind 144」。

這 7 筆本機獨有 commit 與其對應的真實衝突檔案清單，正是
[[close-check-rumi-item-51-agent-space-rumi-diverged-real-conflict]] 記錄的那一份——本項描述的
「item 13 修復未落地到本機部署副本」這個核心問題（本機三層同步落後）依然成立且依然是阻塞主因，
但具體的收斂動作已與 item 51 完全重疊，後續請併入 item 51 的「建議下一步」一併裁示合併策略，不需要
為本項單獨再做一次分析。本項維持在 `items/`。

## 補充（2026-10-04，一併參照 item 51 新進度）

[[close-check-rumi-item-51-agent-space-rumi-diverged-real-conflict]] 本次新增一筆
2026-10-04 補充：6 個衝突檔中的 5 個（governed-asset 半部）已依 Option 1 人工合併並透過
`/execute-division`+`/execute-item` 正式發布完成；但 `agent-space-rumi` clone 本身對 origin
的 git 層 `DIVERGED` 未受影響，仍 `STILL_BLOCKED`，需使用者裁示三選項之一。本項內容不再需要
單獨更新，後續一律看 item 51 的最新狀態即可。

## 已解決（2026-10-04，隨 item 51 併案結案）

使用者裁示採 Option 3，item 51 已完整執行並正式結案（backup 分支
`backup/pre-item51-option3-reset-20261004-121135`、NAS commit `578b7c3`→`7d0aeec`、本機 clone
對齊至 `origin/master`，詳見該項目 2026-10-04「解決」段落）。本項記載的「本機三層同步落後」核心
問題已隨 git 層 `DIVERGED` 一併解決（本機 clone 現已與 origin 完全一致），且自 2026-10-03 起即已
註記與 item 51 完全重疊、併入其裁示，故隨 item 51 一併結案，移至 `archive/`。
