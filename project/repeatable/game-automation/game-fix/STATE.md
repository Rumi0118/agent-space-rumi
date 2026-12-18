# STATE — `game-fix` 專案現況索引

## 檔案結構

| 檔案 | 用途 |
|---|---|
| `README.md` | 目標、真相優先序 |
| `SPEC.md`／`SPEC-game-fix.md`／`SPEC-game-log-review.md` | 專案總覽／`/game-fix` 規格（含四項完成標準）／`/game-log-review` 規格；邊界已切開（2026-11-22） |
| `USER-PROMPT.md` | 使用者原話（取自 skills/game-fix/history/requirements-raw.md 的複本，2026-11-22） |
| `agent/AGENT.md` | 動手前規則 |
| `items/` | 待辦 |
| `runtime/PROCESS_LOG.md` | 時間序紀錄；SKILL 端詳細歷史在 `skills/game-fix/history/`（RESUME、PROCESS_LOG、requirements-raw）與 CHANGELOG.md |

## 現況（2026-11-22；使用者決定 game-fix 另開對話專門處理，本 session 轉回 GF）

- 已逐條詢問並套用第 9–31 條裁示，見 requirements-raw.md 與 CHANGELOG.md「simply-check 第三輪」。
- 管轄（2026-11-22 使用者）：`/game-fix` 與 `/game-log-review` 兩個指令與其內容。
- 2026-11-22 已做：收回「能刪的一次刪完」並還原誤刪；兩份 SPEC 邊界重分；`game-fix-maintain-check` 指令刪除（封存 OldData\commands-retired），四項檢查移入 SPEC-game-fix.md 第 4 節；sop-template-recapture 的「前置依賴」段已刪（使用者：「也加到檢查」）。
- 「改完未重跑就說已驗證」：已補 SKILL.md 規則 7 一句；item `todo-fixed-claim-without-rerun-after-final-edit-20261122.md` 已於 2026-12-04 結案封存。
- 「`--all` 沒推進縮短總時間長期 item」（11-20 GF2、11-22 pokecard 共兩次；11-21 使用者已問過）：原因記錄在 [done-all-mode-skipped-efficiency-longterm-item-20261122.md](items/done-all-mode-skipped-efficiency-longterm-item-20261122.md)，只記錄、未改 SKILL。
- 2026-11-24 /game-log-review 在 nikke 直接修：[todo-log-review-started-fixing-20261124.md](items/todo-log-review-started-fixing-20261124.md)
- 2026-11-24 已移出（使用者裁示）：空白禮物盒清單、wheel 56 次空轉兩項屬 pokecard，pokecard 已有對應 item，已併入備註；本專案對應 item 只留 game-fix 文件層部分。
- 2026-11-27 重跑 `/game-log-review nikke`：只 review、未動 .py，規則 4 行為通過，見 [todo-log-review-started-fixing-20261124.md](items/todo-log-review-started-fixing-20261124.md)（原 session 為何動手未查）。
- 2026-11-27 文件層已完成（各 item 內有完成／已解決行）：simply-check-references、game-log-review-clean、rule2-no-verbatim-source、simply-check-not-passed、all-mode-skipped-efficiency（規則側）、fixed-claim-without-rerun（規則側，行為待真實 /game-fix 觀察）。仍待真實使用觀察：realtime-suggestion-unsourced-limits、log-review-suggestion-tuned-timeout。
- 2026-11-27 已封存到 NAS `OldData\game-fix\game-fix-items-resolved\`（均已有完成／已解決紀錄）：simply-check-not-passed、simply-check-references、simply-check-source-scope、game-log-review-clean、rule2-no-verbatim-source、spec-date-quote-missing、spec-stale-rows、new-records-not-simply-checked、workflow-backup-pull-failed。
- 2026-11-27 simply-check game-fix SKILL／SPEC：yes（規則 17 改為「專案常駐文件」；cross-project-item-scope 規則側完成）。

- 2026-11-28 待觀察的 item，確認事件改由各專案的 `items/todo-game-fix-rules-observation-check-20261128.md`（nikke／gf2／pokecard／ankulua-gf／game-scheduler）在實跑時檢查，結果記回本專案對應 item。
- 2026-12-04 review 裡直接改碼並排單跑（pokecard，重犯）：見 [todo-log-review-started-fixing-20261124.md](items/todo-log-review-started-fixing-20261124.md)「2026-12-04 重犯」。
- 2026-12-04 晉升門檻自己發明（pokecard 追蹤列）：`todo-promotion-threshold-invented-20261204.md`（已結案封存）
- 2026-12-04 放棄出口靠證據不靠次數（NIKKE 轉達的使用者要求）：[todo-giveup-exit-needs-evidence-not-attempt-count-20261204.md](../nikke/items/todo-giveup-exit-needs-evidence-not-attempt-count-20261204.md)（2026-12-13 移到 nikke）
- 2026-12-04 結案封存到 NAS `OldData\game-fix\game-fix-items-resolved\`（使用者：「先結案四項」）：all-mode-cross-project-item-scope、fixed-claim-without-rerun、known-to-stall-scheduled-run（確認事件未在實跑看到）、promotion-threshold-invented。
- 2026-12-05 Ankulua 納入：流程對照 `skills/game-fix/references/sop-ankulua.md`、取鎖工具 `work-script/sikulix-lock-holder/hold-lock.ps1`（實測通過）；尚未實際跑過一輪 `/game-fix ankulua-gf`。見 [todo-ankulua-gf-handling-integrate-into-game-fix-20261204.md](items/todo-ankulua-gf-handling-integrate-into-game-fix-20261204.md)。
- 2026-12-05 遠端殘留：清理規則已補、09:06 掃描遠端無開著的視窗；待下次遠端測試觀察。見 [todo-test-leftovers-on-remote-not-cleaned-20261202.md](items/todo-test-leftovers-on-remote-not-cleaned-20261202.md)。
- 2026-12-05 補記 12-04 重犯（提問前沒用 /initiative）：[done-ask-before-initiative-audit-of-fix-20261201.md](items/done-ask-before-initiative-audit-of-fix-20261201.md)；無出處限制的 12-04 重犯原已記在 [todo-realtime-suggestion-unsourced-limits-20261124.md](items/todo-realtime-suggestion-unsourced-limits-20261124.md)。
- 2026-12-13 game-fix 的 `items/` 只放機制本身（SPEC 規則 2）：utility OpenRemote 移到 gf2、popup-windows 移到 game-scheduler、giveup-exit 移到 nikke；force-break、retry-conversion 結案（遊戲端改碼由各遊戲 item 承接）。
- 2026-12-13 結案 4 個機制 item（verify-only、start-with-game-log-review、ask-before-initiative：規則在位；all-mode 效率 item：已觀察到，Nikke 晉升前置移到 nikke speedup item）。（2026-12-13 當時）game-fix 無未結 item。
- 2026-12-14 結案 shared-precondition（流程第 3 列寫明分層判斷與共用入口）；unsourced-retry-counts 觀察中（檢查併入流程第 3 列、第 6 列迴圈回第 3 列；等下一次改腳本的 `/game-fix gf2`）。

## 舊 plans 與 TODO.md 轉入（2026-12-19）

舊備份 repo 的 `plans/` 與 `TODO.md` 依內容性質分到本專案。plan 的完成狀態只認 plan 內的 `status` 記錄：全 GREEN 或帶 `(done)` 才放 `archive/`；有 RED 或沒有 status 記錄的放 `items/`，備註欄寫明。證據檔放 `runtime/plan-evidence/<名稱>/`，圖片與超過 1 MB 的檔案沒有帶入。

| item | 內容 | 備註 |
|---|---|---|
| [items/todo-dismantle-sikulix-game-automation.md](items/todo-dismantle-sikulix-game-automation.md) | 舊 plan：dismantle-sikulix-game-automation | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-dismantle-sikulix-runcmd-dependency.md](items/todo-dismantle-sikulix-runcmd-dependency.md) | 舊 plan：dismantle-sikulix-runcmd-dependency | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-fix-consolidate-spec.md](items/todo-game-fix-consolidate-spec.md) | 舊 plan：game-fix-consolidate-spec | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-fix-wiring-order-20261214.md](items/todo-game-fix-wiring-order-20261214.md) | 舊 plan：game-fix-wiring-order-20261214 | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-script-semaphore-restore.md](items/todo-game-script-semaphore-restore.md) | 舊 plan：game-script-semaphore-restore | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-game-wait-click-fail-reduction.md](items/todo-game-wait-click-fail-reduction.md) | 舊 plan：game-wait-click-fail-reduction | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-sikulix-maintain-method-consolidate-sop-skills.md](items/todo-sikulix-maintain-method-consolidate-sop-skills.md) | 舊 plan：sikulix-maintain-method-consolidate-sop-skills | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-sikulix-maintain-method-reorganize-checklist.md](items/todo-sikulix-maintain-method-reorganize-checklist.md) | 舊 plan：sikulix-maintain-method-reorganize-checklist | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-skill-index-pokecard-desc-fix.md](items/todo-skill-index-pokecard-desc-fix.md) | 舊 plan：skill-index-pokecard-desc-fix | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-utility-openremote-window-check.md](items/todo-utility-openremote-window-check.md) | 舊 plan：utility-openremote-window-check | plan 內沒有 status 記錄，完成與否待判定 |
| [archive/done-oldtodo-40.md](archive/done-oldtodo-40.md) | 舊 TODO.md： 建立 game-automation-ops SKILL（2026-08-20） | 已完成 |
| [items/todo-oldtodo-142.md](items/todo-oldtodo-142.md) | 舊 TODO.md： 評估用VM跑腳本避免佔用桌機 | 待辦 |
| [items/todo-oldtodo-158.md](items/todo-oldtodo-158.md) | 舊 TODO.md： 改善遊戲腳本執行效率(exists/while防呆 vs wait/while完整 | 待辦 |
| [archive/done-oldtodo-196.md](archive/done-oldtodo-196.md) | 舊 TODO.md： SikuliX截圖預設數字檔名難以辨識，想解決命名問題� | 已完成 |
| [items/todo-oldtodo-203.md](items/todo-oldtodo-203.md) | 舊 TODO.md： 清查並封存用不到的圖片資源（家用機負責）：遊戲 | 待辦 |
| [archive/done-oldtodo-261.md](archive/done-oldtodo-261.md) | 舊 TODO.md： 確認 game-automation-ops-skill 計畫是否完成（已確認 2026- | 已完成 |
| [archive/done-oldtodo-307.md](archive/done-oldtodo-307.md) | 舊 TODO.md： F9：battle_self_start 標記檔補逐場 release（2026-09-07 lock r | 已完成 |
| [items/todo-oldtodo-345.md](items/todo-oldtodo-345.md) | 舊 TODO.md： F10：account1 每日任務卡在 friend_click（連續 3 天重現� | 待辦 |
| [items/todo-oldtodo-363.md](items/todo-oldtodo-363.md) | 舊 TODO.md： wait-click fail 逐步收斂（長期工程，一步步來）  | 待辦 |
| [items/todo-oldtodo-439.md](items/todo-oldtodo-439.md) | 舊 TODO.md： sikulix-maintain-method：確認 daily_get 是否撞到「成功後� | 待辦 |
