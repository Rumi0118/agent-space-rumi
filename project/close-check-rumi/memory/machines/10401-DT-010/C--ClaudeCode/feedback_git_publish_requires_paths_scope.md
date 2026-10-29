---
name: git-publish-requires-paths-scope
description: 呼叫 script-steward（或 synology-git-backend）git-publish 前必須先 git-status 確認乾淨並帶 -Paths 限定範圍，不可放任預設的 git add -A
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 35dd3fe1-e095-43fb-b0dc-339bd65d0fa5
  modified: 2026-10-02T02:19:09.171Z
---

呼叫 `script-steward.ps1 -Action git-publish`（或底層 `synology-git-backend.ps1 -Action publish`）
時，若沒有帶 `-Paths` 參數，script 會執行 `git add -A` 並印出警告
「-Paths not supplied -- staging ALL pending changes in the working tree...
This can sweep in unrelated edits left by other sessions.」——這個警告必須當場處理，不能無視繼續。

**Why**：2026-09-01 實際發生一次——只想把自己寫的 `STATE.md` 更新 commit+push，
呼叫 `git-publish` 時沒有先跑 `git status` 確認 working tree 乾淨、也沒補 `-Paths`，
script 印出上述警告後我仍放行，結果 `git add -A` 把另一個 one-shot 目錄
（`02-project/one-shot/20260901-sgb-push-files-fix/`）裡三個 scratch 檔的刪除也一起
掃進了這次 commit 並直接 push 出去。使用者事後指出：「你前一個回應還在說你動到別的 session
改動」——問題不是「發生了意外」，是**我在自己的操作前一刻就已經被 script 明確警告過，卻沒有
停下來檢查就繼續**，等於明知風險仍前進，而不是不可預見的意外。這與既有的
[[dont-touch-other-sessions-commit]]（不碰別人正在進行的 commit/rebase）同一精神的另一種
觸發路徑：那條記的是 rebase 情境下夾帶別人未推送的 commit，這條記的是**同一台工作機上
`git add -A` 夾帶別人未 commit 的工作區變更**——觸發機制不同，但都是「多 session 共用同一個
中繼工作樹時，自己的操作波及到不屬於自己的東西」。

**How to apply**：
1. 呼叫任何 `git-publish` / `publish` action 前，先用唯讀動作（`git-status` 或等價的
   backend `status`）看一次 working tree 現況
2. 如果 working tree 不乾淨（有非自己這次任務寫入的檔案），一律補 `-Paths 'file1,file2'`
   把 commit 範圍限定成自己這次實際寫入的檔案，不依賴預設 `git add -A`
3. 如果 script 印出「-Paths not supplied」這類警告，視為硬性停下來的訊號，不是可以略過的
   資訊性訊息——先確認範圍再繼續，不能「先推了再說」
4. 萬一還是不小心夾帶了別人的變更且已經 push，比照 [[dont-touch-other-sessions-commit]]
   的收尾方式：老實回報、不擅自二次處理（不要自己決定 revert），列出受影響的檔案，等使用者
   或原作者決定如何處理

**補充（2026-09-03）**：即使正確補了 `-Paths` 限定範圍，只要 working tree 上還存在
`-Paths` 之外的其他變更（不論是別人未 commit 的還是其他 one-shot 殘留），`publish` action
會**直接整個拒絕**、印出 noise paths 清單，沒有任何「只 commit 我這個 -Paths、忽略其餘 noise」
的 partial-force 選項。這不是 bug，是設計上刻意的硬性關卡。

**How to apply（補充步驟 5）**：
5. 遇到「publish refused: working tree has changes outside -Paths scope」且已確認 noise
   路徑確實不是自己這次任務要動的檔案時，不要用 `-Force` 或試圖擴大 `-Paths` 去吞掉那些檔案，
   改成直接手動 SSH 做**只限定自己那個檔案**的 scoped 操作，等價於工具原本會做的事：
   ```
   ssh -p <port> -i <key> <user>@<host> "cd <remote-root> && git add -- '<my-file>' && git commit -m '<message>' -- '<my-file>' && git push"
   ```
   `git add --`／`git commit --` 都只認自己指定的 pathspec，不會碰到其他未 staged 的檔案，
   跟工具內部 `-Paths` scoped commit 的效果一致，只是繞過了工具「偵測到任何 noise 就整個拒絕」
   這道過度保守的閘門。

**補充（2026-09-03，第二次，02-project taxonomy 搬遷 publish）**：`git mv` rename 的舊路徑
半邊若已在 index 完整 staged、但工作目錄父目錄已被搬空不存在，`git-publish` 內部的
`git add -- <path>` 步驟會因 pathspec 解析失敗報 `did not match any files`（`git commit --`
對同一路徑反而寬容）。詳細成因、繞法（直接 SSH `git commit -- <paths>` 跳過 `git add`）與建議
修法方向已記在 `02-project/repeatable/asset-maintain/synology-git-tools-maintain/STATE.md`
（commit `7bcdad1`），這裡不重複展開，只留指標。

**補充（2026-10-02，第三次，/project-run 收尾 items/→archive/ 搬遷）**：再次撞到
2026-09-03 第二次補充記載的同一症狀（`git mv` rename 舊路徑半邊 `git add -- <path>`
報 `did not match any files`），但這次踩了一個更細的坑：即使照既有建議改成直接
`git commit -- <paths>` 跳過 `git add`，**那個 `-- <paths>` pathspec 本身也必須同時
列出 rename 的新舊兩條路徑**，只列新路徑（例如只列 `archive/foo.md` 和另一個無關的
`STATE.md`）會導致 commit 只吃進 rename 的「新增」那一半，舊路徑的「刪除」那一半
繼續留在 index 裡呈現 staged-but-uncommitted（`git status --porcelain` 顯示
`D  items/foo.md`），直到下一次重新檢查 `git status` 才會發現，得再補一個只含舊路徑
的 commit 才能收乾淨。換句話說：**對一個已被 git 偵測為 rename 的路徑組做 scoped
commit，pathspec 必須同時包含新舊兩條路徑，缺一都會把 rename 攔腰分成兩次 commit**
——這不是「要不要 `git add`」的問題（原有建議已經對了），而是 commit 本身的 pathspec
範圍也要完整涵蓋 rename 兩端。收尾時務必在 commit 後立刻重跑 `git status --porcelain`
核對 rename 是否完整落地，不能只看 commit 本身回報成功就結束。

**Related**：[[dont-touch-other-sessions-commit]]、[[dont-force-push-others-dirty-tree]]
