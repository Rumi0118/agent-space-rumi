---
description: Rumi 個人版 session 收尾：/close-session-check 疊加個人化收尾規則，加驗 4 個 repo 的 clone 乾淨度，並串接 framework-verify 與 space-verify。
---

# /close-check-rumi

依序執行下列八步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 套用本機 MEMORY 的刪除清單、上傳本機 MEMORY 快照並更新計畫表，非只讀（寫入本機 MEMORY 與 agent-space-rumi 的 `project/close-check-rumi/memory/`，不執行 `--apply`）；步驟 3 主動把三層拉到完全同步，非只讀；步驟 4、5 在 verify 判定非 `OK`（含 `DIRTY`）時，會接著執行對應的 install 動作把狀態拉齊，並非只讀；步驟 6 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 另會先重驗既有待辦、自行封存現象已不成立者（寫入 `items/`／`archive/`／`STATE.md`）；步驟 7 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。

## 1. 個人化 session 收尾檢查

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

執行 `/close-session-check`。其既有四個 intent 的判斷邏輯不變，只在本次執行疊加下列「Session 收尾要求」作為補充規則——規則對應到既有 intent，不新增 `§X` 段落：

> 【Session 收尾要求】
> 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
> 2. 封存後才刪：殘留檔（Plan/Evidence/Draft）有保留價值 → 依規定封存；不知道存哪裡可以存 `/home/jenkins/agent-space-rumi/archived`。刪除原始檔＋新增 tarball 路徑必須同一個 commit 發布。
> 3. 只刪零價值本地檔：本地檔無額外價值，或已完成封存 → 才可刪除。「遠端已有 commit」不算零價值的理由。能確定用不到 → 直接刪除；刪除本身有疑慮（無法確認是否仍被排程工作／其他 session／未來計畫依賴，或單純無法百分之百確認零價值）→ 不必停下來問使用者，直接用 `synology-agent-script` 的 `archive-move` action（壓縮→搬到 NAS 網路分享→雜湊核對→核對通過才清空本機）處理。
> 4. 刪除被擋 → 不跳過：Hook 攔截或指令失敗 → 移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`，之後再清。
> 5. `/wiki-save` 兩層，各自獨立觸發：
>    - 第一層：每個具體發現，當下直接存檔，不用等其他事做完。
>    - 第二層：Intent 1-4 掃描一輸出完，立刻做整串對話的通盤回顧＋ `/wiki-save`。不等使用者回覆、不等 Intent 4 項目處理完，這層沒有前提條件。

## 2. MEMORY 快照上傳

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

依 `/memory-consolidate` 的步驟 1 處理本機 MEMORY：先套用本機 `machines/<COMPUTERNAME>/_pending-removal.txt`（有清單才做，依清單刪除本機對應 MEMORY 條目並回報），再上傳本機 MEMORY 快照到 `project/close-check-rumi/memory/machines/<COMPUTERNAME>/`，並更新 `project/close-check-rumi/memory/PLAN.md` 計畫表。本步驟放在四 repo 同步之前，讓快照 commit 在同一輪被同步。

本步驟**不執行 `--apply`**（寫入歸宿、刪 MEMORY 需要使用者確認計畫，收尾中沒有人可確認）。計畫表有待確認列時，依步驟 6 的待辦記錄規則落地一筆待辦，提醒使用者另行執行 `/memory-consolidate --apply`。

## 3. 四個 repo 的三層完全同步

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

對下列四個 repo，把「本地 Windows clone（若存在）／NAS 端 working tree／上游 `git.synology.inc`」三層主動拉到完全同步，不只是檢查回報：

- `/home/jenkins/agent-framework`
- `/home/jenkins/agent-knowledge`
- `/home/jenkins/agent-workspace`
- `/home/jenkins/agent-space-rumi`

處理原則：

- **他人併發未提交內容一律不碰（優先於下列所有原則）**：NAS 端的未提交異動逐檔判斷，只有「確認沒問題」的檔案才可 commit——即確認為本 session 自己寫的，或能由 `git log`／STATE／item 對應出作者 session 已結束且內容完整（非半寫入）。凡別的 session 很可能還在寫的檔案（近期 mtime、他機近期 commit、相關程序如測試仍在執行、無法確認歸屬）一律跳過：不 commit、不 push 該檔案、不 stash／checkout／reset、不 `pull --rebase`（autostash 會動到它們），只記錄並依步驟 6 落地成待辦（現象寫明檔案清單、最後修改時間與判斷依據）。判定不到時視為「可能還在寫」。該 repo 本輪以「有他人 WIP，未完全同步」計。
- NAS 端有未提交異動且已逐檔確認沒問題 → 在 NAS 端原生 `git commit -m <msg> --only -- <確認的路徑>` 只 commit 這些檔案，再 `push` 到上游，不透過 `synology-git-backend.ps1` wrapper（透過本機 git-bash 呼叫已知有假成功風險）；工作區有被跳過的他人 WIP 時不用 `pull --rebase`，push 被拒就跳過並記錄。
- 本地 clone 純落後 NAS（本地無未提交/未追蹤異動）→ `fetch` 後用 `git merge --ff-only` 收斂；若本地有未提交/未追蹤內容導致無法快轉，不強制清除，列出本地異動檔案清單與落後的 commit 數/摘要，停下回報供使用者決定。
- **本地 clone 是唯讀鏡像**：本地 Windows clone 無法直接 push（origin 指向 NAS 自己 checkout 中的 working tree，會被拒絕），所有修改一律在 NAS 端做、由 NAS 端唯一一次 commit+push；本步驟對本地 clone **只做 `fetch` 並對齊到 NAS 現況，不測試合併、不 commit**。
- 本地 clone 出現 NAS 沒有的內容（本地獨有 commit，含 `DIVERGED`）屬於違反上條的異常：工作區乾淨時，先建立時間戳記備份分支（例如 `backup/pre-sync-<YYYYMMDD-HHMMSS>`）保留這批內容，再用 `git checkout -B <branch> origin/<branch>` 對齊到 NAS 現況，**不做 `merge --no-commit` 測試合併，也不自動把本地獨有內容發布到 NAS**；並依步驟 6 落地成待辦，寫明備份分支名稱與獨有 commit 摘要，由使用者日後裁示該內容是否需經 NAS 端重做。若本地工作區有未提交異動導致無法對齊，不強制覆蓋，列出檔案清單停下回報。

四個 repo 都確認三層 HEAD 一致、`git status` 全乾淨才算完成；没有本地 clone 的 repo 只需 NAS↔上游兩層一致即可。（被上條跳過的他人 WIP 不算 dirty，該 repo 其餘部分仍須一致，並於步驟 6 記錄待辦。）

## 4. agent-framework 部署驗證

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

先執行 `/framework-verify`。若結果非 `OK`（含 `DIRTY`），接著執行 `/framework-install` 把 agent-framework 拉齊，再把 install 的結果一併納入步驟 8 的回報。

## 5. agent-space-rumi 部署驗證

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

先執行 `/space-verify`。若結果非 `OK`（含 `DIRTY`），接著執行 `/space-install` 把 agent-space-rumi 拉齊，再把 install 的結果一併納入步驟 8 的回報。

## 6. 待辦分類記錄

執行過程中若遇到 agent 沒有能力直接處理的事情（例如：被 hook/自動模式權限分類器擋下、需要人工判斷才能定案的合併衝突或治理資產版本落差、其他 session 併發中尚未完成的工作等），依現象分類，逐項寫成三段式（現象／為什麼 agent 不能直接處理／建議下一步）記錄到 `agent-space-rumi/project/close-check-rumi` 的待辦事項（新 item 檔名為 `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 位隨機 hex>-<slug>.md`，以時間戳加短 hash 取代「取現有最大編號加 1」，避免併發 session 撞號；舊有數字編號的檔案維持原名；`STATE.md` 索引列由下方腳本新增，不手動編輯（下方「重驗既有待辦」自行封存時，改該 item 自己已解決列者除外）；有既有項目關聯時用 `[[slug]]` 互相參照）。本 command 執行完使用者即關閉視窗、不會回覆，這一步不等待使用者確認、沒有前提條件，記錄內容必須交代完整（現象、原因、建議下一步都要寫清楚），不能只留標題或摘要等使用者事後補完。

本步驟是任何需要日後人工裁示（人工判斷／決定）事項的唯一合法落地機制——這類事項唯有在本步驟寫成檔案才算真正記錄下來；尚未落地到檔案的事實，不得只留在對話回覆裡、等待步驟 8 轉述。

**重驗既有待辦（先於新增待辦與下方一致性核對）**：進入本步驟時，先對本輪之前就已存在於 `items/` 的每筆待辦，重驗其「現象」是否仍成立；現象已不成立者自行封存，不列入給使用者的待審清單。規則如下：

1. 重驗只限唯讀檢查，一律先跑 `[[close-check-rumi-scan]]` 的 `reverify.py`（對象為 `agent-space-rumi/project/close-check-rumi/items`），Claude 只讀它的結果表，不逐筆讀 item 原文：`RESOLVED` 的 item 才開原文，確認現象屬事實類後再依規則 2 封存；`STILL-TRUE` 保留；`MANUAL`、`NO-BLOCK`、`ERROR` 一律保留。舊 item 沒有 reverify block（`NO-BLOCK`）者，不在本步驟自行推導重驗，保留。
2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連結改指向 `archive/` 下的新路徑）、註明驗證依據與日期（`-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。封存與其 `STATE.md` 變更在同一個 `--only` commit 發布。
3. 一律保留、不得自行封存：現象仍成立、需使用者價值裁示、`無法機械重驗`，或該 item／其索引列有他人併發未提交異動、歸屬不明者（沿用步驟 3 的「他人併發未提交內容一律不碰」，判不準視為可能還在寫）。
4. 本步驟新寫的 item，其「現象」段須附 `reverify` block（格式與 `manual:` 寫法以 `[[close-check-rumi-scan]]` 為準），不再寫自由文字的 `重驗方式`，供日後腳本重驗使用。新 item 寫完後、進入下方一致性核對前，跑 `[[close-check-rumi-scan]]` 的 `check_block.py`（對象同為 `items` 目錄）：有任何 `FAIL` 的 item 當場補齊 block 再重跑，直到 exit 0 才算本步驟完成；不得以「待辦」或回報帶過。
5. 自行封存的 item 於步驟 8 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。

