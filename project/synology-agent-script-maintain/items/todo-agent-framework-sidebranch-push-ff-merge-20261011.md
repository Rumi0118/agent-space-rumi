# 待辦：agent-framework 本機 commit 經側分支推上 NAS 並 fast-forward 的固定動作包成 action

**狀態**：pending
**記錄日期**：2026-10-11（/close-check-rumi 收尾要求 1：Intent 2 不需 LLM 介入的固定動作）

## 現象

本機 agent-framework clone 直接 `git push origin master` 會被拒（NAS 端 master 正被 checkout）。本 session 改用固定三步：`git push origin master:incoming/<name>` → NAS 端 `git merge --ff-only incoming/<name>`（裸名稱）→ `git branch -D incoming/<name>`。每次都是相同指令，不需 LLM 判斷。

另：本機 `C:\ClaudeCode\aw-precheck.sh`／`aw-publish.sh`／`aw-postcheck.sh`（agent-workspace 帶 pathspec 發布三件組）仍是本機散裝 script，與 [[todo-nas-item-file-publish-wrapper-20261008]] 相關，可一起收編。

重驗方式：`grep -n "sidebranch\|ff-merge" ~/.claude/skills/synology-agent-script/SKILL.md` 有對應 action 即已解決。

## 為什麼 agent 不能直接處理

新增 action 屬 synology-agent-script 資產變更，需走 project-run；本次僅記錄動作存在。

## 建議下一步

在 synology-agent-script 新增 action（例如 `af-push -Branch master`），內含 NAS 端 dirty 檢查、ff-only 失敗即停、刪除側分支；之後一併評估收編 aw-*.sh。
