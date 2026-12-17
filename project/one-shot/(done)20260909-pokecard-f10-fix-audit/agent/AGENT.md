# AGENT — 新 session 進入點

> 讀取順序：本檔 → `runtime/RESUME.md` → 需要動手改東西時讀 `agent/PROJECT.md`

## 這是什麼

稽核「Claude 在同一個 session 裡剛完成的 F10 三輪修復＋三次獨立審核」這整套流程與聲明本身是否合法、是否真的驗證過，**不是**重新修 `PokeCard.py` 的邏輯。稽核對象是**過程**（有沒有照規則走）與**聲明**（有沒有 overclaim），不是重新評價程式碼修法本身的技術正確性（那已經被三輪獨立審核做過了）。

## 紅線

1. **不能自我背書**：本專案的稽核者（QA subagent）不得因為「前面已經有三輪獨立審核通過」就直接採信、跳過自己這輪的核對——三輪審核本身的執行方式合不合規，正是這次要稽核的對象之一。
2. **凡能開檔案核對的，不能只看自述文字採信**——`RESUME.md`/`PROCESS_LOG.md` 裡「已完成」「CORRECT」等文字本身不是證據，證據是實際的 commit diff、agent 回覆全文、規則檔內容。
3. **三條絕對禁令**（`commands/project-run.md` 步驟 2.3、4.3）貫穿全程：不允許跳過任何一項該做的檢查；不允許縮小驗證或審核的涵蓋範圍；不允許檢查內容不確實。
4. 本專案是 `project/one-shot/`——做完就結案，不會反覆執行；完工依 `commands/close-one-shot.md` 收尾。
5. 稽核發現的任何 finding，不論最終 disposition 是 fix/accept/defer，都必須記錄，不得因為「看起來只是小事」而省略。

## 稽核對象（Contract 已鎖定範圍，見 `plans/pokecard-f10-fix-audit/pokecard-f10-fix-audit.md`）

- `game-automation` repo（`D:\Dropbox\ImageShare\Dropbox\Game`）的 3 個 commit：`d88628a`、`bb3216d`、`c05a187`
- 本 session 對這 3 個 commit 各自派出的獨立審核 subagent，其 prompt 與完整回覆內容
- `workflow-backup` repo 裡，本 session 對 `project/repeatable/game-automation/pokecard/runtime/{RESUME,PROCESS_LOG}.md` 的每一次更新（對應 commit：`b7a413e`、`9cc4977`、`5a6e986`、`c05a187`〔pokecard 專案自己的 push 記錄裡叫這個名字但是不同 repo 的同名 commit，需以 workflow-backup repo 的實際 commit hash 為準〕、`49ac4c9`、`0ea6bc8`）
- 本 session 對使用者說過的每一句包含完成類用語（已修復／已解決／CORRECT／已確認…）的訊息全文
- 對照規則檔：`project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 8）、`commands/game-shared-change-guard.md`、`CONTRACT.md`（root 級）