本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
2. 若仍輸出 DANGLING（連結指向不存在的檔案），當場移除失效連結列或補回檔案，不留到下一輪。
3. 腳本須以 exit 0 結束才算完成；索引列的摘要由腳本取自檔案第一行標題，狀態欄位若需更精確，於同一輪手動修飾該列即可。

## 7. permission allow rule 稽核整理

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

執行 `/permissions-organize`，依 `permission-lifecycle` SKILL §C-3 稽核並整理 allow rule 清單。本步驟會寫入 user-wide `settings.json`（新增/移除 allow rule、更新 watermark、視情況清除 audit flag），非唯讀。將其固定格式完成回報一併納入步驟 8 的回報。

## 8. 回報

本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。

彙整本步驟之前、本次執行所有步驟的實際狀況為一份結構化報告，回報給使用者——每一個已執行的步驟都要逐項涵蓋在內，不要用固定的步驟範圍彙整（例如先前版本寫死「步驟 1-4」，導致後來新增/調整順序的待辦分類步驟被略過），以免之後步驟增減或順序調整時又遺漏。各步驟依其自身段落開頭標示的性質（唯讀、MEMORY 快照上傳與計畫表更新、主動同步三層、或 verify 判定非 `OK` 時才接著執行對應 install 進行修改）呈現各自的實際執行結果。

回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 6 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
