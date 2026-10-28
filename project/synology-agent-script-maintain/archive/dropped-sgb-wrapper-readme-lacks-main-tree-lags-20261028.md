# synology-agent-script 的 README 沒寫 MAIN TREE LAGS UPSTREAM 與 git-sync-upload-ahead 的上游 tip 規則

## 現象

（2026-10-28，/project-run 處理 todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025 的 /gate-qa 第 1 輪 note，不影響該 item 的判定，依 project-run 第 6 節另開）：Contract 標準 8 的字面寫兩個資產的 SKILL 與 README 都要說明規則；wrapper 的 `SKILL.md` 已寫（v1.3.9 段），`skill/synology-agent-script/README.md` 沒有 `MAIN TREE LAGS UPSTREAM`，也沒有任何 `git-sync-*` 動作的說明（grep 為 0）。gate 兩位審查者各自把它列為 note（qa-15.8、qa-19 附帶）。

## 方向

在 wrapper README 補一段 git-sync-upload-ahead 取 base 的規則（比對真上游 tip、落後報 MAIN TREE LAGS UPSTREAM 與 merge-ff 補救、領先報 NOT PUSHED TO UPSTREAM），並讓 `docs-real-upstream-tip.ps1` 把 README 也納入斷言。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:5, item:9; Synology-git-backend-SPEC.md §8 last line (implementation, SKILL, tests) | deviation: SPEC §8 requires the SKILL to be updated, not the README, and the wrapper SKILL already states the rule. Adding the rule to the README and a new README assertion in `docs-real-upstream-tip.ps1` has no source, and deleting the item replaces it.

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：本輪 simply-check（見上方答案行）判定本項要求的限制或機制沒有 SPEC 章節或使用者原話出處，可由刪除或「未檢查」註記取代。使用者裁示（2026-10-28，AskUserQuestion 原文選項）：「全部封存 dropped（建議）」。
