# 2026-11-09 第二輪 close-check：framework 與 space-rumi 本機 clone 被並行 session 改動，4 條 WIP 備份分支待原 session 合併

## 現象

2026-11-09 /close-check-rumi 步驟 3（`/git-fix` Part A）時，兩個本機 clone 都有並行 session 正在寫的未提交改動。先用 `git-snapshot-backup` 存成備份分支（NAS 與上游都已推上，sha 三層一致），再處理：

| repo | 分支 | sha | 是否已對齊 master | 檔案 |
|---|---|---|---|---|
| agent-framework | `backup/pre-sync-20261109-044818-clone` | 1f22b5e3 | 已對齊（`-Align` 後 `git-sync-ff` 到 2f6335d） | M `skills/local-queue/script/cut-task.py`、M `skills/local-queue/tests/run-all.sh` |
| agent-framework | `backup/pre-sync-20261109-045447-clone` | 54ec79d7 | 未對齊（12:50 對方 session 仍在寫，只備份） | M `skills/local-queue/SKILL.md`、M `skills/local-queue/USER-PROMPT.md`、M `skills/local-queue/script/cut-task.py`、M `skills/local-queue/tests/run-all.sh` |
| agent-space-rumi | `backup/pre-sync-20261109-044831-clone` | c485e59b | 已對齊（到 677ff4e） | M `skill/synology-agent-script/script/synology-agent-script.ps1`、M `skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1` |
| agent-space-rumi | `backup/pre-sync-20261109-053523-clone` | dd68f4f6 | 未對齊（12:57 對方 session 仍在寫，只備份） | M `skill/synology-agent-script/SKILL.md`、M `.../script/synology-agent-script.ps1`、M `.../tests/git-sync-upload-ahead.tests.ps1`、A `.../tests/self/upload-ahead-binary-safe.ps1` |

已對齊那兩次的工作樹副本另放在 `C:\ClaudeCode\tmp\.trash\20261109\agent-framework-20261109-044818` 與 `...\agent-space-rumi-20261109-044831`。因為後兩條未對齊，本輪結束時兩個 clone 仍是 DIRTY（framework-verify／space-verify 的 sync 欄位為 DIRTY，部署項目 45／14 項全部 OK）。space-rumi 這批改動看起來是在修 [[close-check-rumi-item-20261109-122300-a91c-git-sync-upload-ahead-text-normalizes-binary-blobs]]。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework branch --list backup/pre-sync-20261109-045447-clone
still-true-if: contains backup/pre-sync-20261109-045447-clone
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch --list backup/pre-sync-20261109-053523-clone
still-true-if: contains backup/pre-sync-20261109-053523-clone
```

## 為什麼 agent 不能直接處理

這些改動屬於另一個仍在進行中的 session，內容涉及 local-queue 與 synology-agent-script 這兩個 governed asset，必須由原 session 完成並走 /asset-set + /execute-division 發布；收尾 session 強行對齊會把對方的工作樹蓋掉，合併或刪除備份分支則需要知道對方最後的版本。

## 建議下一步

1. 等改 local-queue 與 synology-agent-script 的 session 發布後，在各 clone 跑 `python ~/.claude/skills/git-fix/script/branch-absorb.py <clone>`，並用 `git diff master <分支>` 核對（snapshot 分支的 0/0、100% 會誤導）。
2. 內容已在 master → `synology-agent-script git-delete-branches -Branches '<分支>'` 刪除四條；仍有差異 → 交原 session 合併，或 `git-delete-branches -Bundle`。
3. 確認無用後清掉 `C:\ClaudeCode\tmp\.trash\20261109\` 下兩個 clone 副本。

相關：[[close-check-rumi-item-20261109-113030-7e81-gitfix-six-branches-bundled-three-in-progress-kept]]
