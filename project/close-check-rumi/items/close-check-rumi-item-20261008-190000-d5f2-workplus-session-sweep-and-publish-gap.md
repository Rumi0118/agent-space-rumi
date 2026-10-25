# close-check-rumi 2026-10-08 19:00 收尾：agent-workspace 掃入他人 WIP、publish -IgnoreNoise rebase 缺口、agent-knowledge 發布授權

## 現象
1. 本 session（workplus-bug-report / test_0023 草稿）收尾同步 agent-workspace 時，NAS working tree 有另一併發 session 持續改動的檔案（`asset-maintain/project-running-maintain/items/todo-qa-misses-process-requirements/item.md`、`common/claude-fail-count/INDEX.md`、`categories/scope-confirmation-before-action.md`）。依步驟 2 規則以 `git add -A` 在 NAS 原生 commit 並 push（commit `bb2c7b5e`、`d23d7ece`）；第一次 commit 後該 item.md 又被改動，導致 `pull --rebase` 報 unstaged changes，需第二次 commit 才推送成功。
2. `synology-git-backend publish -IgnoreNoise` 之後內建 `pull --rebase` 在 working tree 有他人未暫存改動時失敗（已知缺口，本 session 內重現多次），每次需手動 SSH `git push origin master`。
3. agent-knowledge 的 `synology-office/synoagentcli/SKILL.md`／`USER-PROMPT.md` 本 session 異動已由他人／前次流程發布（commit `2848f4f`，HEAD `2eb6434`），但 `asset-maintenance` 內 todo `todo-publish-synoagentcli-gotchas-agent-knowledge` 仍描述為「未發布」。

## 為什麼 agent 不能直接處理
1. 掃入他人 WIP：該檔案屬併發 session 的進行中工作，是否已完成、內容是否適合進 master 只有該 session／使用者知道；agent 無法判斷，且之後也無法在不干擾對方的情況下回退。步驟 2 規定的 `add -A` 與「不夾帶他人未完成內容」互相衝突，屬規則設計層面的取捨。
2. publish rebase 缺口需要修改 synology-git-backend 內建流程（改用 `--autostash` 或在 push 前 stash），屬治理資產版本變更，需走資產修改流程與 QA。
3. todo 狀態更新涉及 asset-maintenance 專案，且需先驗證 `2848f4f` 確實涵蓋該 todo 全部範圍（含 `workplus issue create --help` 必填欄位是否已補）。

## 建議下一步
1. 對 `bb2c7b5e`／`d23d7ece` 內非本 session 的三個檔案，請原 session 確認內容；若不當，用 revert commit 處理，不改寫歷史。並建議把步驟 2 改為「NAS 端 working tree 有非本 session 異動時，只 commit 本 session 檔案，其餘列入待辦」。
2. 在 synology-git-backend 的 publish 流程對 `pull --rebase` 加 `--autostash` 並補測試。
3. 下次 session 先 `git log -- synology-office/synoagentcli` 驗證 `2848f4f`，若涵蓋則封存該 todo；否則補 `issue create --help` 必填欄位後再結案。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261008-190000-d5f2-workplus-session-sweep-and-publish-gap.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-d5f2 | delegate/ccr-cls-d5f2/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-d5f2` 已上本地佇列，回收前不要自行製作。
