---
source: STATE.md
source_heading: "2026-09-14 新增待辦：`publish -Paths <scope> -IgnoreNoise` 遇到 peer noise 檔仍會讓 `git pull --rebase origin` 失敗，需固化成 wrapper"
original_date: 2026-09-14
status: todo
---

## 2026-09-14 新增待辦：`publish -Paths <scope> -IgnoreNoise` 遇到 peer noise 檔仍會讓 `git pull --rebase origin` 失敗，需固化成 wrapper

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者明確指示記錄到本專案待辦。

**現象**：`synology-git-backend.ps1 -Action publish -Paths <scope> -IgnoreNoise` 只保護 commit 步驟不誤 add 到 scope 外的 dirty 檔案；但緊接著的 `git pull --rebase origin` 仍會因同一個 out-of-scope 的 peer noise 檔失敗（rebase 卡在別人未 commit 的變更上）。此時本地 commit 其實已經成功落地，只是沒推上去；正確修法是直接對 remote host 跑 `ssh ... "cd <repo> && git push origin master"`，不必重跑整個 publish、也不能碰別人的 dirty 檔（見 [[feedback_dont_force_push_others_dirty_tree]]）。這個模式已在近期 session 裡重複出現至少 3 次（`close-session-check` SKILL.md KNOWLEDGE INDEX 條目 `publish-ignorenoise-then-rebase-fails`、wiki inbox `session-20260914-103000-close-session-check-ignorenoise-rebase.md` 各記錄過至少一次），每次都要重新判斷「是不是又是這個已知現象」再手動繞。

**待辦動作**：固化成 wrapper（例如 `C:\ClaudeCode\work-script\` 或 `synology-git-backend.ps1` 本體內），讓 `publish` 偵測到「commit 成功、但 `pull --rebase` 因 out-of-scope 噪音檔失敗」時，自動改走「直接 SSH push」路徑並回報，不必每次由呼叫端手動判斷、手動下 SSH 指令。是否要走 Six Dimensions 稽核（`delegation-enhance`）評估後再固化，或直接在 script 端小幅修正（比照上方 2026-09-14 `-LocalFile`/`-Paths` 參數修正、`saferm.sh` 的「重複三次直接動手固化」模式），待後續評估。

**disposition**：待評估／待固化（尚未動手）。

**Priority**：Low-Medium（不阻斷任務，但重複發生會浪費多次手動判斷與繞行的 token）。

**2026-10-05 第四次復發佐證**：`C--ClaudeCode` session 對 `agent-workspace` 執行 `publish -Paths <scope> -IgnoreNoise`（新增 `project-running-maintain` 一筆待辦），commit 步驟成功但 `pull --rebase origin` 因另一 session 在 `asset-maintain/asset-maintenance/items/` 下的 4 個未提交刪除（staged `D`）而失敗；比照既有修法，不重跑 publish、不碰對方 dirty 檔，直接原生 `ssh ... "cd <repo> && git push origin master"` 推送成功（`eaf55eb..c323acf`）。再次確認此現象固定可用同一套手動繞法處理，固化成自動 fallback 的價值隨復發次數累加（目前累計至少 4 次）。

**2026-10-05 第五次復發佐證（`C:\Users\Synology` 機器，本輪 `/permissions-organize` + `/close-check-rumi`）**：
同一 session 內對 `agent-space-rumi` 連續執行 `write-commit -IgnoreNoise` 達 8 次（`permissions-organize`
待辦 Contract/Plan/Execute/QA 各一次、command 檔／manifest／STATE.md 收尾各一次、`close-check-rumi`
item 60/61 與其 STATE.md 索引各一次），其中 6 次都因同一時段另一個併發 session 持續寫入
`project/close-check-rumi/STATE.md`／新 item 檔而使 `pull --rebase origin` 失敗，每次都是「commit 已
成功落地、只差 push」，改用原生 `ssh ... git push origin HEAD` 全數成功，0 次例外。這次復發量是單一
session 內最密集的一次（6 次／同一 session），進一步佐證這不是偶發，而是「任何 scoped write-commit
若目標 repo 同時有其他 session 在寫」就幾乎必然觸發的固定模式，固化價值持續上升，建議提高評估優先序。

