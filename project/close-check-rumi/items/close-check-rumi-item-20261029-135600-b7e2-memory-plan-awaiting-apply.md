# MEMORY 歸類計畫表已產生，待使用者確認後另行執行 `/memory-consolidate --apply`

## 現象

2026-10-29 /close-check-rumi 步驟 2：三台機器的 MEMORY 快照已匯集，分別是 10202-DT-005（11 檔，12:15）、10206-DT-016（88 檔，12:08）、10401-DT-010（71 檔，10:59，含 2 處 `[REDACTED]`）。

計畫表 `project/close-check-rumi/memory/PLAN.md` 已在 12:32 寫成，共 223 行：

- 合併後共 152 條。
- 各歸宿：過期 45、SKILL 31、wiki 30、留在 MEMORY 28、專案 10、待你決定 8。
- 衝突 6 處（C1～C6）。
- 預期異動約 168 個檔案。

另外，計畫表產生後，第四台機器 10202-DT-007 才在 12:11:39 補上快照，共 70 檔，見 commit `7eee94b`；本表**未涵蓋**該機條目，PLAN.md 開頭已加註說明。相關的併發上傳問題見 [[close-check-rumi-item-20261029-153500-e7b4-concurrent-machines-upload-guard-stale-and-lock-contention-on-memory-plan]]。

收尾流程不執行 `--apply`。目前沒有任何條目歸位，各機 MEMORY 也都沒有刪除。

```reverify
check: grep -l 待你決定 C:/Users/rumilu/.claude/agent-space-rumi/project/close-check-rumi/memory/PLAN.md
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

`--apply` 會做三件事：寫入 SKILL、專案與 wiki 歸宿，刪除各機 MEMORY 條目，並產生 `_pending-removal.txt`。

計畫表裡有 8 條「待你決定」和 6 處衝突，需要使用者做價值判斷，例如：

- 自動 commit/push 的授權範圍（C5）。
- `feedback-delete-no-archive`（C6）。
- 跨機偏好是否改放全域 CLAUDE.md。

收尾時沒有人能確認這份計畫，依 `/close-check-rumi` 步驟 2 不得自行套用。

## 建議下一步

1. 閱讀 `PLAN.md` 的「待你決定」列與衝突 C1～C6，在表內填入裁示。
2. 先重跑不帶參數的 `/memory-consolidate`，把 10202-DT-007 的 70 檔併入計畫表，再另開 session 執行 `/memory-consolidate --apply`。
3. 套用完成後，其他兩台機器下次跑 `/close-check-rumi` 時，會依 `_pending-removal.txt` 刪除各自的本機條目。
4. 套用完成後，若 PLAN.md 已清空或已移除，本 item 的 reverify 就會轉為 RESOLVED，下一輪收尾時自動封存。

## 追加（2026-11-12，/close-check-rumi 步驟 2）

10202-DT-005 快照新增 `C--ClaudeCode/feedback_backup_and_branch_disposal.md`（備份／分支殘留處理規則），計畫表 `memory/PLAN.md` 已補註為待確認列；仍需使用者另行執行 `/memory-consolidate --apply`（先重跑不帶參數版本把四台機器最新快照併入計畫表）。
