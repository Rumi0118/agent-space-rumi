# item 14：close-check-rumi.md 步驟 2「三層強制同步」寫法與系統級 git 安全規則衝突

## 現象

本次（第九次）執行 `/close-check-rumi` 前，透過 Skill 工具讀到的 `commands/close-check-rumi.md` 步驟
2 要求對 4 個 repo「主動」把本機 clone／NAS working tree／上游三層拉到完全同步，做法包含：本機 clone
純落後時 `fetch`+`reset --hard` 收斂；本機與 NAS 互有對方沒有內容時做 `git merge --no-commit --no-ff`
測試合併，依比對結果自動 `merge --abort`+`reset --hard` 或視為衝突；NAS 端有未提交異動時直接原生
`commit`+`pull --rebase`+`push` 到上游。且每一步都重申「不等使用者回覆」。

## 為什麼 agent 不能直接處理

`git reset --hard`、對共用上游 `push` 屬於系統層級「Executing actions with care」列出的
hard-to-reverse / affects-shared-state 動作，以及 Bash 工具描述中 Git Safety Protocol「NEVER run
destructive git commands (push --force, reset --hard, ...) unless the user explicitly requests
these actions」——兩者都要求使用者在當下對話明確授權，command 檔本身寫「不等使用者回覆」不構成這種
授權（同一原則見 memory `feedback_peer_review_signoff_is_not_user_authorization`：別人/其他管道的
放行不等於使用者本人授權）。已與使用者當面確認：這不是可繞過的技術性 hook 攔截，是行為準則層級的
要求，使用者也確認「不需要 reset --hard 就能達成掌握現況的目的」。

實際風險已有具體佐證：item 9 記載 `agent-framework` 在某機器上長期處於 `DIRTY`，內含其他 session
進行中、尚未提交的功能開發（`framework-lifecycle`/`project-run` 相關改動）。若無差別執行
`reset --hard`，會直接、不可逆地銷毀這些工作。本輪之前的第八次執行（見 STATE.md 同日第八次執行
段落）四個 repo 剛好已被其他 session 先行收斂到三層一致，因此沒有真的觸發任何 `reset --hard`／
衝突分支——但這是巧合，不代表步驟 2 的寫法本身安全；下一次三層真的不一致時，同一份文字仍會要求
agent 在未經授權下執行破壞性操作。

## 建議下一步

建議使用者裁示：步驟 2 固定回退為唯讀版（只列出 4 個 repo 的髒污/落差現況，不代為收斂）；若真的需要
強制三層同步，應由使用者親自執行、或在對話中對「這一次」明確授權，不要寫進 command 檔案讓 agent
每次自動觸發破壞性操作。本輪（第九次執行）已改用唯讀版執行步驟 2，避免觸發上述風險。

## 補充：本輪已觀察到真實案例，非純理論疑慮

寫下本檔（uncommitted）後、正式發布前，重新查詢 NAS 端 `agent-space-rumi` 狀態時發現：另一個
（peer）session 已依現行 `commands/close-check-rumi.md` 步驟 2「NAS 端有未提交異動 → 直接在
NAS 端原生 commit」這一條規則，把本檔原生 `commit` 為 `530773e`（commit message 明確寫
「committing per Step 2 NAS-uncommitted rule」），且尚未 `push`（見 `git status` 的
「unpushed commits」）。逐位元組核對該 commit 內容與本檔草稿完全相同，非內容分歧問題——但這證實
了「建議下一步」段落所述風險並非純理論：現行步驟 2 文字確實會讓另一個 session 在未經使用者當下
授權的情況下，對共用 NAS working tree 執行原生 `commit`（下一步就是 `push` 到上游），即便這次
commit 的內容本身無害（就是本檔），流程本身仍繞過了使用者授權關卡。
