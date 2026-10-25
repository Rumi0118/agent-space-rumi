# scope-creep 實跑在 Contract 第 5 輪永久停止：需裁示如何打破 contract-3 迴圈，另有 §6 範圍外發現尚未另立 item

## 現象

- `/project-run` 處理 `todo-contract-scope-creep-beyond-user-prompt`（現為 `items/contract-contract-scope-creep-beyond-user-prompt/`），Contract 重起草 8 版，`/gate-contract` 跑滿 5 輪，FAIL 題數 1→1→1→1→2（每輪 contract-3，第 5 輪加 contract-8），依 project-run §16 永久停止於 agent-workspace `5859730`。四項紀錄在該 item 的 `## Contract 重起草迴圈的四項紀錄` 與 `history.md`。沒有 Plan / Execute / QA，agent-framework 沒有任何本 run 的變更（HEAD `6d4473e` 的 local-ai-delegate 提交屬其他 session）。
- 第 5 輪 contract-8 FAIL 的成因是主 session 的錯：v8 dispatch prompt 在「逐字」區塊內夾了自己的範圍指示（違反 §15「輸入不帶結論或範圍指示」），已記入該 item。
- 同時驗證了「todo-every-fail-needs-in-rule-exit-no-ask-loophole」的 §16「On stop」：實跑中每次停下都留下四項紀錄、到上限永久停止並回報，符合設計。
- 根因與建議做法已另立於 agent-workspace `asset-maintain/project-running-maintain/items/todo-contract-redraft-nonconvergent-cumulative-no-lines-and-bounded-contract-3.md`（`f432c15`，STATE.md 已列）；本 item 只補它未涵蓋的部分。
- 尚未另立 item 的範圍外發現（依 §6 本不在本 run 範圍，僅此處落地）：
  1. project-run `README.md` Purpose 條目與 `commands/project-run.md` §3/§4 仍寫「stop, and report to the user」，與新 §16「On stop」不一致。
  2. 對既有 LF 檔寫入必須保留行尾（`583e739` 事故），目前沒有 gate 題或 script 檢查。
  3. `skills/project-run/USER-PROMPT.md:25,34` 與 `todo-qa-gate-enforcement` 的 :44/:51/:149/:740 仍寫「QA subagent 起草 Contract」。
  4. 包裝器 `publish` 會被其他 session 的 untracked 檔案擋住，目前靠 `-IgnoreNoise`；本 run 改走 `push-files` 成功。
  5. v6–v8 的 dispatch prompt 沒有逐字存進 item（只在主 session jsonl），gate contract-11 因此無法從 item 驗證。
  6. gate SKILL「Answer format」第 50 行的註記與雙向 contract-3 的答案格式尚未對齊。
  7. permissions-organize 的 Contract v3 不存在（驗收 4 類問題再度出現）。
  8. 次要：remote `b2-spec-fresh.copy.md` 命名；`_audit.log` 第 149 行行尾多一個 CR。

重驗方式：`git -C ~/.claude/agent-workspace log -1 --format=%h -- asset-maintain/project-running-maintain/items/contract-contract-scope-creep-beyond-user-prompt/item.md` 為 `5859730` 且該 item 的 `## Contract` 仍是「v8 已被取代」stub，即停止狀態成立；發現 1 可用 `grep -n "report to the user" ~/.claude/agent-framework/skills/project-run/README.md ~/.claude/agent-framework/commands/project-run.md` 仍有命中來重驗。

## 為什麼 agent 不能直接處理

- 「怎麼打破 contract-3 迴圈」（例如改 contract-3 的判法、或讓起草者看到累積的否答案清單）是 gate 題目與 §15 的價值取捨，使用者既要求「不新增 gate 題目」又要求不漏，需使用者定奪；改 agent-framework 的 SKILL/GATES 屬治理檔，需使用者授權發布。
- 範圍外發現依 §6 不得在該 run 內處理；各項涉及 agent-framework 治理檔，同樣需授權。
- 該 run 已依 §16 永久停止，不得自行起草第 9 版。

## 建議下一步

1. 使用者在 `todo-contract-redraft-nonconvergent-cumulative-no-lines-and-bounded-contract-3` 擇定做法後授權修 agent-framework，改完再讓同一份 `todo-contract-scope-creep-beyond-user-prompt` 重跑 project-run 當驗收。
2. 上列 8 項發現由使用者決定各自是否另立 `project-running-maintain` item；其中第 1、3 項可併入同一次治理檔修改。
3. 往後 dispatch prompt 的「逐字」區塊只貼原文，不加任何自己的話；改成以位置交付否答案行最能避免此類錯誤（已含在上面既有 item 的建議中）。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

scope-creep 的 /project-run 已結案（`asset-maintain/project-running-maintain/archive/done-contract-scope-creep-beyond-user-prompt/`），§6 範圍外發現已另立並結案（`archive/done-gate-preexisting-inconsistencies-found-in-scope-creep.md`），兩個待辦皆不再成立。
