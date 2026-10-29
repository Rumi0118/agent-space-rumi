---
name: git-write-remove-not-auto-published
description: synology-git-tools/backend 的 git-write 與 git-remove 只落地到 NAS repo 的 working tree，不會自動 commit+push；execute-item 標記 git-backed 分支 COMPLETE 前必須額外跑 publish 並確認 git status 乾淨
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5e8f1b56-0f41-4794-bff9-ba3fc467e8c7
  modified: 2026-09-04T07:22:15.462Z
---

`synology-git-tools.ps1 -Action git-write / git-remove`（底層是 `synology-git-backend.ps1 -Action write/remove`）只是把檔案寫進或砍出 Synology NAS 上 claude-skills repo 的 working tree，**不會自動 commit、更不會 push**。commit+push 是獨立的 `-Action publish -Message ... -Paths ...` 步驟。

**Why**：2026-09-04 執行 `permission-lifecycle-audit-unification` execute-target 的 Branch C（`todo-migration`）時，透過 `git-write`（STATE.md）與 `git-remove`（3 個 todo-maintenance 檔）+ `git-write` 局部編輯（第 4 個）完成全部 5 個檔案的修改，execute-item 的 Execution Context 也依協定跑完 RED→GREEN、寫了 COMPLETE audit log、刪除了 context 檔——但整個過程從未呼叫 `publish`。這 5 個檔案就這樣以「已修改但未 commit」的狀態留在 NAS repo 的 working tree 裡，直到下一個 session 使用者在別處操作本機 git clone 做 pull 時才浮現成「本地改動會被覆蓋」的 merge 衝突（因為 NAS 端這個中介 repo處於 dirty 狀態，任何後續對它的 fetch/pull/clone 都會反映這個 dirty tree）。用 `synology-git-backend.ps1 -Action status` 直接查證：pending 的 5 個 noise path 剛好精準對應 Branch C 改過的檔案，沒有夾帶其他人的東西。

**How to apply**：任何透過 `synology-git-tools`/`synology-git-backend` 對 claude-skills（或任何走這套工具的）remote repo 做的 `git-write`/`git-remove`，在該 execute-item / execute-division 分支標記 COMPLETE 之前，一律要多做一步：`-Action status` 確認變更範圍乾淨（只有自己這次改的檔案），然後 `-Action publish -Message <描述> -Paths <精確路徑清單>` 真正 commit+push。execute-item 的 Completion 協定（設 status COMPLETE → 附加 audit log → 刪 context 檔）目前沒有內建這個檢查，容易漏掉——之後跑到任何涉及 git-backed remote 寫入的分支，主動把「publish 並確認 status 乾淨」當成 Completion 前的必要步驟，不要假設 write/remove 已經等於發布完成。相關但不同的既有踩雷見 [[feedback_git_publish_requires_paths_scope]]（那條講 publish 呼叫本身要限定 -Paths，避免夾帶別人東西；這條講的是「根本忘記呼叫 publish」）。
