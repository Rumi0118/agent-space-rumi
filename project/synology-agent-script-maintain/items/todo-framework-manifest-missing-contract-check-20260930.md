# 2026-09-30 新增待辦：agent-framework 的 install-items.json 缺少 contract-check 項目

## 現象

`/close-check-rumi` 本輪執行三層同步時，agent-framework 新增了一個已完整、asset-set 合規的
skill/command 資產 `contract-check`（`commands/contract-check.md` + `skills/contract-check/`，
含 README/USER-PROMPT/SKILL.md + `script/contract-check.ps1` + `tests/self/*.ps1`，NAS 端 commit
`418defc`，本機已 fast-forward 拉到），但 `agent-framework/skills/framework-lifecycle/manifest/install-items.json`
未收錄這個新資產。`/framework-verify`／`/framework-install` 因此完全不會檢查、也不會部署這個
資產的本機 junction/command 複本——manifest 的「13 項全 OK」不代表本機已有 `contract-check` 這個
capability 可用。

## 為什麼 agent 不能直接處理

新增 manifest 項目需要決定新項目的 `id`/`deploy_target` 命名是否要跟現有其他 skill+command 成對
項目（例如 `project-systematize-skill`/`project-systematize-command`）的慣例一致，屬於治理資產
（`framework-lifecycle` 的 manifest 本身也是 asset-set 治理範圍）的結構性修改，不是單純內容同步，
按慣例應走治理流程而非本 command 直接動手改。

## 建議下一步

比照 manifest 現有 `project-systematize-skill` + `project-systematize-command` 兩個項目的寫法，
新增對應的 `contract-check-skill`（`type: skill`, `source_subpath: skills/contract-check`,
`deploy_target: skills/contract-check`）與 `contract-check-command`（`type: command`,
`source_subpath: commands/contract-check.md`, `deploy_target: commands/contract-check.md`）
兩筆，走 `/asset-set` + 對應 execute 流程發布，而非直接 Edit 這份 manifest 後裸推。
