# item 88：permission-lifecycle Signal B 計數異常（回報 2870 條 vs 實際 53 條）與 8 個無 allow rule 的高頻 pattern 待裁示

來源：`/close-check-rumi` 2026-10-08 步驟 6（`/permissions-organize`）。

## 現象

- `UserPromptSubmit` hook 回報「allow rule 2870 條，watermark 53，delta 2817」；但 `list-stale` 實測目前 `settings.json` 只有 **53** 條 allow rule（另掃到歷史快照 2713 條不同 rule）。Signal B 疑似把歷史快照累積的 rule 總數當成現有 rule 數，每天都會誤報。
- 本輪已執行：`list-stale -Since 20`（無 stale）、`update-watermark`（`count=53, date=2026-10-08`）、`clear-audit-flag`（已移除 `pending-audit.json`）。未新增、未移除任何 allow rule。
- `analyze` 列出 8 個重複 ≥5 次、無 allow rule 的 pattern，例如：`powershell.exe -NoProfile -Command '& "C:\Users\Sy…`（177x）、`backend="$USERPROFILE/.claude/skills/synology-git-…`（177x）、`powershell -NoProfile -Command "& 'C:\Users\Synolo…`（174x）、`cd "C:\Users\Synology\.claude\claude-skills" && gi…`（150x）、`export MSYS_NO_PATHCONV=1 …`（148x）、`BACKEND="C:\Users\Synology\.claude\skills\synology…`（118x）。

## 為什麼 agent 不能直接處理

- 這 8 個 pattern 是「任意 powershell -Command／任意 cd && git」等寬泛前綴，加成 allow rule 等同放行任意命令，屬安全邊界決定，必須使用者裁示；較好的做法是包成 work-script 再對 script 路徑開 rule，這是新增資產，不是本步驟範圍。
- Signal B 的計數邏輯在 `hooks/permission-lifecycle/` 的 hook 腳本裡，屬治理資產，改動要走 `/asset-set` + `/execute-division`。

## 建議下一步

1. 用 asset-set 流程修 Signal B：計數應取 `settings.json` 現有 allow rule 數，不是歷史快照聯集。
2. 對 8 個 pattern 逐一裁示：包成 work-script（建議，例如 `synology-git-backend` 呼叫那幾個）、開窄 rule、或接受維持提示。
