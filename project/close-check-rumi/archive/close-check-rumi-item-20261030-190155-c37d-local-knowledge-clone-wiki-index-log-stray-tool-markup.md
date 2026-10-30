# 本機 agent-knowledge clone 的 wiki index.md／log.md 混入工具呼叫殘字，導致 /framework-install 拒絕 agent-knowledge-clone

## 現象

2026-10-30 19:00，`/close-check-rumi` 步驟 4 的結果：

- `/framework-verify` 回報 `agent-knowledge-clone=DIRTY`。
- `/framework-install` 對該項回 `REFUSED: DIRTY: tracked files have uncommitted changes: C:\Users\Synology\.claude\agent-knowledge`。其他兩項已修好：`framework-install` 從 MISMATCH 轉為 OK，`local-ai-delegate-setup` 從 SETUP_STALE 轉為 OK（v0.9.4，smoke PASS）。

本機 `~/.claude/agent-knowledge` 的 `git diff --numstat` 有兩個檔案異動，mtime 都是 2026-10-23 03:44：

- `00-SNQ-wiki/index.md`（+2）：檔尾多了兩行 `</content>` 和 `</invoke>`。這是某次 Write 工具呼叫的殘字，不是 wiki 內容。
- `00-SNQ-wiki/log.md`（+1 −1）：
  - 第 272 行後多了一行 `</content>`。
  - 檔尾少了 `- [2026-10-30T07:30:40Z] lint | 3 of 6 checks run …` 這行。這行是上游在 10-30 新增的，本機舊版沒有，但工作區比 HEAD 舊，所以 diff 顯示成刪除。

```reverify
check: git -C C:/Users/Synology/.claude/agent-knowledge status --short 00-SNQ-wiki
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 本地 clone 是唯讀鏡像。依 `/close-check-rumi` 步驟 3 的規則，本地有未提交異動時不強制清除，只列出檔案並記成待辦。
- 這兩處異動是 10-23 某個 session 留下的，不是本 session 寫的。內容看起來是誤寫的殘字，但要確認沒有別的 session 還依賴這個工作區（例如 wiki-pull hook 或正在進行的 ingest），才能丟棄。這需要人判斷。

## 建議下一步

1. 確認沒有 wiki ingest 或 lint 正在本機 clone 上執行。
2. 執行 `git -C $env:USERPROFILE\.claude\agent-knowledge checkout -- 00-SNQ-wiki/index.md 00-SNQ-wiki/log.md`，丟棄這兩處殘字。上游版本是正確內容，log.md 少掉的那行會一併恢復。
3. 執行 `git -C $env:USERPROFILE\.claude\agent-knowledge pull --ff-only`。
4. 重跑 `/framework-install`，確認 `agent-knowledge-clone` 轉為 OK。
5. 若要追殘字的來源：10-23 03:44 的 session 用 Write 工具寫 wiki 時，參數字串尾端混入了 XML 結尾標記。之後若再出現，應交給 wiki-ingest 的寫入步驟處理（最好寫後檢查檔尾）。
