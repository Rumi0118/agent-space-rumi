# 本機 agent-knowledge clone 有 3 個追蹤檔被刪除（utils/claude-allow-click），工作區不乾淨

## 現象
- 2026-10-28 `/close-check-rumi` 步驟 2：本機 `C:/Users/rumilu/.claude/agent-knowledge` fetch 後 HEAD＝origin/master＝NAS＝上游 39bb2f51d4b1fa81823e503d64db1390a03b6c30（0 ahead／0 behind），但 `git status --porcelain` 顯示三個追蹤檔被刪：` D utils/claude-allow-click/build.ps1`、` D utils/claude-allow-click/dist/claude-allow-click.exe`、` D utils/claude-allow-click/main.py`。本 session 未動過該目錄。
- synology-agent-script-maintain 的 `todo-sgb-stale-artifacts-cleanup-20261028` 也記到同一現象（追查為何反覆被刪），但 simply-check 判定不屬該專案範圍。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-knowledge status --porcelain
still-true-if: contains claude-allow-click
```

## 為什麼 agent 不能直接處理
- 刪除者不明（可能是其他 session、清理腳本或防毒隔離 `.exe`），判不準是否為有意的刪除；步驟 2 規定本地有未提交異動時不強制清除，只列出回報。
- 要不要從 repo 移除 `utils/claude-allow-click`，或還原並找出刪除來源，需要人判斷。

## 建議下一步
1. 確認是否仍需要 `utils/claude-allow-click`：不需要 → 在 NAS 端從 agent-knowledge 移除並發布，本機 ff 後即乾淨；需要 → `git -C <clone> checkout -- utils/claude-allow-click` 還原，並觀察誰再次刪除（特別是 `dist/*.exe` 是否被防毒隔離）。
2. 刪除來源的追查交由擁有 agent-knowledge `utils/` 的專案，而非 synology-agent-script-maintain（見 [[todo-sgb-stale-artifacts-cleanup-20261028]] 的 simply-check 結論）。
