# 本機 agent-knowledge clone 有 5 個未追蹤的 .basehash sidecar（synology-office/），非本 session 產生

## 現象
- 2026-10-22 15:05 收尾步驟 2 檢查本機 `~/.claude/agent-knowledge`：HEAD `0bc8860` 與 NAS／上游一致，但 `git status --short` 有 5 個未追蹤檔，最後修改時間皆為 2026-10-22 12:27：
  - `synology-office/README.md.basehash`
  - `synology-office/office-slides-builder/CHANGELOG.md.basehash`
  - `synology-office/office-slides-builder/PURPOSE.md.basehash`
  - `synology-office/office-slides-builder/README.md.basehash`
  - `synology-office/office-slides-builder/SKILL.md.basehash`
- 這是 synology-git-backend 的 `read` 在本機落地檔旁留下的 sha256 基準 sidecar（64 bytes），內容是別的 session 讀取 office-slides-builder 時留下的；本 session 沒有讀這些檔。該 repo 沒有 `.gitignore` 涵蓋 `*.basehash`，所以長期讓「git status 全乾淨」判定有噪音（agent-space-rumi 則由 `/space-verify` 的 `-IgnorePatterns` 處理）。

```reverify
check: nas git -C /home/jenkins/agent-knowledge status --short
still-true-if: contains basehash
manual: 該 5 個檔案在本機 Windows clone，非 NAS；本機路徑無法由 nas 重驗，需人工看 ~/.claude/agent-knowledge 的 git status
```

## 為什麼 agent 不能直接處理
- 歸屬不明：不是本 session 寫的，依「他人併發未提交內容一律不碰」不能刪；sidecar 是否仍被另一個 session 的後續寫入當作基準也無法確認（刪掉會讓其下一次寫入因缺 baseline 被拒）。
- 修法（在 agent-knowledge 加 `.gitignore` 條目 `*.basehash`）屬 agent-knowledge 內容變更，需走該 repo 的發布流程，非本次收尾範圍。

## 建議下一步
1. 在 agent-knowledge 根目錄 `.gitignore` 加 `*.basehash`，經 NAS 端 commit／push，之後本機 `fetch` + `merge --ff-only`。
2. 加完 ignore 後這 5 個檔案即不再列為未追蹤；確認 office-slides-builder 相關 session 已結束後可一併刪除（或移 `C:\ClaudeCode\tmp\.trash\<日期>\`）。
