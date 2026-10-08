# 2026-10-09 permissions-organize：user-wide 0 條、專案層 455 條；[NO RULE] 高頻 pattern 皆未加 rule

## 現象
- allow rule 條數：user-wide 0／專案層 `C:\ClaudeCode\.claude\settings.local.json` 455／`~/.claude/settings.local.json` 1。`clean-project-rules -DryRun` 無亂碼、無被 user-wide 涵蓋者（user-wide 為 0），故無可移除項；其 Consolidation suggestions（`ssh -p *`、`scp -P 23231 *`、`powershell -NoProfile -Command *`、`sed -i *`、`cd *`、`rm *`、`tee *`、`export *`、`python -c *` 等）依規則不寫入。
- exec-log 296 筆，`[NO RULE]` 高頻：`ssh -p 23231 root@rumi725p.synology.me ...`（27x+10x）、`cd <dir>; ...` 系列（15x/13x/8x/7x/6x，含 `cd /c/ClaudeCode/fw-checks; *` 32x）、`python - <<EOF`（5x）、Write `C:\ClaudeCode\**`（5x/5 檔）。
- whitelist-log 無資料；deny-log 近 8 筆皆為 `rm -rf` 與強制旗標被擋（本 session 已改走 `.trash`）。
- watermark 已更新（count 0）；audit flag 不存在。hook 提到的 `permission-lifecycle-audit/STATE.md` 專案在 NAS 不存在，無處更新。
重驗方式：`permission-lifecycle-clean.ps1 -Action analyze`，看上述 pattern 是否仍為 `[NO RULE]`。

## 為什麼 agent 不能直接處理
- `ssh ... *`、`cd *; *`、`python -`、`sed -i`、`rm`、`tee`、`export` 屬可執行任意內容或破壞性詞幹，依 /permissions-organize 規則不得合併成萬用字元。
- 專案層 455 條多為一次性長字串（含 scratchpad UUID、暫存路徑），無法機械歸併到 user-wide；`Write(C:\ClaudeCode\**)` 範圍等於整個工作根，是否放行需使用者價值裁示。

## 建議下一步
- 沿用 [[close-check-rumi-item-20261008-214500-a3f7-permissions-no-rule-arbitrary-exec-patterns]] 的方向：把 NAS 固定操作（ssh 讀取專案、NAS 專案跑 check-state-items-consistency）包成固定腳本，再對腳本加精準 rule（見 synology-agent-script-maintain 的 `todo-nas-project-consistency-check-wrapper-20261009`）。
- 使用者決定是否接受 `Write(C:\ClaudeCode\**)` 與專案層 455 條一次性規則的整批清理。
