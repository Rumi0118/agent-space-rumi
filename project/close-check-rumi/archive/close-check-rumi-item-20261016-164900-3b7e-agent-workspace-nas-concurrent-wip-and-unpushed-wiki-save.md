# agent-workspace：NAS 端有他人併發 WIP 與一個尚未 push 的 wiki-save commit，三層未完全同步

## 現象
- 2026-10-16 16:42（CST）執行 `/close-check-rumi` 步驟 2：agent-workspace 的 NAS working tree 為 `master...origin/master [ahead 1]`，HEAD `72c09869`（`wiki-save: local-ai-delegate v0.4.0 batch and ollama lock`，16:42:28 才 commit）尚未推上游。
- 同一個 working tree 有未提交異動：`synocam/synocam-web-ui-autotest/runtime/batch-20261016/G1.patch`、`G7diag.patch`（mtime 16:37:45，已修改）與未追蹤目錄 `runtime/ci-run-20261016b/`（含 CORE-EVIDENCE.md、PREFLIGHT.txt）。
- 同一時段仍有其他 session 在 commit（`16:36`、`16:37`、`16:42` 各一筆 wiki-save），且 NAS 上有 6 個 node／playwright 相關程序在跑。
- 本機 clone `C:\ClaudeCode\agent-workspace` 工作區乾淨，已 `merge --ff-only` 對齊到 NAS 現況（`72c0986`，含上述尚未上游的 commit）；agent-framework、agent-knowledge、agent-space-rumi 三層一致且乾淨。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "cd /home/jenkins/agent-workspace && git status -sb | head -5"`，仍顯示 `ahead` 或上述 `M`／`??` 條目即現象成立。

## 為什麼 agent 不能直接處理
- 異動檔案的最後修改時間與 commit 都在本輪執行前後數分鐘內，別的 session 很可能還在寫（程序仍在跑），依「他人併發未提交內容一律不碰」不 commit、不 push、不 `pull --rebase`。
- ahead 的 commit 不是本 session 產生，歸屬 session 是否已結束無法確認，貿然 push 可能把半成品推上游。

## 建議下一步
1. 產生這些異動的 session 結束後，在 NAS 端以 `git commit --only -- <路徑>` 提交 `G1.patch`、`G7diag.patch`、`ci-run-20261016b/`（或判定為暫存而封存），再 `git push` 上游。
2. 再跑一次 `/close-check-rumi` 步驟 2，確認 NAS↔上游↔本機 clone 三層 HEAD 一致。
3. 注意本機 clone 現在已前進到尚未上游的 `72c0986`；若 NAS 端日後改寫該 commit，本機 clone 需要依步驟 2 的「異常」規則重新對齊。
