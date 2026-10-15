# permissions-organize item 的 Contract 提交只剩備份分支，且需依使用者範圍裁示重寫

## 現象

- 2026-10-15 `/close-check-rumi` 步驟 2 把本地 clone 對齊 NAS 時，agent-space-rumi 本地 clone 的 7 個 commit（ef947ba → 6406519，內容是 `synology-agent-script-maintain/items/todo-permissions-organize-uncheckable-command-prompts-20261014.md` 的 Contract v1–v3 與 gate round 1–3 紀錄）從未發布到 NAS，現在只存在於本地備份分支 `backup/pre-sync-20261015-110310`（路徑 `C:\Users\rumilu\.claude\agent-space-rumi`）。NAS 與上游的該 item 仍是只有原始 todo 文字的版本。
- 本地 agent-workspace clone 同樣有備份分支 `backup/pre-sync-20261015-110310`，含 470aa48 與 27 個更早的本地獨有 commit（共 28 個）。其中與本次工作有關的 todo 已由 NAS 端重新落地並發布為 `8753f607`（`project-running-maintain/items/todo-contract-scope-creep-beyond-user-prompt.md`）。其餘 27 個 commit 的內容尚未逐一比對是否已存在於 NAS。
- NAS 端 agent-workspace 有其他 session 的未推送 commit `b60b372b`（`project-running-maintain: append mechanism-level supplements to 9 items`，之前觀察到的是 `0e9d31d4`）。非本 session 所寫，未動。
- 使用者裁示（2026-10-15）：「這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎」。已落地的 Contract v3（gate round 3 PASS）包含門檻 ≥50%、settings.json 變更、exec-log 重複寫入等超出使用者三個目標（偵測 `[UNCHECKABLE]`、處置改寫建議、預防規則）的內容，不應照用。

重驗方式：`git -C C:\Users\rumilu\.claude\agent-space-rumi branch --list "backup/pre-sync-*"` 與 `git -C C:\Users\rumilu\.claude\agent-space-rumi log --oneline master..backup/pre-sync-20261015-110310`（仍有 7 筆即成立）；`ssh -p 23231 root@rumi725p.synology.me "git -C /home/jenkins/agent-workspace log origin/master..HEAD --oneline"`（仍有輸出即併發 commit 未推送）。

## 為什麼 agent 不能直接處理

- 本地 clone 是唯讀鏡像，備份內容要發布只能由 NAS 端重做；該 Contract 已被使用者範圍裁示否決，直接搬過去會把被否決的範圍落地。
- 重寫 Contract 屬治理資產變更，需走 `/project-run` Tier 1（新的 fresh 起草者、gate-contract 重跑），本次關閉流程不執行。
- `b60b372b` 屬其他 session，依「他人併發內容不碰」不能代為推送。

## 建議下一步

1. 重新執行 `/project-run` 處理該 item：以使用者三個目標與上述裁示原文作為輸入位置，新起草者重寫精簡版 Contract（不含門檻、settings.json、exec-log 去重等額外項），再跑 `/gate-contract`，在 NAS 端落地並發布（備份分支內的 v3 與 gate 紀錄只作參考，可用 `git show backup/pre-sync-20261015-110310:project/synology-agent-script-maintain/items/<檔名>` 取得）。
2. 比對 agent-workspace 備份分支另外 27 個 commit 的內容是否已在 NAS，無需要者之後依封存規定處理備份分支。
3. 待 `b60b372b` 的作者 session 結束後確認其已推送。
4. 關聯：[[todo-contract-scope-creep-beyond-user-prompt]]（project-running-maintain，防止 Contract 超出使用者原文範圍）。
