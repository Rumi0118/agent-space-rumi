---
name: dont-touch-other-sessions-commit
description: jenkins host 上排在自己 commit 前面、push 被 remote hook 擋下的舊 commit，若屬於另一個仍在運作的 session，絕不可自己修改/rebase/amend 去解套
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2cf3a056-726e-474f-95a1-d8c57bc88f32
  modified: 2026-09-01T08:54:04.738Z
---

在 `/home/jenkins/claude-skills` 這種多 session 共用的中繼倉庫上，若 `git push origin` 被
remote（GitLab）hook 擋下（例如 secret-scanning 擋到某個舊 commit 裡的示範文字），且那個舊
commit **不是自己這次寫的內容**，先假設它可能屬於另一個仍在運作的 session，**不要自己動手改
內容、`--amend`、rebase 跳過或用任何方式繞過**，即使技術上做得到。

**Why**：2026-09-01 實際發生一次——`sgb-push-files-fix` 的計畫 commit 疊在別人一個尚未解決的
「git-setup 方式 B」commit 後面，push 被 GitLab 的 Password-in-URL 規則擋下。原本打算自己去改
那段示範文字讓 hook 放行，被使用者制止：「那一段另外一個 session 還在運作，你不要干擾他，還是
你們喜歡兄弟吵架」。多 session 共用同一個中繼機工作樹/歷史時，**修改別人正在進行中的東西**比
「push 暫時卡住」的代價高得多——這與既有的 [[dont_force_push_others_dirty_tree]]（別人 dirty
tree 不強推）同一精神的延伸：dirty tree 是「未完成的變更」，這裡是「未完成的 commit」，處理方式
一致——完成自己該做的部分，卡住的地方留給對方或使用者處理，不主動介入。

**How to apply**：遇到 push 被擋、且擋因來自「非本次任務寫入」的既有 commit 時：
1. 先確認那不是自己這次任務造成的內容（`git log -p` 對照）
2. 不猜測、不假設「應該沒關係」就動手改，直接停下來回報使用者，列出：哪個 commit、卡在哪個檔案、
   為什麼被擋、自己不會主動處理的原因
3. 自己這邊已完成的 commit 留在本機（jenkins host）不推，狀態是安全的，不會遺失，不必用
   `git reset`/`stash` 清掉
4. 等使用者或原作者自行解決該 commit 後，之後的 `git push origin` 會自然把兩個 commit 一起帶上去，
   不需要自己重新組一次

**補充（2026-09-01 同日稍後）**：若擋住 push 的舊 commit確認是**自己這次任務寫的內容**（例如本
案例的「git-setup 方式 B」本來就是自己寫的），修正它是正常收尾，不算「碰別人的東西」。但要注意：
如果那個 commit **不是 tip**，中間夾了其他 session 尚未推送的 commit（本案例夾了
`sgb-push-files-fix` 等兩筆），用 `git rebase -i` 修正就一定會重放並改掉中間那些 commit 的
hash（即使內容逐位元組不變）——這是 rebase 機制決定的，無法只改自己那筆而不動後面的。修完
push 成功後，那些原本「還沒推」的別人 commit 也會一併被推上 origin。這仍然是可接受的收尾方式
（比起放著不管、讓自己的錯內容一直卡住整條 pipeline 更好），但完成後應該在 /close 或回報時老實
說明「連帶把 X、Y 兩筆別人的 commit 也 rebase+push 上去了，內容沒變但 hash 變了，如果對方還在
改、還沒打算推，麻煩他們知會一聲」，讓使用者或原作者知情，而不是悄悄做完不提。
