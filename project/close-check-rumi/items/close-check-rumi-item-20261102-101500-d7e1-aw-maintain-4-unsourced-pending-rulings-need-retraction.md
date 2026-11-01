# agent-workspace-maintain 的 4 條待裁決是 agent 自己發明的阻礙（違反 simply-check），需撤回並讓 4 項回到可跑

## 現象

2026-11-01 對 `/home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain` 跑 `/auto-project-run --run`，下列 4 項被寫入 `## 待裁決`（`- [ ] 2026-11-01`）而停下：

- `todo-agent-workspace-stash-project-running-state`（commit `5c87f31f`）：建議新增 `stash-list`／`stash-show`／`stash-drop` 三個 backend action，屬新增機制；現成唯讀工具（find／grep／read）未試完。
- `todo-framework-verify-nas-master-behind-own-upstream-not-reported-20261022`（commit `a1e615ef`，由 fork 寫）：把使用者 10/29 已裁示的「每次都查，含 SessionStart」寫成設計衝突。
- `todo-project-systematize-skill-extraction-planning-command`、`todo-01intro-install-update-repair-triad`（commit `decd21ab`）：貼同一段「commit 留給 review 問 push 與發布即 push 互斥」，未讀 item 內容、未試流程；「本機 clone 髒、hook 禁止編輯」不構成阻礙，因發布走 `sync-upload-ahead -TempWorktree` 不碰本機 clone。

2026-11-02 使用者以 simply-check 質問，確認這些待裁決沒有出處、是自己發明的中間產物。另外 `asset-set-bullet-41` 以放寬斷言（`-ge 42`、`v\d+\.\d+\.\d+`）封存為 DONE（`1ce17ad6`），同屬 simply-1 `no` 未修。

```reverify
manual: 需讀 NAS agent-workspace-maintain 上 4 個 item 的 ## 待裁決 是否仍有 2026-11-01 的 - [ ] 條目，本機無完整 clone
```

## 為什麼 agent 不能直接處理

撤回要改 4 個 item 並發布，並需決定 bullet-41 是否重開（動 governed asset 須走 asset-set + execute-division）；收尾 session 沒有人可確認，且使用者尚未對「撤回」表態。

## 建議下一步

1. 對 4 項撤掉 2026-11-01 的 `- [ ]` 條目（改 `- [x]` 並註明「無出處，撤回」），讓它們回到可跑，再依現成工具真正跑 `/project-run`。
2. bullet-41 重開，斷言改為與目前 asset-set 版本與條數精確比對，不放寬。
3. 機制：待裁決條目須附已試的現成工具與 exit 輸出、衝突的 SPEC／使用者原話出處；不得跨 item 貼同一段；fork 零工作不得回報待裁決。經 asset-set + execute-division 改 `/auto-project-run` 與 `list_runnable.py`。
