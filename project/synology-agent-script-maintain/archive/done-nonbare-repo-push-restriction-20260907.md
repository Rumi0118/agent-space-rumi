---
source: STATE.md
source_heading: "2026-09-07 新增待辦：本機 `C:\Users\User\.claude\claude-skills` clone 對 `/home/jenkins/claude-skills` 遠端一律無法直接 `git push`，只能透過 `synology-git-backend.ps1` 寫入"
original_date: 2026-09-07
status: done
---

## 2026-09-07 新增待辦：本機 `C:\Users\User\.claude\claude-skills` clone 對 `/home/jenkins/claude-skills` 遠端一律無法直接 `git push`，只能透過 `synology-git-backend.ps1` 寫入

**來源**：同上，`07-plans/20260907-knowledge-retire-merge` 執行 session 收尾 `/close` Intent 2 掃描，使用者指示記錄到本專案待辦。

**現象**：本輪嘗試從本機 clone 直接 `git commit` + `git push` 到該 repo，遇到兩層失敗：
1. 第一次 `push` 因本機落後遠端被拒（`! [rejected] ... fetch first`）——`git fetch` + `git rebase origin/master` 後解決，這層是正常的落後問題，非結構性。
2. rebase 後再次 `push`，遇到**永久性、非暫時**的拒絕：`remote: error: refusing to update checked out branch ... denyCurrentBranch`——因為 `/home/jenkins/claude-skills` 這個遠端路徑本身是一個 **non-bare、已 checkout 的工作副本 repo**，而不是 bare repo，所以任何人從別的 clone 直接 `git push` 過去都會被 git 本身拒絕，這不是本次任務才踩到、也不會因為 rebase/force 而改變，是這個 repo 部署方式的結構性事實。

**正確做法（本輪已驗證兩次成功）**：所有寫入都必須經由 `synology-git-backend.ps1`：`-Action write` 透過 SCP 直接寫進遠端工作目錄，`-Action publish` 則是在**遠端機器自己的工作副本裡**執行 `git add`/`commit`/`pull --rebase`/`push`，push 的對象是遠端機器上這份工作副本自己的上游（`git.synology.inc:rumilu/claude-skills.git`），不是本機 clone 對遠端 repo 的 push。本機這份 clone 只適合拿來 `git log`/`git diff`/`grep` 讀取比對，不該嘗試直接寫入或 push。

**待辦**：把這個結構性事實寫進 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1` 旁 README.md（可與上一條待辦同一段落或緊鄰段落），明講「本機 `claude-skills` clone 僅供讀取／比對，寫入一律走本工具，不要嘗試對 `/home/jenkins/claude-skills` 直接 `git push`（該遠端路徑是 non-bare 且已 checkout，push 會被 `denyCurrentBranch` 拒絕）」。判斷完成的方法：下次任何 session 想省事直接 `git push` 到這個 repo 前，能先在 README 看到這條警語而改用正確工具，不必重新踩一次同樣的拒絕訊息才學到。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：README.md「呼叫慣例與已知陷阱」段落已明確記載此結構性限制與正確做法。

