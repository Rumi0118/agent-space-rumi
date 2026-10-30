# STATE

## 目前進度

- 2026-10-22：專案建立。用 synoagentcli 匯出線上 weekly report（WK01～WK41），WK41 段落存為 `reports/2026-WK41.md` 當基準；下方待辦由 WK41 的 Ongoing Task 整理而來。

### 2026-10-22 建立過程紀錄

- 依 `/home/jenkins/agent-workspace/_template` 建立骨架（README／USER-PROMPT／STATE／items／archive），本機 clone `~/.claude/agent-space-rumi` commit `ca98c33`，經 synology-git-backend `sync-upload-ahead -TempWorktree` 發布為上游 `4599972`（`verify-published` OK）。
- 一開始用 WebFetch 讀線上 weekly report：回傳空白（需登入），改用 synoagentcli `office export --link-id <URL> --format md` 成功，office 登入沿用既有快取，不需重新 auth；Git Bash 需先 `export PATH="$HOME/.bun/bin:$PATH"`。
- 讀取結果寫回專案：本機 commit `d83a92b`，以 `-Base 4599972 -Since ca98c33` 增量發布為上游 `0aa21ba`。整份匯出檔（約 326 KB）只暫存在本機，已刪除，未進 repo。
- 失誤與復原：第一次發布後，想把本機 master 對齊 `origin/master`，但本機 clone 的 origin 是 NAS 主樹，主樹還停在 `3c00012`（落後上游），`git reset --keep origin/master` 誤把本機退回 `3c00012`。事前已建 `backup/todo-report-local-ca98c33`，隨即 reset 回該 branch，內容無遺失。教訓：發布後要先用 `verify-published` 判斷，不能用本機 clone 的 `origin/master` 判斷是否已發布。
- `fetch-upstream-ref` 對本機 clone 失敗（「not known after fetching origin master」），因為本機 clone 的 origin 是落後的 NAS 主樹，不是上游。
- 2026-10-27：NAS 主樹已跟上上游（含本專案），本機 clone fast-forward 到 `085d06c`，本機與上游已一致。

### 2026-10-30

- 使用者要求「用 ASK 協助我整理我的 report」：逐項查進度後用 AskUserQuestion 確認，更新本週 WK42（不新增 WK43）。
  - 查到的進度：SVS PM 表 Oct 30 (WIP) 與 Oct 23 的 9.3.1 欄相同；SRM 時程表 10_30 未變；VPN milestone 14429 仍 5 張全關；SNM-307 仍 To do；UI autotest（NAS STATE）階段 3 的 32 個排除測項已修好 3 個（test_0057／0058／0066，另新增 test_0067）、剩 29 個，階段 4 新寫 FC600 魚眼測項 test_0069～0072 在 dev；SNQ 11/02 週報：績效考核 11/06 開始、要更新 2026 工作流程改善項目。
  - 使用者回答：Bug Status 自己手改好了（Assigned 2／Create 0／Verified 4／Re-do 0）；VPN plus server 已上架、已完成上架後檢查 → 移到 Completed；UI autotest 加測項完成數目（階段 3＋4 都寫）；Others 加績效事項；其餘不變。
  - 寫進線上週報：新工具 `tools/move_paras.py` 把 Ongoing 的 VPN plus server 四段原樣搬到 Completed（補「上架後檢查 - Done」），`replace_para.py`（新增第 7 個參數：第幾個同文段落）改標題、階段 3／4、Others。My Drive 試轉驗證後刪除；覆蓋前發現 modified_time 變了（內容比對 0 差異，推測開著文件自動存檔），改用新匯出重做，產出 XML 與前次完全相同後才覆蓋。覆蓋後 `cmp_docx.py`：只有預定段落變動，format diffs 0，comments 30、bookmarks 55、media 2、hyperlinks 945、colored shd 170 全同，permanent link 不變。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261030.odoc`（https://office.synology.com/oo/r/1AUvD7escAFZDWtONiu6hw02QwIXKxQm ），待使用者確認後刪。

### 2026-10-28

- 使用者提供 SRM 時程表（2026_Router Schedule Overview，週報 SRM 標題後「時程」連結），查法記進 README。VPN plus server 預定完成日 10/29 與時程表 VPNPlus 1.4.12 Rolling Release 起日一致（10_23、10_30 分頁相同）；[Android] DS Router 2.2.0 已從 10_30 分頁消失（10_23 為 Rolling Release 10/27～10/29）。
- 本機 `reports/2026-WK42.md` 依線上週報同步：使用者自行改了 SRM（Android 兩項移到 Completed、VPN plus server 加 Client 升級測試 26762、升級測試都 Done、加時程連結、iOS 與 SRM 1.4 為 TBD）、階段 4 Working、週次日期等。
- 線上週報 WK42 的「iOS VPN plus app & DS router app - TBD」拆成「iOS VPN plus app - (預定完成日：11/18)」「iOS DS router app - (預定完成日：12/08)」（使用者要求，日期取 SRM 時程表 Rolling Release）。用新工具 `tools/replace_para.py` 換段、格式照原段；My Drive 試轉驗證後刪除試轉檔，覆蓋前 modified_time 未變，覆蓋後 `cmp_docx.py`：只有這段被換成兩段，format diffs 0，comments 30、bookmarks 55、media 2、hyperlinks 945、colored shd 170 全同。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261028.odoc`（https://office.synology.com/oo/r/1ATGh6HLFtVg4dMLGQeAkVPy9w7FJR1t ），2026-10-28 使用者確認後已刪。
- 本機 openpyxl 安裝壞掉（缺 `__init__.py`），`python -m pip install --force-reinstall --no-deps openpyxl==3.1.5` 修好。

