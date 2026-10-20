# project-run 輕量化收尾後的非阻塞後續觀察（README 用語、Tier 3 超 6 步、Contract phase commit 歧義、最終 QA 涵蓋）

## 現象
2026-10-12 完成 todo `project-run-lightweight-process-token-budget`（已封存為 done-，agent-framework 71dde96、agent-workspace b1316d5）後，留下下列未處理的非阻塞觀察：
1. `skills/project-run/README.md` 約第 10、14 行仍寫 `items/todo-<slug>.md`，與新的檔名前綴進度制（todo→contract→plan→execute→qa→done→archive）措辭不一致。
2. 「階段結束 commit」在 Contract 階段有歧義：§15 的 Tier 紀錄 commit 與 §12 轉資料夾 commit 兩者哪個算階段結束，SPEC 未明講；§12 轉資料夾 commit 是否同步更新 STATE.md 連結未驗證。
3. SPEC §4.1「Tier 3 超過 6 步改升 Tier 2」沒有對應 item 或註記，機制是否落到 gate/腳本未確認。
4. 最後沒有再跑一次對照整份 plan 的 fresh qa-coverage-verifier（gate-maintain 已 PASS，但屬逐輪局部驗證）。
重驗方式：`grep -n "todo-<slug>" ~/.claude/agent-framework/skills/project-run/README.md`；其餘三點為人工讀 SPEC/SKILL，無法機械重驗。

## 為什麼 agent 不能直接處理
均屬改動 agent-framework 共用治理檔（project-run README/SPEC/SKILL，Tier 1 風險）；本次 close-check 流程不得動手修改，且第 2、3 點需要先決定規範意圖再改。

## 建議下一步
另開 `/project-run` Tier 1 項目於 project-running-maintain：先修 README 措辭，再釐清第 2、3 點並在 SPEC 明定，最後跑一次對照整份 plan 的 fresh qa-coverage-verifier 收尾。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```
