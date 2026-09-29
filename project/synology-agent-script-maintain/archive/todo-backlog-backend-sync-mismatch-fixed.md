---
source: STATE.md
source_heading: "待辦 (sub-item: lines 44-53)"
original_date: n/a
status: done
---

- [x] **`synology-git-backend.ps1` 透過 backend 直接對 remote `write`+`publish` 後，本機這份 git clone 的分支指標不會跟著移動，導致後續 `git status`/`diff` 誤判——需在 `[[synology-git-backend]]` SKILL README 或 `[[project-run]]` SKILL 明確記一條同步步驟** ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`）：

  **來源**：另一個專案（`claude-skills-install-method`）2026-09-11 session 同一個模式在同一輪內重複發生 2 次：第一次被該任務的 QA Round 2 審核抓到列為問題 #3，第二次是該 session 執行 `/close-session-check` 時自己掃到同一狀況。使用者明確指示把這個 token-saving 觀察記錄到本專案待辦，原話：

  > 本次 session 同一個模式重複發生 2 次：透過 `synology-git-backend.ps1` 直接對 remote `write`+`publish` 後，本機這份 git clone 的分支指標不會跟著移動，導致後續 `git status`/`diff` 把「已發布內容」誤判成「本機未提交修改」（第一次被 QA Round 2 抓到列為問題 #3，第二次是本次 `/close-session-check` 自己掃到同一狀況）→ consolidate into `[[synology-git-backend]]` SKILL 的 README 或 `[[project-run]]` SKILL：明確記一條「透過 backend `publish` 完成後，若同一 session 後續還會在本機 git clone 做任何 status/diff/commit 動作，必須先 `git fetch && git pull --ff-only` 同步分支指標」的步驟，不要每次靠臨場查覺才處理

  **現象**：`synology-git-backend.ps1` 的 `write`/`publish` 是直接對 remote（jenkins host）下 SSH 指令完成 commit，不經過本機這份 git clone——所以本機 clone 的 HEAD 完全不會跟著移動。若同一 session 在 publish 之後，還會用本機 clone 跑任何 `git status`/`diff`/`commit`（例如寫 Contract 文件時順手核對一下當下 git 狀態），會把「已經發布到 remote 的內容」誤判成「本機未提交的修改」，有造成下一步誤判/重複提交/誤報告訴使用者的風險。兩次實際發生都是靠臨場查覺才處理（事後 `diff` 確認位元組相同 → `git checkout --` 清掉假性未提交狀態 → `git pull --ff-only origin master` 同步 HEAD），沒有事先被任何文件提醒。

  **待辦**：在 `[[synology-git-backend]]` SKILL 的 README（或 `[[project-run]]` SKILL，視哪邊更貼近「呼叫端操作慣例」歸屬）明確補一條步驟：「透過 backend `publish`（或 `write-commit`/`push-files` 等其他會直接對 remote mutate 的 action）完成後，若同一 session 後續還會在本機 git clone 上做任何 `status`/`diff`/`commit` 動作，必須先 `git fetch && git pull --ff-only` 同步分支指標，不能假設本機 clone 與 remote 一致」。

