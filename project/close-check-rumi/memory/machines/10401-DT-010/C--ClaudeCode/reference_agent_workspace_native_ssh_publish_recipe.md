---
name: reference-agent-workspace-native-ssh-publish-recipe
description: 【僅限使用者當下明確同意才可用，預設不可用】agent-workspace repo 原生 ssh/scp 多檔案 publish 流程；預設一律走 synology-git-backend
metadata:
  node_type: memory
  type: reference
  originSessionId: a1dba3c3-eae5-40b0-93c1-48a785531ccd
  modified: 2026-10-14T09:21:36.096Z
---

**⚠ 2026-10-14 降級：這不是預設做法。** 只有使用者在當下明確同意「改用原生 ssh」時才可使用。預設一律走 `synology-git-backend`，wrapper 出錯或缺功能要回報缺口，不可自行繞過。詳見 [[feedback-nas-rw-must-use-backend-not-native-ssh]]。曾因把此流程當預設，在旁支對話直接 ssh 推了三個 commit，超出使用者「走 synology-git-backend」的授權範圍。

以下為歷史紀錄的流程（RemoteRoot=`/home/jenkins/agent-workspace`），僅供使用者同意時參考：

1. baseline 檢查：`ssh -p 23231 -i ~/.ssh/id_ed25519 root@rumi725p.synology.me "cd /home/jenkins/agent-workspace && git status --porcelain -- <relpath...>"`。
2. 上傳：逐檔 `scp -P 23231 -i ~/.ssh/id_ed25519 <本機路徑> root@rumi725p.synology.me:/home/jenkins/agent-workspace/<relpath>`。
3. 再次 status 核對變動範圍等於預期。
4. `git add -- <relpath...>`、`git commit -F - -- <relpath...>`（含 Co-Authored-By）、`git push`。
5. 本機 clone `git pull --ff-only` 回同步；若有相同未提交版本，確認一致後 checkout/刪除再 pull。

連線參數見 [[reference_synology_git_connection]]、repo 拆分見 [[reference_agent_workspace_three_repo_split]]。
