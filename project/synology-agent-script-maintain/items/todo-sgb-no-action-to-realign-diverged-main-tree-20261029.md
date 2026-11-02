---
status: todo
priority: high
original_date: 2026-10-29
source: /project-run 2026-10-29（git-sync-upload-ahead v1.4.0 收尾發布時撞到）
---

# 【高優先權】NAS 主樹與上游分岔（帶已被上游改寫取代的 commit）時，沒有現成 backend 動作能對齊，只能卡著

## 現象

2026-10-29 另一個 agent 在 `project-run` 項目上直接在 NAS 主樹 commit，上游 secret 掃描擋下後改寫了歷史（上游 `113718a`、`f986954` 取代主樹的 `75825fc`、`3c55a02`、`0e2bfdd`）。NAS 主樹 HEAD `0e2bfdd` 對上游 `nas-rev-sync` 為 ahead 3 / behind 4。`merge-ff` 只收快轉所以不能用；backend 沒有「確認這些 commit 的內容已被上游取代後把主樹對齊上游」的動作。結果 wrapper 的 `git-sync-upload-ahead` 一律以 `NOT PUSHED TO UPSTREAM` 拒絕，要等人處理。

## 根因與要補的機制

- 主樹被當成會直接 commit 的地方，但沒有機制阻止或事後收拾；SPEC §2.4 不准丟棄他人變更，所以需要一個「先證明內容已在上游、才對齊」的動作，而不是 reset。
- 發布前沒有在本機掃 secret 字樣，commit 被上游擋下才改寫歷史，是這次分岔的起因（見 `[[todo-sgb-wrapper-trusts-origin-as-upstream-20261029]]` 同批 item）。

## 建議下一步

在 backend 現有動作內補：主樹 HEAD 的每個不在上游的 commit，其 tree 內容都能在上游找到（逐檔比對）才允許把主樹對齊上游，否則停下列出差異；先做 `-DryRun`。走 `/project-run` 前先過 simply-check。

## 處理前要先過 simply-check

使用者 2026-10-29 指示：處理本項之前，要先經 `/home/jenkins/agent-framework/commands/simply-check.md`（`/simply-check`）檢查：由 fresh 唯讀 subagent 回答「本項提的每個限制或機制是否都指向 SPEC 章節或使用者原話、且不能用刪除、合併或『不檢查』註明來取代」。`no` 的部分先刪掉或補出處，不新增機制補償（`[[simply-check]]` Fixing a no）。檢查結果記進本 item 的 Session Log，再走 `/project-run`。

## 2026-11-02 再次撞到：agent-workspace（/auto-project-run review-6）

- 狀態：agent-workspace NAS 主樹 HEAD `e1a166ec` 對上游 `64041e93` ahead 24（peer 未推 commit）／behind 85，且有 synocam-web-ui-autotest 的未提交檔。
- 經過：`push-files` 把 asset-maintenance 的 66 檔傳進主樹（push-files 只上傳不 commit）。接著 `publish -Paths` 因 peer 雜訊回 `NOISE_REFUSED`。即使加 `-IgnoreNoise`，commit 也會疊在 peer 的 24 個未推 commit 上，push 遇 diverged 會被拒，所以沒有用。
- 改走 `sync-upload-ahead -TempWorktree`：它的 overlap 檢查（`synology-git-backend.ps1` 約 2103–2110 行）會把「這次自己 push-files 傳進主樹的檔」也當成重疊而拒絕，沒有「內容與上傳檔相同就放行」的例外。
- 想先把主樹還原：`read -Ref HEAD` 取回 NAS HEAD 版本後 `write -BaseCommit e1a166ec`，被 upload guard 以 `UPLOAD_BASE_STALE` 拒絕（上游在 e1a166ec 之後改過 STATE.md）。guard 只以上游為準，backend 沒有「把主樹工作檔還原成 HEAD」的動作。改填不實的 `-BaseCommit` 屬於繞過，不做。
- 結果：asset-maintenance 的 review 寫入（STATE.md、6 個 tracked item 為 ` M`，其餘 59 檔為 `??`）留在 agent-workspace NAS 主樹，沒有 commit，review-6 以 BLOCKED 結束。完整內容的本機複本在 `C:/tmp/apr-am/e2/asset-maintain/asset-maintenance`（10202-DT-005），檔案對照表在 `C:/tmp/apr-am/gen/fm.json`。
- 補機制時一併考慮：(1) 主樹 diverged 時，`push-files` 應在上傳前就拒絕，或直接改走 TempWorktree，不要留下無法 commit 的上傳；(2) TempWorktree 的 overlap 對「內容與本次上傳相同」的路徑放行；(3) 提供只還原呼叫端自己上傳路徑的動作，例如回到 HEAD，或對 HEAD 不存在的檔刪除。
