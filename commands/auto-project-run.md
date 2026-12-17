---
description: 從指定專案的待辦 item 裡挑一項，用 /project-run 執行，只 commit 與 push 該 item 的檔案，然後結束（不迴圈）。
argument-hint: <專案路徑或其 items 路徑> [選題焦點或附帶排序規則，例如「接下來要讓 X 可以能用」]
---

# /auto-project-run

對 `$ARGUMENTS` 指定的專案，從待辦 item 裡挑一項，用 `/project-run` 執行，做完就結束，不接著做下一項（2026-12-16 使用者指示，原話見 `skill/auto-project-run/USER-PROMPT.md`）。

步驟：讀文件（0）→ 挑一項（1）→ 跑 `/project-run`（2）→ 發布（3）→ 輸出（4）。

## 0. Read gate

Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[auto-project-run]]`, `[[project-run]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.

## 參數

- 第一個絕對路徑：目標專案。給的是 `.../items` 時，以其上一層為專案根目錄。
- 其餘文字（可省略）：選題焦點或附帶排序規則，步驟 1 先套用它再排序。

路徑都是 NAS 端（`/home/jenkins/...`）的路徑；本機沒有對應 clone 時，用 `synology-git-backend` 讀寫。

## 1. 挑一項

候選是專案 `items/` 裡所有仍待辦的 item：檔名（或資料夾名）前綴是 `todo-`、`contract-`、`plan-`、`execute-` 或 `qa-`，item 內不需要有任何額外的指示段。專案 `STATE.md` 的待辦表與 `items/` 對照後列出候選；沒有候選就跳到步驟 4，輸出「沒有待辦 item」。

選一項：

- 前綴是 `contract-`／`plan-`／`execute-`／`qa-`（`/project-run` 進行到一半）的先接續。
- 其餘依下列排序考量：
  0. **基準線紅**：標題以「基準線紅」開頭的 item（修原本就紅的檢查）排在最前面（SPEC 第 3 節）。
  1. **改善後有效果**：能消除或防止多個症狀、能解鎖其他待辦、或修好後讓同類問題不再發生。機制 item 通常優先於它涵蓋的症狀 item。
  2. **能快速完工**：範圍小、依賴已就緒、驗證方式明確。
  3. 有選題焦點或附帶排序規則時，先套用它們再比較上面兩點。

## 2. 跑 /project-run

對選定的 item 照 `/project-run`（`/home/jenkins/agent-framework/commands/project-run.md`）執行，item 內容就是任務。本指令不自己加 AskUserQuestion；`/project-run` 自己規定的開跑前提問照 `[[project-run]]` SKILL 第 6 節。

結果依 `/project-run` 的收尾與 `[[project-run]]` SKILL 第 16 節處理：DONE 或 BLOCKED 就怎麼收；範圍外需求與卡在工具或規則限制，照 SKILL 第 6 節「Use the existing tools before stopping; never hand the work to the user」，現成工具做不到時把缺口記成 item（已有就追加）。

## 3. 發布

有寫入時 commit 與 push，讓其他電腦讀得到：

- `agent-workspace`、`agent-space-rumi`：自動 commit，push 走 `synology-git-backend`。
- 其他 repo：照該 repo 既有的規則；需要使用者同意才能 push 的，在輸出註明「尚未 push」。

只 commit 這一項動過的檔案，不碰別人的未提交內容。

## 4. 輸出

做完這一項就結束，不回頭挑下一項。輸出：

- 一行：選了哪個 item、為什麼是它。
- 結果（DONE／BLOCKED）與 commit。
- 剩下的待辦 item 數。
