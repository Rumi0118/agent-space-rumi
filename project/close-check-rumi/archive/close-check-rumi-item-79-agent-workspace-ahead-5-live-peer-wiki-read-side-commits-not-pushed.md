# item 79：`/close-check-rumi` 步驟 2：agent-workspace NAS 領先上游 5 個 commit 且另有未提交異動，來自仍在進行中的併發 session，本輪未推送也未提交

來源：`/close-check-rumi` 2026-10-07 步驟 2（接在 `synology-agent-script-maintain` backend v2.13.0 收尾 session 之後）。同型延續 [[close-check-rumi-item-75-agent-workspace-nas-tree-fourth-concurrent-wip-and-head-diverged]]、[[close-check-rumi-item-77-close-check-commit-concurrent-wip-conflicts-with-item-75]]。

## 現象

- `agent-workspace` NAS 工作樹（master）領先 `origin/master` 5 個 commit，時間為 2026-10-07 14:52-15:03，主旨皆為 `asset-maintenance: wiki-read-side ...`（todo、Contract、Plan、Plan rev2、Plan rev3），本 session 沒有做過這些。
- 工作樹另有 2 筆未提交：`synocam/synocam-web-ui-autotest/runtime/items/test_0029-...-untriaged.md`（修改，+21 行）、`00-SNQ-wiki/inbox/session-20261001-close-check-rumi-6step-sync-verify.md`（未追蹤，歸屬已記在 [[close-check-rumi-item-78-agent-workspace-cross-repo-inbox-file-unclear-owner]]）。
- `agent-knowledge` NAS 工作樹有 1 筆未提交（上述 inbox 檔案的刪除，同 item 78）。
- 三層檢查結果：`agent-framework`、`agent-space-rumi` 本地／NAS／上游 HEAD 一致且乾淨（space 本地僅有一個未追蹤的 runtime 檔，見 item 80）；`agent-knowledge`、`agent-workspace` 無本地 clone，只看 NAS↔上游。
- 本輪**沒有**推送那 5 個 commit、也沒有提交 test_0029 與 inbox 兩筆。

## 為什麼 agent 不能直接處理

- 那 5 個 commit 是另一個 session 在幾分鐘前才做的、仍在 Plan QA gate 流程中的工作；代為 `push` 會把對方還在修訂的計畫稿提前發布到上游，之後對方 rebase／amend 會與上游歷史衝突。
- test_0029 修改屬 synocam 測試的執行資料，與前述同步無關，擁有者是跑測試的 session，先前輪次（item 77）的作法已證明代為提交容易與擁有者的後續提交衝突。
- command 步驟 2 文字要求「NAS 端有未提交異動就直接 commit＋push」，未區分「擁有者 session 仍在進行中」的情況，這個規則缺口已是第三輪遇到（75、77、79），需要使用者裁示 command 要不要加例外。

## 建議下一步

1. 等 `wiki-read-side` 那條 session 結束後，由它自己的收尾 push；或使用者確認可由本 command 代推。
2. test_0029 修改請跑測試的 session 提交；inbox 檔案依 item 78 處理。
3. 與 item 77 一併裁示是否在 `close-check-rumi` 步驟 2 加上「近 N 分鐘內有他人 commit／檔案修改時跳過並記錄」的明確規則（治理資產，走 `/asset-set` + `/execute-division`）。

## 補充（同輪 wiki-save）

本輪 `/wiki-save` 的 inbox 筆記已在 NAS 以 `--only` 單檔 commit（`1228697`，`00-SNQ-wiki/inbox/session-20261007-151500-backend-v2130-staged-deletion-fix-and-closeout.md`），同樣**尚未推送**，所以 NAS 現在領先上游 6 個 commit；推送時機同上述第 1 點，推送後這筆才算發布完成。