### 2026-10-27

- 加入 SNQ 整組每周報告（使用者提供連結）：用 synoagentcli 匯出（約 1.2 MB，含 16 張 base64 截圖），最新一週 10/26 段落連同頂端常駐資訊（會議時間、時程連結、各產品會議 owner）存為 `meetings/snq-weekly/2026-10-26.md`，截圖以「(圖片已移除)」取代；整份匯出檔已刪除，未進 repo。
- WK42 草稿寫在 `reports/2026-WK42.md`（線上文件尚無 WK42，當時待使用者確認）。各項查法記在 README「週報各項進度的查法」。
  - SVS：PM 表 10/23 與 10/30 (WIP) 分頁日期相同；Project notes 寫 Code Freeze 2 10/21 -> 11/2、因大佈建測試 Release 延後兩週；Official Release 1 為 11/17。
  - VPN Plus server：milestone 14429 共 5 張全關（3083／3104／3184 Verified、3085 Not a bug、3091 No longer relevant）。
  - SNM-307「[InHouse] 實作檢查 default param 的架構」：To do，assignee andyhuang。
  - qc-dashboard：試過在 Browser pane 開，本機 Browser pane 不支援外部網址，改由使用者提供數字。
- Auto 10/29 會議：「Rumi:」四階段補充草稿寫在 `meetings/auto-monthly/2026-10.md`「2026-10-27 更新」，待使用者確認；專案進度表格不動。
- WK42 寫進線上週報（2026-10-27）：直接 import md 貼上格式跟 WK41 有落差，使用者要求自動處理。改成整份覆蓋（`tools/gen_wk_docx.py` 以 WK41 段落為樣板產生 WK42 → `tools/splice_week.py` 插在 WK41 前並保留螢光標記 → `office import --conflict-action overwrite`），永久連結不變。驗證：WK42 之前 13 段、WK41 起 3333 段格式與文字 0 差異，comments／bookmarks／media／hyperlinks／highlights 數量不變。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261027.odoc`（https://office.synology.com/oo/r/1ASE5JJOTmovQACAw5tL9EUmUxP8vYNe ），2026-10-28 使用者確認後已刪。
  - My Drive 暫存 odoc（WK42-暫存、WK42-暫存2、wr-fulltest、wr-fulltest2）已刪除。
- Auto 10/29 會議「Rumi:」四階段寫進線上文件（2026-10-27，使用者要求同樣自動寫、不能改到別人的內容和格式）：`tools/insert_paras.py` 在十月份區塊「上 SNQ Jenkins - Report」後插 4 段，格式照該段；先在 My Drive 試轉驗證，覆蓋前重新匯出確認文件沒人改過（modified_time 不變）再覆蓋。`tools/cmp_docx.py` 驗證：只多這 4 段，其他段落格式 0 差異，6 個表格、10 張圖、5 則註解、33 書籤、165 連結、77 處彩色螢光／底色全同，清單編號定義與頁首頁尾相同。
  - 覆蓋前備份：My Drive `Auto_meeting_backup_20261027.odoc`（https://office.synology.com/oo/r/1ASEeO3rVTRXiOLQO68TAbpDOJrjBL5Z ），2026-10-28 使用者確認後已刪；試轉 odoc 已刪。

## 待辦

依線上 weekly report 的 Ongoing Task 分組；細節與連結見最新的 `reports/2026-WK42.md`（已寫進線上週報）。

- SVS
  - SVS 9.3.1 + DP 6.3.2（預定完成日 11/17，Official Release 1；Code Freeze 2 延到 11/2）：DP remote 優先、bug 有空先處理、升級測試
  - 留意會議記錄有沒有 DP 相關事件
- SRM（時程：2026_Router Schedule Overview，查法見 README）
  - iOS VPN plus app（[iPhone] Synology VPN Plus 1.1.0，預定完成日 11/18＝Rolling Release）：Verify 11/9～11/11、Checklist 11/11～11/12
  - iOS DS router app（[iPhone] DS Router 2.2.0，預定完成日 12/08＝Rolling Release）：Verify 11/18～11/24、Checklist 11/25～12/1
  - SRM 1.4：週報寫 TBD；時程表沒有這個產品（只有 (Draft) SRM 1.3.2 nano4）
  - 同仁家用 mesh 環境問題協助（長期，沒事不更新）：協助 Edward 更換 CAP RT6600ax（emmc life low）
- Autotest
  - SynoCam hardware reset：Pending RD，等 SNM-307 處理完 default param 才能把預設值整理進 script
  - SynoCam UI autotest：階段 1、2 Done（44 測項 4 機全綠、上 SNQ Jenkins），階段 3 修 32 個排除測項 Working（10/30 已完成 3 項、剩 29），階段 4 Working（新增 FC600 魚眼測項 4 項，在 dev）
- 已完成（WK42 列入 Completed）：VPN plus server（VPNPlus 1.4.12：bug、Server／Client 升級測試、上架、上架後檢查，2026-10-30 使用者確認）；Android VPN plus app 上架後檢查；Android DS router app checklist／submit 與上架後檢查；SynoCam 定版測試 to 新版 synocamlib（Hew & Hall 完成；code review: Hall 還要做）
- 績效考核 11/06 開始：更新 2026 工作流程改善項目（SNQ 11/02 週報；已列 WK42 Others Note）
- Future Plan：嘗試改用 SQA，取代舊版 jenkins（WK42 無進度）
- Auto 定期會議（Host，見 `meetings/auto-monthly/`）
  - 2026 十月份：10/29（四）PM 3:00。會議區塊已建好（專案進度表＋個人進度），10/22 匯出時只有 Hew 填了個人進度；「Rumi:」已於 10/27 補上四階段
  - 會前：SNQ 每周報告 10/26 已代為提醒——與會者請在 10/28（三）14:00 前把進度寫進 Automation 會議記錄；我自己的個人進度也要在這之前補上
  - 會後：在「會議討論記錄」寫結論（九月份這一格也是空的）；把 SynoCI 議題整理到週五 10:00 @10B103 的 SynoCam to SynoCI 會議，並在週四下午提醒
  - 開會時間：SNQ 每周報告（團隊共用文件）寫「每個月最後一周的周四 15:00 @10B201」，與九月 9/24、十月 10/29 實際排程相符。仍不一致、待確認：會議文件置頂寫「倒數第二周」，十、九月區塊地點寫 11A102；我的 weekly report 概要寫「週四 AM 10:00 10B204」
- SNQ 每周報告（整組週會，每週一 14:00～15:00 @10B101，見 `meetings/snq-weekly/`）裡指派給我的事
  - Android DS Router 2.2.0：Submit Check 10/21～10/23；Release 10/27 上架後檢查（備註：無 Release 後 Plan 刪除）——WK42 兩項都 Done
  - DSM 7.5 Checklist 轉自動化：我是先鋒（見 `meetings/auto-monthly/` 九月份 HS 項目）；10/26 週報提醒各 Team 把所需環境（含陪測，每份一台 NAS）布好，期限 10/21（三）下班前
  - 我在週報的 owner 身分：「流程優化改善會議」的自動化會議

若待辦項目變多、或單一項目內容變長，改把該項目移到 `items/`（見 `items/README.md`），這裡只留索引。

## Blockers

- 本機 `backup/todo-report-local-ca98c33` 已多餘（內容已在上游 `4599972`；本機已對齊上游，該 commit 不在本機 master 歷史中），刪除指令 `git branch -D` 被 permission-lifecycle hook 擋下，需使用者手動執行：
  `git -C ~/.claude/agent-space-rumi branch -D backup/todo-report-local-ca98c33`
- 線上 weekly report 沒有編輯 API：寫入改用整份覆蓋（見 README「寫回線上文件」）。
