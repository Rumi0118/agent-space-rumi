---
description: Rumi 個人版 session 收尾：/close-session-check 疊加個人化收尾規則，加驗 4 個 repo 的 clone 乾淨度，並串接 framework-verify 與 space-verify。
---

# /close-check-rumi

依序執行下列七步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 主動把三層拉到完全同步，非只讀；步驟 3、4 在 verify 判定非 `OK`（含 `DIRTY`）時，會接著執行對應的 install 動作把狀態拉齊，並非只讀；步驟 5 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。

## 1. 個人化 session 收尾檢查

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

執行 `/close-session-check`。其既有四個 intent 的判斷邏輯不變，只在本次執行疊加下列「Session 收尾要求」作為補充規則——規則對應到既有 intent，不新增 `§X` 段落：

> 【Session 收尾要求】
> 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。
> 2. 封存後才刪：殘留檔（Plan/Evidence/Draft）有保留價值 → 依規定封存；不知道存哪裡可以存 `/home/jenkins/agent-space-rumi/archived`。刪除原始檔＋新增 tarball 路徑必須同一個 commit 發布。
> 3. 只刪零價值本地檔：本地檔無額外價值，或已完成封存 → 才可刪除。「遠端已有 commit」不算零價值的理由。能確定用不到 → 直接刪除；刪除本身有疑慮（無法確認是否仍被排程工作／其他 session／未來計畫依賴，或單純無法百分之百確認零價值）→ 不必停下來問使用者，直接用 `synology-agent-script` 的 `archive-move` action（壓縮→搬到 NAS 網路分享→雜湊核對→核對通過才清空本機）處理。
> 4. 刪除被擋 → 不跳過：Hook 攔截或指令失敗 → 移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`，之後再清。
> 5. `/wiki-save` 兩層，各自獨立觸發：
>    - 第一層：每個具體發現，當下直接存檔，不用等其他事做完。
>    - 第二層：Intent 1-4 掃描一輸出完，立刻做整串對話的通盤回顧＋ `/wiki-save`。不等使用者回覆、不等 Intent 4 項目處理完，這層沒有前提條件。

## 2. 四個 repo 的三層完全同步

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

對下列四個 repo，把「本地 Windows clone（若存在）／NAS 端 working tree／上游 `git.synology.inc`」三層主動拉到完全同步，不只是檢查回報：

- `/home/jenkins/agent-framework`
- `/home/jenkins/agent-knowledge`
- `/home/jenkins/agent-workspace`
- `/home/jenkins/agent-space-rumi`

處理原則：

- NAS 端有未提交異動 → 直接在 NAS 端原生 commit 並 `pull --rebase` + `push` 到上游，不透過 `synology-git-backend.ps1` wrapper（透過本機 git-bash 呼叫已知有假成功風險）。
- 本地 clone 純落後 NAS（本地無未提交/未追蹤異動）→ `fetch` 後用 `git merge --ff-only` 收斂；若本地有未提交/未追蹤內容導致無法快轉，不強制清除，列出本地異動檔案清單與落後的 commit 數/摘要，停下回報供使用者決定。
- 本地 clone 有 NAS 沒有的內容 → 本地 clone 無法直接 push 到 NAS（topology 限制：origin 指向 NAS 自己 checkout 中的 working tree，會被拒絕），需把差異內容（用 git index 取出正規化過換行符號的版本）上傳到 NAS，由 NAS 端做唯一一次 commit+push；本地 `fetch` 後，若工作區乾淨，先建立時間戳記備份分支（例如 `backup/pre-sync-<YYYYMMDD-HHMMSS>`）保留本地這批獨有內容，再用 `git checkout -B <branch> origin/<branch>` 對齊到 NAS 剛提交的新版本——本地原內容已完整保留在備份分支，不會遺失；若本地工作區有未提交異動導致無法這樣做，不強制覆蓋，列出檔案清單停下回報。
- 本地與 NAS 互有對方沒有的 commit（`DIVERGED`）→ 先做一次可還原的 `git merge --no-commit --no-ff` 測試合併，核對沒有衝突標記、雙邊獨有內容都保留；若合併結果與 NAS 現況逐檔案相同（代表內容已透過其他管道到齊），`merge --abort` 後，比照上一條先建立備份分支保留本地獨有 commit，再用 `checkout -B` 對齊到 NAS 現況，不必重複發布；若測試合併本身有衝突，`merge --abort`，列出衝突檔案清單與雙邊各自的 commit/diff 摘要，停下回報，不自動決定合併策略。

四個 repo 都確認三層 HEAD 一致、`git status` 全乾淨才算完成；没有本地 clone 的 repo 只需 NAS↔上游兩層一致即可。

## 3. agent-framework 部署驗證

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

先執行 `/framework-verify`。若結果非 `OK`（含 `DIRTY`），接著執行 `/framework-install` 把 agent-framework 拉齊，再把 install 的結果一併納入步驟 7 的回報。

## 4. agent-space-rumi 部署驗證

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

先執行 `/space-verify`。若結果非 `OK`（含 `DIRTY`），接著執行 `/space-install` 把 agent-space-rumi 拉齊，再把 install 的結果一併納入步驟 7 的回報。

## 5. 待辦分類記錄

執行過程中若遇到 agent 沒有能力直接處理的事情（例如：被 hook/自動模式權限分類器擋下、需要人工判斷才能定案的合併衝突或治理資產版本落差、其他 session 併發中尚未完成的工作等），依現象分類，逐項寫成三段式（現象／為什麼 agent 不能直接處理／建議下一步）記錄到 `agent-space-rumi/project/close-check-rumi` 的待辦事項（沿用該專案既有的 `items/close-check-rumi-item-N-<slug>.md` 編號命名慣例並更新 `STATE.md` 索引；有既有項目關聯時用 `[[slug]]` 互相參照）。本 command 執行完使用者即關閉視窗、不會回覆，這一步不等待使用者確認、沒有前提條件，記錄內容必須交代完整（現象、原因、建議下一步都要寫清楚），不能只留標題或摘要等使用者事後補完。

本步驟是任何需要日後人工裁示（人工判斷／決定）事項的唯一合法落地機制——這類事項唯有在本步驟寫成檔案才算真正記錄下來；尚未落地到檔案的事實，不得只留在對話回覆裡、等待步驟 6 轉述。

本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對：
1. 列出 `items/` 與 `archive/` 目錄下所有 `close-check-rumi-item-*.md` 實際檔案（排除 `README.md`、`_` 開頭與 `.basehash` 側車檔）。
2. 核對 `STATE.md` 每一列連結實際指向的檔案是否存在（DANGLING：連結指向不存在的檔案）；核對上述實際檔案是否都至少被 `STATE.md` 一列連結引用（ORPHANED：檔案存在但未被任何索引列引用）。
3. 若有 ORPHANED 或 DANGLING，當場修正（補上遺漏連結或移除失效連結），不留到下一輪才發現。

（註：`skills/project-run/script/check-state-items-consistency.ps1` 的連結比對正則只認 `items/(todo|done)-*.md` 格式，與本專案 `items/close-check-rumi-item-N-<slug>.md` + 完成後移至 `archive/` 的既有命名慣例不相容——實測對本專案執行會把全部現存 item 檔案連同 `items/README.md` 一律誤判為 ORPHANED（正則從未匹配 `STATE.md` 任何連結），因此本步驟不直接呼叫該共用 script，改用上述本專案專屬的核對邏輯，避免把跨專案共用的 script 行為綁死成本專案命名慣例的特例。見 `project/close-check-rumi/archive/close-check-rumi-item-47-item-numbering-race-no-lock.md`。）

## 6. permission allow rule 稽核整理

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

執行 `/permissions-organize`，依 `permission-lifecycle` SKILL §C-3 稽核並整理 allow rule 清單。本步驟會寫入 user-wide `settings.json`（新增/移除 allow rule、更新 watermark、視情況清除 audit flag），非唯讀。將其固定格式完成回報一併納入步驟 7 的回報。

## 7. 回報

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

彙整本步驟之前、本次執行所有步驟的實際狀況為一份結構化報告，回報給使用者——每一個已執行的步驟都要逐項涵蓋在內，不要用固定的步驟範圍彙整（例如先前版本寫死「步驟 1-4」，導致後來新增/調整順序的待辦分類步驟被略過），以免之後步驟增減或順序調整時又遺漏。各步驟依其自身段落開頭標示的性質（唯讀、主動同步三層、或 verify 判定非 `OK` 時才接著執行對應 install 進行修改）呈現各自的實際執行結果。

回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 5 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
