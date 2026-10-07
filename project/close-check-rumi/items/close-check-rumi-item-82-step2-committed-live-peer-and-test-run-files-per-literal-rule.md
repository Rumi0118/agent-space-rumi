# item 82：`/close-check-rumi` 步驟 2 照字面把 live peer／測試執行中的未提交檔案一併 commit＋push 到上游，item 81 指出的規則缺口實際造成一次不可逆發布

來源：`/close-check-rumi` 2026-10-07 17:30 前後（`project-running-maintain` 的 `todo-cov-tests-conflict-with-skill-md-current-text` 工作被 Plan QA Gate 卡在 M3 之後）。延續 [[close-check-rumi-item-81-agent-workspace-nas-diverged-9-11-live-peer-wip-and-live-test-run]]，同一規則缺口（也見 item 75、77、79）。

## 現象

- 本輪步驟 2 依 command 文字「NAS 端有未提交異動 → 直接在 NAS 端原生 commit 並 pull --rebase + push」處理，對下列內容做了 commit 並 push 到上游 `git.synology.inc`：
  - `agent-workspace`：10 個 `synocam/synocam-web-ui-autotest/runtime/items/test_*.md` 執行輸出，加 inbox 檔案 `00-SNQ-wiki/inbox/session-20261001-close-check-rumi-6step-sync-verify.md`；同時為了讓三層一致，NAS 工作樹的 commit 被 rebase 到上游，最終 agent-workspace HEAD 為 `746fba5`。
  - `agent-knowledge`：`automation-synoci/test-failure-attribution/SKILL.md`、`USER-PROMPT.md` 的修改（歸屬不明，item 81 已列），最終 HEAD `721c8ed`。
- 本輪執行當下 NAS 上仍有 docker 容器在運作（`gallant_rubin` 啟動僅數分鐘、`cam_debug_master`、`test_master-test_master-1`），代表 synocam 測試輸出可能仍在被寫入；也無法確認 `test-failure-attribution` 的修改是否屬某個仍在進行的 session。
- 四個 repo 最終三層 HEAD 一致、工作樹乾淨：agent-framework `4106c13`、agent-knowledge `721c8ed`、agent-workspace `746fba5`、agent-space-rumi `00ee6e3`；`/framework-verify` 27/27、`/space-verify` 7/7 皆 OK。

## 為什麼 agent 不能直接處理

- 已 push 到上游的 commit 屬於他人（測試 session／peer session）的半成品或半份記錄；若擁有者之後繼續寫入同一批檔案或 amend，會與上游歷史產生衝突，事後回退等於改寫共用歷史，需要使用者裁示。
- 本輪是依 command 字面文字執行，不是 agent 自行加碼；問題在規則本身沒有「擁有者仍在進行中就跳過」的例外，這是治理資產（command／SKILL）的版本落差，agent 不可自行改寫（同 item 77、79、81 的結論）。

## 建議下一步

1. 由使用者確認那批 `test_*.md`、inbox 檔案與 `test-failure-attribution` 修改的歸屬 session；若擁有者回報其後續寫入與上游衝突，用 `git revert` 或由擁有者在乾淨樹上重做，不改寫上游歷史。
2. 與 item 77、79、81 合併裁示：在 `/close-check-rumi` 步驟 2 加上「近 N 分鐘有他人 commit／檔案修改，或相關程序（docker 測試）仍在執行時，跳過並記錄為待辦」的明確規則，走 `/asset-set` + `/execute-division`。
3. 在規則定案前，執行 `/close-check-rumi` 的 agent 遇到此情境時，優先以 item 81 描述的模式處理（跳過並記錄），不是自動 commit。
