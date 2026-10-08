# permissions-organize [NO RULE] 高頻 pattern 皆屬可執行任意內容，未加 allow rule

## 現象

2026-10-08 `/permissions-organize` 的 `analyze`（exec-log 13987 筆，2026-08-03~2026-10-08）列出 10 個重複 >=5 次且無 allow rule 的 pattern，主要為：
- `powershell.exe -NoProfile -Command '& "C:\Users\Sy...` 177x、`powershell -NoProfile -Command "& 'C:\Users\Synolo...` 146x（動態 -Command 內容）
- `backend="$USERPROFILE/.claude/skills/synology-git-backend/..." powershell -NoProfile -Command ...` 164x / 84x / 74x（以變數指派開頭的多行 shell）
- `export MSYS_NO_PATHCONV=1 ...` 144x / 64x（export 詞幹）
- `cd "C:\Users\Synology\.claude\claude-skills" && git ...` 137x / 84x / 70x（cd 詞幹；該 clone 路徑為舊位置）

同輪 `clean-project-rules` 已移除專案層亂碼與已被 user-wide 涵蓋的規則（`~/.claude/settings.local.json` 844 -> 243、`C:/ClaudeCode/.claude/settings.local.json` 2919 -> 2251）。另 `list-stale` 列出 14 條 synology-git-backend（agent-workspace 範圍）規則未出現在最近 20 筆快照，本輪未移除。

重驗方式：`powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action analyze`，看上述 pattern 是否仍標 [NO RULE] 且次數持續增加。

## 為什麼 agent 不能直接處理

詞幹 `cd`、`export`、`powershell -Command`、變數指派開頭屬 permissions-organize 規定的「可執行任意內容」不合併清單，加萬用字元等於放行任意指令；且它們帶動態參數，沒有對應的既有腳本可套規則，稽核中不即興造腳本（permission-lifecycle SKILL C-3 步驟 3）。14 條 stale 的 agent-workspace 規則是否仍會用，取決於 agent-workspace 工作流的取捨，agent 無法機械判定。

## 建議下一步

1. synology-git-backend 常見呼叫（publish / write-commit / verify-published）若已有 script-steward 包裝，改走包裝腳本，pattern 就會落在既有 `[ok]` 規則下；沒有則走 asset-governance 建包裝腳本再加固定路徑規則。
2. `export MSYS_NO_PATHCONV=1` 這類前綴改在腳本內處理，不靠每次 export。
3. 舊 claude-skills clone 路徑的 `cd ... && git` 屬過時用法，改走 NAS 端 git 流程，不加規則。
4. 14 條 stale agent-workspace 規則，下輪稽核若仍 stale 再移除。
