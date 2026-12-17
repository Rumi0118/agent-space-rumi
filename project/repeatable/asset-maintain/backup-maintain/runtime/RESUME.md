# RESUME — 最權威進度／下一步

> **這份是進度的唯一權威**。與其他檔案衝突時以本頁為準。
> 每個 session 結束前必須更新。
> ⚠️ 回報落後數字前先重新 `git fetch origin && git fetch nas` 現場查證，不要沿用下面的舊數字。

**最後更新**：2026-09-10（現場查證，非推算；session `claudecode-a3`）

---

## 現在的狀態

- `origin/main` = `58649cd`
- `nas/main` = `5a6e986`（**未變**——沒有人動過 NAS push）
- **NAS 落後 origin 24 個 commit**（`5a6e986..58649cd`），卡點仍是同一個 `d14018d`（根因未變）：
  - `d14018d`——把新 plan 的 Contract 檔跟 evidence 檔綁在同一個 commit，違反 `CONTRACT.md` I-1 規則 1，被 NAS pre-receive hook 拒絕（真違規，不是 hook bug——見下方「跟 I-1-1 的另一個 bug 是兩回事」）
  - 其餘 23 個 commit 是 `d14018d` 之後多個其他 session 陸續疊上去的正常工作（`pokecard-f10-*`、`game-shared-change-guard`、`claude-fail-count` 等），與事故本身無關
  - **落後數字持續增加中，屬預期之內**——沒有人在修，origin 每有新 push 這個數字就再長；`tmp-split` 分支現在已經落後 `origin/main` 16 個 commit（原本建立時基準是 `54db8c5`），要用時需要重新接上（見下方「下一步」步驟 2）
- **GitHub 是完整、正確的狀態**，NAS 落後不影響資料安全。使用者 2026-09-09 決定「今天先不管」；2026-09-10（本次 session）使用者被獨立問到同一件事時**再次選擇不處理**（見下方「本次 session 的獨立發現」），決定維持不變。

### 跟 I-1-1 的另一個 bug 是兩回事——不要混為一談

2026-09-08～09 另外處理過**同一條規則 I-1-1、但不同的 bug**：`EARLIER=$(git rev-list "$OLDREV".."$COMMIT" -- "$PLAN_MD" | tail -n +2)` 在「此 commit 本身不碰 `PLAN_MD`」的常見情況下會把唯一一行早期 Contract commit 誤刪，造成**假陽性 REFUSE**（明明有 Contract 卻判定沒有）。這個 bug 已修好並部署（commit `307547e`，備份見 `settings/nas-hooks-backup/update.bak-20260909`），現行 NAS hook 已是修補版（`grep -n "PARENT=" hooks/update` 可確認）。

**這個修好的 bug 不影響 `d14018d` 的判定**——`d14018d` 是 Contract 與 Evidence **真的綁在同一個 commit**，沒有先後關係可言，修補前後對這個案例判定結果一樣是 REFUSE，而且判定是對的。兩者是同一條規則底下的兩個獨立問題：一個是 hook 邏輯錯誤（已修好），一個是提交紀律真違規（未修，等使用者決定）。

### 本次 session 的獨立發現（2026-09-10）

`claudecode-a3` session 這次**先**收到跨 session 訊息（來自 `GF2`）回報「NAS push 被 I-1 規則 1 擋下」，**獨立**查證（未讀過本專案文件）才發現：
1. GF2 一開始懷疑是 hook bug，經查證後確認是上面「另一個 bug」（`tail -n +2`），已修好部署（`307547e`）。
2. 隔天 GF2 又回報**另一個**被擋的案例（就是 `d14018d`），本 session 獨立核對 `git show --stat d14018d`、`git diff-tree` 確認**是真違規、不是誤判**，並用 `AskUserQuestion` 問使用者三個處理選項（NAS hook 加一次性 hash 白名單／改寫歷史強推／先擱置）。**使用者選擇不回答、直接說要關閉 session**——回頭發現本專案（`backup-maintain`）早在 2026-09-09 就已經完整記錄同一件事、甚至已經準備好 `tmp-split` 分支的修復方案，使用者當時已決定「今天先不管」。本次的提問其實是重複發問，只是問的時候不知道已有記錄。

**教訓**：下次遇到「NAS push 被擋」類問題，**動手查證前先 Glob `project/repeatable/asset-maintain/backup-maintain/`**——這是本專案存在的目的（`INDEX.md` 開宗明義說「追蹤 NAS 落後現況」），這次繞了一圈才發現有現成記錄，浪費了一次不必要的使用者提問。

## 已經準備好、可直接接續的修復

本地已經做完 `d14018d` 的拆分重建，**不需要重算**：

- `tmp-split` 分支（本地）：9 個 commit（`5a6e986` → `05df32c`），其中 `d14018d` 已拆成 `5e0ada4`（只含兩份 plan 的 `## Contract` 檔）→ `6b461c8`（其餘所有修復＋evidence），後續 7 個原 commit 依序 cherry-pick 接上。已用 `git diff --quiet 54db8c5 tmp-split` 驗證樹狀內容與原本的 `main` 尖端逐位元組一致。
- `backup-pre-split-54db8c5` 分支（本地）：原始（未拆分）`main` 尖端的安全備份，指向 `54db8c5`。

## 下一步（要修的時候，不用主動催）

1. **確認沒有並行 session**：`ListAgents` + 檢查各 session `isRunning` + 查 `Z:\Claude-code-work\.push-owner`（存在且 10 分鐘內視為有人在動，跳過）
2. **確認 `origin/main` 沒有再往前**：`git fetch origin`，若 `origin/main` 已不是 `54db8c5`，`tmp-split` 需要重新接上新的 commit（用同一套 cherry-pick 手法），不能直接用舊的 `tmp-split`
3. 條件都滿足 → 把下面三行交給使用者手動執行（force push 類指令規定使用者自己跑，不能由 Claude 直接執行）：
   ```bash
   git -C "C:\ClaudeCode\workflow-backup" branch -f main tmp-split
   git -C "C:\ClaudeCode\workflow-backup" checkout main
   git -C "C:\ClaudeCode\workflow-backup" push --force-with-lease=main:<執行當下的 origin/main tip> origin main
   ```
4. origin 確認 push 成功後，照 `claude-backup` SKILL 第二章 lock 協議 push nas main（這次應該不會再被 I-1 擋，因為 `tmp-split` 裡的 commit 順序已經合規）
5. 清掉 `tmp-split`／`backup-pre-split-54db8c5` 兩個本地分支

## 未提交的變更

本次（2026-09-10）對本檔的更新尚未 commit——待連同 `PROCESS_LOG.md` 一起 commit。
