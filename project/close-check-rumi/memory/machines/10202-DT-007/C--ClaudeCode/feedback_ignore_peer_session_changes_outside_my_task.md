---
name: feedback-ignore-peer-session-changes-outside-my-task
description: 同機器其他 Claude session 併發改動共用 repo 時，只要不影響本任務就不要追查、不要處理，回報一句即可
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a164c991-9a8d-4264-8a60-18107cbade8f
  modified: 2026-08-29T04:17:14.718Z
---

共用 repo（如 claude-skills）常有同機器的其他 Claude session 併發動手——git index 出現我沒做的 staged rename、TAXONOMY.md 被改、我剛建的檔案被別人接手編輯、HEAD 被背景 pull 推進。**只要不影響我當前任務，就不要追查是誰在做、不要 SendMessage 去問、不要嘗試協調或還原。**

**Why:** 使用者明說「另外一個 session 在做／不影響你的任務你就不要管」。我當時把它當成阻斷性發現整段停下來、列了三點分析、還反問要不要去問對方——把本來該我做完的事丟回給使用者，也浪費了一整輪。

**How to apply:**
- 發現併發改動 → 判斷是否影響本任務 → 不影響就一句話帶過，繼續做。
- 只有在「不處理就會把別人的變更一起帶走或覆蓋掉」時才需要動作，而動作是**縮小自己的範圍**（見下），不是去管對方。
- commit 只帶自己改的路徑：`git commit --only -F <msg-file> -- <paths>`；peer 的 staged 內容原封不動留在 index。claude-skills 遠端是 non-bare，本機 `git push` 會被拒，實際發布走 `synology-git-backend.ps1 -Action publish -Paths <逗號分隔> -MessageFile <file>`（同樣是 scoped commit）。
- 別人正在編輯的檔案就留給他，不要順手 commit——即使那是我這輪建立的。

相關：[[feedback-gui-verify-end-to-end-not-screenshot]]（同樣是「不要把該做完的事丟回給使用者」）。
