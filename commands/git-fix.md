---
description: 把 DIRTY／落後／分歧的 agent git clone 依 /framework-install 流程修回 OK（他人 WIP 不碰），最後以 verify 結果為準。
argument-hint: "[clone 路徑，預設 ~/.claude/agent-framework]"
---

# /git-fix

載入 SKILL `git-fix`，對 `$ARGUMENTS` 指定的 clone（未指定則 `~/.claude/agent-framework`）依其 `## Order` 執行：clean-runtime -> sync-status 分流 -> 重新部署非 OK 項目 -> 重跑 verify。

- 他人 WIP 不還原、不 stash、不 rebase，只記錄。
- 不強制覆蓋；`REFUSED:` 原樣回報後繼續下一項。
- 修不好的事項寫成待辦 item。
- 完成後簡短回報：哪些已 `OK`、哪些仍不是及原因、記在哪裡。
