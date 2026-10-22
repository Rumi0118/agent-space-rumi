# STATE

## 目前進度

- 2026-10-22：專案建立。用 synoagentcli 匯出線上 weekly report（WK01～WK41），WK41 段落存為 `reports/2026-WK41.md` 當基準；下方待辦由 WK41 的 Ongoing Task 整理而來。

### 2026-10-22 建立過程紀錄

- 依 `/home/jenkins/agent-workspace/_template` 建立骨架（README／USER-PROMPT／STATE／items／archive），本機 clone `~/.claude/agent-space-rumi` commit `ca98c33`，經 synology-git-backend `sync-upload-ahead -TempWorktree` 發布為上游 `4599972`（`verify-published` OK）。
- 一開始用 WebFetch 讀線上 weekly report：回傳空白（需登入），改用 synoagentcli `office export --link-id <URL> --format md` 成功，office 登入沿用既有快取，不需重新 auth；Git Bash 需先 `export PATH="$HOME/.bun/bin:$PATH"`。
- 讀取結果寫回專案：本機 commit `d83a92b`，以 `-Base 4599972 -Since ca98c33` 增量發布為上游 `0aa21ba`。整份匯出檔（約 326 KB）只暫存在本機，已刪除，未進 repo。
- 失誤與復原：第一次發布後，想把本機 master 對齊 `origin/master`，但本機 clone 的 origin 是 NAS 主樹，主樹還停在 `3c00012`（落後上游），`git reset --keep origin/master` 誤把本機退回 `3c00012`。事前已建 `backup/todo-report-local-ca98c33`，隨即 reset 回該 branch，內容無遺失。教訓：發布後要先用 `verify-published` 判斷，不能用本機 clone 的 `origin/master` 判斷是否已發布。
- `fetch-upstream-ref` 對本機 clone 失敗（「not known after fetching origin master」），因為本機 clone 的 origin 是落後的 NAS 主樹，不是上游。

## 待辦

依線上 weekly report 的 Ongoing Task 分組；細節與連結見 `reports/2026-WK41.md`。

- SVS
  - SVS 9.3.1 + DP 6.3.2（預定完成日 10/20）：DP remote 優先、bug 有空先處理、升級測試
  - 留意會議記錄有沒有 DP 相關事件
- SRM
  - Android VPN plus app：等上架、手機 rolling 到後檢查
  - Android DS router app：checklist / submit 已送出
  - VPN plus server：看 bug、升級測試
  - iOS VPN plus app & DS router app
  - 同仁家用 mesh 環境問題協助（預定完成日 TBD）
- Autotest
  - SynoCam hardware reset：把 RD 提供的預設值程式碼／預設值 tree 整理進 script
  - SynoCam UI autotest：確認多攝影機套用同一套測項（Working）；code review — Hew（SynoCam UI autotest）、AQ（Synocamlib / Synowebapi，Pending）
  - SynoCam 定版測試 to 新版 synocamlib：新增機型已交接 Hew & Hall（DC500Z、DC800 Done）
- Future Plan：嘗試改用 SQA，取代舊版 jenkins
- Auto 定期會議（Host，見 `meetings/auto-monthly/`）
  - 2026 十月份：10/29（四）PM 3:00 @11A102。會議區塊已建好（專案進度表＋個人進度），目前只有 Hew 填了個人進度；「Rumi:」還空著
  - 會前：提醒與會者回報 Automation 各週進度、補上自己的個人進度
  - 會後：在「會議討論記錄」寫結論（九月份這一格也是空的）；把 SynoCI 議題整理到週五 10:00 @10B103 的 SynoCam to SynoCI 會議，並在週四下午提醒
  - 開會時間不一致，待確認：置頂寫「每個月倒數第二週的週四 PM 3:00 @10B201」，但九月排 9/24、十月排 10/29（都是當月最後一個週四），地點是 11A102；weekly report 概要寫的是「週四 AM 10:00 10B204」（看起來是舊的每週會議時間）

若待辦項目變多、或單一項目內容變長，改把該項目移到 `items/`（見 `items/README.md`），這裡只留索引。

## Blockers

- NAS 主樹 `/home/jenkins/agent-space-rumi` 落後上游（2026-10-22 仍停在 `3c00012`，看不到 `project/todo-report`）。主樹跟上上游後：
  - 用 `git diff --ignore-space-at-eol HEAD origin/master` 確認本機 `d83a92b` 與上游 `0aa21ba` 內容相同，再把本機 master 對齊 `origin/master`（本機與上游 commit hash 不同，歷史會分岔）。
- 本機 `backup/todo-report-local-ca98c33` 已多餘（指向的 commit 已在本機 master 歷史中），刪除指令 `git branch -D` 被 permission-lifecycle hook 擋下，需使用者手動執行：
  `git -C ~/.claude/agent-space-rumi branch -D backup/todo-report-local-ca98c33`
- 線上 weekly report 只能讀不能寫：`reports/` 整理好的週報需使用者手動貼回 Synology Office。
