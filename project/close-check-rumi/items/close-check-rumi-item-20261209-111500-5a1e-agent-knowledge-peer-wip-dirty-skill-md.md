# agent-knowledge 本地 clone 有他人未發布的 SKILL.md 修改（issue-verify/camera-capability-checklist-gap）

來源：/close-check-rumi 收尾（機器 10202-DT-007，2026-12-09）。歸屬：本專案收尾待辦。

## 現象

收尾步驟 3 重驗時，`~/.claude/agent-knowledge` 本地 clone 的 `git status --porcelain` 有一行 ` M issue-verify/camera-capability-checklist-gap/SKILL.md`；本地 HEAD 為 `b8bc7cf`，上游 `fa1eec5`（本地是上游祖先，落後未對齊）。本機 wiki-pull 同時回報 `dirty-conflict`。

```reverify
manual: 在 ~/.claude/agent-knowledge 跑 git status --porcelain，無輸出且 HEAD 等於 origin/master 才算解決（本機路徑，需在 10202-DT-007 上執行）
```

## 為什麼 agent 不能直接處理

該檔是治理檔 SKILL.md，修改者不明（疑為其他 session 的未完成作業）；規則要求他人未發布內容不得丟棄，須先存 `backup/pre-sync-*`，但本機 clone 不從本地 push，也無法確認該 session 是否仍在寫。

## 建議下一步

原 session 或使用者確認該修改是否要保留：要保留就走 asset-set／execute-division 流程發布；不要就 `/git-fix` 備份後對齊上游。
