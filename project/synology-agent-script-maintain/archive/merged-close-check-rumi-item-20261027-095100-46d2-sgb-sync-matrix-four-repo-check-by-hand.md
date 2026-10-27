# 四個 repo 三層同步檢查沒有一支指令，每輪收尾手動跑 16 次以上呼叫

## 現象
- 2026-10-27 `/close-check-rumi` 步驟 2，要確認 agent-framework、agent-knowledge、agent-workspace、agent-space-rumi 三層（NAS working tree／上游／本地 clone）HEAD 一致且 status 乾淨。目前只能對每個 repo 分別呼叫 backend 的 `status`、`rev-parse -Ref HEAD`、`rev-parse -Ref origin/master`、`verify-published`，再對本地 clone 跑 `git rev-parse HEAD`、`git status`，4 個 repo 共 16 次以上呼叫，每次都重帶 host/port/user/key/RemoteRoot。
- 這是不需要判斷的固定動作：輸入是固定的 4 個 repo，輸出是一張「repo／NAS HEAD／上游 tip／本地 HEAD／status 是否乾淨／是否一致」表。
- 本輪實測中 agent-knowledge 在檢查途中被別的 session 推進（c59e5f7 到 21fdfb6），逐項手動跑時第一次 `verify-published` 失敗、第二次回 `FETCH_HEAD is not a commit`、第三次才通過；單一指令一次取齊同一時間點的值，可以直接標出「檢查途中 HEAD 移動」。

```reverify
check: nas grep -F sync-matrix /home/jenkins/agent-space-rumi/skill/synology-git-backend/synology-git-backend.ps1
still-true-if: empty
```

## 為什麼 agent 不能直接處理
- 修法是在 `synology-git-backend.ps1`（或 `synology-agent-script`）新增 action，屬於共用治理資產，要走 `/asset-set` + `/execute-division`，收尾 session 不能直接改；「加入待辦」只是記錄這個固定動作存在。

## 建議下一步
- 在 backend 新增唯讀 action `sync-matrix`（參數：repo 清單，預設四個 repo；可選本地 clone 根目錄），輸出每個 repo 一列：NAS HEAD、上游 tip、本地 HEAD、NAS status 是否乾淨、本地 status 是否乾淨、`OK`／`BEHIND`／`DIVERGED`／`MOVED-DURING-CHECK`；結束碼 0 只在全部 `OK`。
- 驗收：對四個 repo 跑一次，輸出與手動取得的值一致，並有一個 HEAD 在檢查途中移動的測試案例。

## 2026-10-27 合併

2026-10-27 `/auto-project-run` 第 13 輪：本項與 [todo-four-repo-three-layer-sync-script-20261016](../items/todo-four-repo-three-layer-sync-script-20261016.md) 是同一個機制，合併過去，後續在該 item 追蹤。
