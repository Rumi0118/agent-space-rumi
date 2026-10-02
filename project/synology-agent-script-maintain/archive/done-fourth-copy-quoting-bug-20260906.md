---
source: STATE.md
source_heading: "2026-09-06 新增待辦：`~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 本機第四份副本仍帶未修復的括號路徑 quoting bug，版本號標示與內容不符"
original_date: 2026-09-06
status: done
disposition_note: 後續由2026-09-07 F-O4-1章節修復
---

## 2026-09-06 新增待辦：`~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 本機第四份副本仍帶未修復的括號路徑 quoting bug，版本號標示與內容不符

**來源**：`20260830-sgb-lock-closure-decision` Contract（`07-plans/20260830-sgb-lock-closure-decision/20260830-sgb-lock-closure-decision.md`，round4 QA 核准，commit `69b9b35`）O4 執行（嘗試把 `02-project/one-shot/20260830-sgb-lock/` 改名為 `(done)20260830-sgb-lock/`）中發現，disposition: defer（F-O4-1，超出該 Contract targets 範圍，另開一次性專案處理）。

**現象**：本次執行實際呼叫的是本機 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`（非本檔案上方「三份部署點」懸案追蹤過的 `03-skills`／`06-utils`／已封存的 `C:\ClaudeCode\work-script\synology-git-backend\`——是**先前從未被本專案追蹤過的第四個本機路徑**），呼叫 `write` action 對含括號的目的地路徑（`.../(done)20260830-sgb-lock/...`）觸發 `mkdir -p $parentDir`（該檔案第 942 行）未加單引號的 remote bash 語法錯誤，與本檔案上方第 617-661 行記錄、已於 2026-09-04 O3/O4 redo 修復的同一類 bug 完全同源。

**版本號矛盾**：該本機副本檔案 header 標示 `(v2.8.0)`——這正是上方第 649 行記錄「06-utils/03-skills 兩個實體部署點」修復後的版本號；但同一輪記錄明確寫「本機 work-script 副本」修復後版本號是 `v2.0.0 -> v2.0.1`，兩者皆非 `~/.claude/tools/` 這份副本目前的版本狀態。也就是說：這份副本的版本號字串與其實際內容（未套用括號/`mkdir` quoting 修法）不一致，可能是手動複製舊檔案但誤貼了新版本號標籤，或是從某個已修復副本複製後又被其他改動覆蓋回舊邏輯——確切成因尚未查證。

**待辦**：
1. 盤點 `~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 這份副本的來源與用途（是否為某個 skill/wrapper 的固定呼叫路徑、是否有其他機器上也有同名副本），比照本檔案既有「三份部署點」的追蹤方式正式納入清單（目前至少應是四份，不排除更多）。
2. 修復該副本的 `write`（line 942）以及可能同樣未修的其他 action（`read` 917、`list` 971、`remove` 981/985、`archive-plan` 1098、`push-files` 迴圈 1271、`Get-RemoteFileHash` 324）——修法比照上方第 631-642 行已驗證過的單引號包裹寫法。
3. 修復後重新驗證含括號、含空白路徑的 `write`/`mkdir` 全流程，並更新版本號使其真實反映內容（不要只改數字）。
4. 完成後才能回頭處理 `02-project/one-shot/20260830-sgb-lock/` 改名為 `(done)` 前綴的收尾動作。

**disposition: defer**（超出本次任何既有 Contract targets 範圍，需另開一次性專案，targets 明確指向這份本機工具檔案本體）。

**與同一份 Contract 的另一組獨立 finding 交叉參照**：同一輪 `20260830-sgb-lock-closure-decision` Contract 的 O1b 稽核，針對同一個檔案（`C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`）另外發現了版本/capabilities 分岔（finding `F-O1b-SHA256`／`F-O1b-2`：本機版本 `2.8.0` 落後 remote 兩處部署點 `2.10.0` 兩個 minor version，缺 `write-commit`/`verify-published`/`delete-branch`/`publish-partial-force`，但本機反而多出 remote 已移除的 `move` capability），disposition 同為 defer，理由同樣是「此腳本本體不在該 Contract targets 範圍內」。這是**同一份本機檔案、同一輪 Contract 各自獨立發現的兩組不同性質問題**（本條是 quoting bug，F-O1b-2 是版本/功能落差），下方待辦清單第 1 項「盤點」時應一併處理，不要只修 quoting 卻忽略版本已落後兩個 minor version、缺少多個新 action 的事實。

**2026-10-03 收斂**：本條記錄的根因——`~/.claude/tools/synology-git-backend/` 這份獨立於 canonical 的本機第四份副本——已隨 `items/done-fourth-copy-junction-migration-20260908.md` 子項 2 Junction 化收斂消失（獨立拷貝已搬移歸檔，`synology-agent-workspace` 改走 Junction 呼叫 canonical）。quoting bug 本身症狀已隨根因消失，不需要再單獨修復。

---

