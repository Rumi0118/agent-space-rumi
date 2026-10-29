---
name: git-push-refspec-ambiguity-and-shared-worktree-race
description: 原生 ssh 對 claude-skills 遠端 repo 下 git push 時，不帶冒號的 refspec 會誤打到同名本地分支；且該 repo 是多 session 共用同一份 non-bare working tree，push 被拒不代表被別人卡住，可能只是自己指令寫錯或正常並發
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a432308a-d7e9-4191-9378-ef6116f40c6e
  modified: 2026-09-18T08:50:15.094Z
---

2026-09-18 發布 claude-allow-click v1.3.1 修復時，在 `/home/jenkins/claude-skills`（checked out 在 `master`，設定追蹤 `origin/Rumi`）下 `git push origin Rumi`（沒有冒號），結果被 git 解讀成「push 本地那個字面叫 `Rumi` 的分支（一個落後遠端 33 個 commit 的舊分支）」，不是「push 目前所在的 master 到遠端 Rumi」，因而得到 non-fast-forward 拒絕，一開始誤以為是被別人的 commit 卡住（比對 [[feedback_dont_touch_other_sessions_commit]] 的情境）。改用明確的 `git push origin master:Rumi` 才是正確語意。

排除refspec 誤用之後，仍然真的遇到一次 push 被拒：fetch 後發現 `origin/Rumi` 的 tip 已經前進到另一個 session 剛推上去的 commit（`wiki: save session-...`）。這證實了這個 Synology 中介主機上的 `claude-skills` repo 是**多個 session 共用同一份 non-bare working tree + 單一 git remote**，並發 push 是常態，不是異常。正確處理方式是 fetch → 確認能 fast-forward（或 rebase）→ push，失敗就再來一輪，全程不 force push、不動對方的 commit；只要這次改動的檔案跟對方無交集，通常一兩輪就能乾淨疊上去，事後用 `git diff master origin/Rumi --stat` 確認兩邊真的一致。

**Why**：refspec 誤用的報錯訊息（non-fast-forward）跟「真的被別人卡住」長得一模一樣，容易浪費排查時間、甚至誤判成需要動別人 commit 的情境。而「多 session 共用同一份 working tree」這件事本身沒有被明確記錄過，容易讓人一遇到 push 被拒就緊張地以為出了什麼問題。

**How to apply**：
- 之後對這個 repo 的原生 `git push` 一律寫明確形式 `git push origin <local-branch>:<remote-branch>`，不要依賴「目前 checked-out 分支」的隱含推斷，尤其這個 repo 底下常有其他過期的本地分支（`Rumi`、`baseline`、`master-population-source` 等）容易撞名。
- 遇到 push 被拒時，先 `git fetch` + 比對本地 tip 與 `origin/<branch>` tip 的 log，分清楚是「自己指令寫錯」還是「真的有並發 commit 疊上來」，再決定重試方式；不要一開始就假設是被別人的舊 commit 卡住（那是 [[feedback_dont_touch_other_sessions_commit]] 講的另一種情境，是「別人未解決的卡住 commit」，跟這裡的「別人剛推上去一個正常完成的 commit」不同）。
- 最終一定要用 `git diff <local> origin/<remote> --stat` 或等效方式核對兩邊真的一致，不要只看 push 指令沒報錯就假設成功。
