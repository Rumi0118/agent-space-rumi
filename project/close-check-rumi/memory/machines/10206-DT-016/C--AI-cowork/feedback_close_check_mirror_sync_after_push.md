---
name: feedback-close-check-mirror-sync-after-push
description: close-check-rumi 步驟 2/5：本機鏡像要等 NAS 端 commit+push 全部定案後才 fetch，否則 NAS rebase 後本機變 DIVERGED；NAS 無 pwsh，一致性腳本要在本機鏡像跑
metadata:
  type: feedback
---

NAS 端 `git pull --rebase`（push 被他 session 搶先時）會改寫剛 commit 的 hash；若本機鏡像已先 fetch+ff 到舊 hash，就變 DIVERGED，得開 backup 分支再 `checkout -B` 對齊。

**Why:** 2026-10-21 r17 收尾實際發生。另外 NAS（DS725+）沒有 pwsh，`check-state-items-consistency.ps1` 只能在本機鏡像跑；ssh heredoc 內 cwd 若已 cd 進子目錄，相對路徑 `project/...` 會失效，append STATE.md 靜默落空（commit 還是成功但內容缺）。

**How to apply:** 順序固定：NAS 寫 item → NAS 補 STATE 列（用絕對路徑）→ commit --only → push（被拒就 pull --rebase 再 push）→ 最後才在本機 fetch + ff-only → 跑一致性腳本（不加 -FixOrphan，避免弄髒鏡像）。
