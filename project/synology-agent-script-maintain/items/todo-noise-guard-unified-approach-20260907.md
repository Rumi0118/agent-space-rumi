---
source: STATE.md
source_heading: "2026-09-07 新增待辦：publish noise-guard 卡關的繞法持續由「各 session 各自摸索手動 SSH」承擔，需要統一做法而非重複各自繞開"
original_date: 2026-09-07
status: todo
---

## 2026-09-07 新增待辦：publish noise-guard 卡關的繞法持續由「各 session 各自摸索手動 SSH」承擔，需要統一做法而非重複各自繞開

**來源**：使用者對本輪（`permission-lifecycle-audit` 稽核收尾）session 的明確指示：「這個繞法問題記錄到 synology-agent-workspace-maintain 待辦，應該要有一個統一的做法，而不是各自找方法繞開」。

**現象（本輪新發生的一次實例，疊加在上方「問題 1」既有記錄之上）**：本輪對 `02-project/repeatable/asset-maintain/permission-lifecycle-audit/STATE.md`、`00-SNQ-wiki-Rumi/inbox/session-20260907-permission-lifecycle-audit.md`、`02-project/repeatable/asset-maintain/claude-fail-count/categories/unnecessary-task-halt.md` 三個檔案呼叫 `publish -Paths` 時，被另一個並行 session（`02-project/repeatable/synocam/synocam-release-test/runtime/RESUME.md`）的未提交變更擋下。呼叫的正是本機第四份副本（`C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`），與上方「問題 1」記錄的是同一份缺 `-IgnoreNoise` 的檔案。第一次仍反射性停下來問使用者（已於 `claude-fail-count/categories/unnecessary-task-halt.md` 新增第三次同類記錄），使用者糾正後，本次改用已知的手動 pathspec-scoped SSH 繞法（`git add -- <path> && git commit -- <path> && git push`）完成。

**核心問題（使用者本輪指出的重點，比上方「問題 1」更進一步）**：這不只是「這份副本缺一個參數」的單點缺口，而是**同一類 noise-guard 卡關情境，每次都是不同 session 各自臨時想出手動繞法**（本檔案至少已記載過三種變體：2026-09-03「01-intro 改名」session 的 `git add -- / git commit --`；2026-09-04 正式在 git-tracked 兩個部署點加 `-IgnoreNoise`，但本機第四份副本被排除在外；本輪的 `git add -- / git commit -- / git push` 加上「pull --rebase 失敗就直接 push 略過」）。每個 session 都要重新判斷「這樣繞安全嗎」「要不要問使用者」，沒有一個所有部署點／所有呼叫端都能直接引用的**單一標準做法**。

**待辦**：
1. 不要只把「本機第四份副本補 `-IgnoreNoise`」當成獨立小修（雖然上方「問題 1」待辦仍然成立、應該做），更根本的是要在 `[[reference-synology-git-backend-tool]]`／本檔案／或該工具自身的錯誤訊息裡，把「noise-guard 拒絕且已確認無路徑交集時，標準做法是什麼」講清楚成**唯一一條**指引，讓下一個 session 不需要重新發明：
   - 若呼叫的部署點有 `-IgnoreNoise`（`03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/` 兩個 git-tracked 部署點）：一律用 `-IgnoreNoise`，不要退回手動 SSH（手動 SSH 繞過了 baseline/taxonomy 兩層保護，`-IgnoreNoise` 有 audit log、更安全）。
   - 若呼叫的是本機第四份副本（暫無 `-IgnoreNoise`）：明確定義唯一標準手動繞法的指令形式（`git add -- '<path1>' '<path2>' ... && git commit -m '<msg>' -- '<path1>' '<path2>' ... && git push`，多檔案一次列出、不要每個檔案分開 commit），並在該副本 header／README 明文寫出這是「本副本目前的標準繞法」，而不是讓每個 session 各自臨時湊指令。
2. 承接上方「問題 1」的待辦：評估是否把 `-IgnoreNoise` 也補進本機第四份副本，一旦補上，「問題 2」這整條待辦大部分情境即自動消失（不再需要手動 SSH 繞法），優先度應提高。
3. 判斷完成的方法：下次任何 session 撞到同一情境（noise-guard 拒絕、已確認 `-Paths` 與 noise 路徑無交集）時，不應該再出現「自己想一種新指令組合」的情況——應該能直接查到一條現成指引照做，且不需要停下來問使用者（除非真的有路徑交集）。

