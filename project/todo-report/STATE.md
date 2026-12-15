# STATE

## 目前進度

- 2026-12-15（續）：使用者要求「先幫我更新這禮拜的週報」。WK49 Bug Status 取自 QC Dashboard（12/14~12/18，token 取自 DPAPI 存放 `qcd-token`，UTF-16 解碼，只放環境變數）：DP 6.3.3 = 專案 DP 里程碑 DP6.3.3 的 Assigned 4（Verifying 2）、SVS 9.4.0 = 里程碑 DP6.4 的 5、nano4 5／0／5／0（Nano Update 專案、nano4 milestone）、Domotz 1；Created 全 0（本人本週無新建）。Ongoing：DP 里程碑 14420 共 25 筆（Verified 11、Verifying 2、Fixed 5、To do 4、NLR 3）、nano4 里程碑 14258 共 44 筆（Verified 27、Fixed 7、To do 3、其他 7）。其餘列沿用 WK48。試轉 cmp 只有上述文字差異、format diffs 0，覆蓋後與試轉相同，permanent link 不變。
- 2026-12-15：使用者要求「本週開始幫我新增 SRM 1.3.2-9366 nano 4 到我的週報」。線上週報原本沒有 WK49，新增 WK49[12/14~12/18]：以 WK48 整段（含 3 張表）複製（新工具 `tools/build_week_with_tables.py`，`clone_week.py` 不支援表格），Completed 改 NA，nano4 時程依 release 專案 12/15 會後口頭協調（Bug verify 12/18、Upgrade test 12/21~24、通知 Field test 12/24、Field test 12/24~01/06）並加「Nano Update 版號尚未取得」。其餘列與 Bug Status 數字沿用 WK48（未更新，待本週補）。My Drive 試轉 `cmp_docx.py`：只多 WK49 段、tables 6→9、hyperlinks 1077→1101、bookmarks 61→62、comments 30／media 2 不變；試轉檔已刪；覆蓋前 modified_time 未變；覆蓋後 format diffs 0、與試轉相同，permanent link 不變。`reports/2026-WK49.md` 同步。

- 2026-10-22：專案建立。用 synoagentcli 匯出線上 weekly report（WK01～WK41），WK41 段落存為 `reports/2026-WK41.md` 當基準；下方待辦由 WK41 的 Ongoing Task 整理而來。

### 2026-10-22 建立過程紀錄

- 依 `/home/jenkins/agent-workspace/_template` 建立骨架（README／USER-PROMPT／STATE／items／archive），本機 clone `~/.claude/agent-space-rumi` commit `ca98c33`，經 synology-git-backend `sync-upload-ahead -TempWorktree` 發布為上游 `4599972`（`verify-published` OK）。
- 一開始用 WebFetch 讀線上 weekly report：回傳空白（需登入），改用 synoagentcli `office export --link-id <URL> --format md` 成功，office 登入沿用既有快取，不需重新 auth；Git Bash 需先 `export PATH="$HOME/.bun/bin:$PATH"`。
- 讀取結果寫回專案：本機 commit `d83a92b`，以 `-Base 4599972 -Since ca98c33` 增量發布為上游 `0aa21ba`。整份匯出檔（約 326 KB）只暫存在本機，已刪除，未進 repo。
- 失誤與復原：第一次發布後，想把本機 master 對齊 `origin/master`，但本機 clone 的 origin 是 NAS 主樹，主樹還停在 `3c00012`（落後上游），`git reset --keep origin/master` 誤把本機退回 `3c00012`。事前已建 `backup/todo-report-local-ca98c33`，隨即 reset 回該 branch，內容無遺失。教訓：發布後要先用 `verify-published` 判斷，不能用本機 clone 的 `origin/master` 判斷是否已發布。
- `fetch-upstream-ref` 對本機 clone 失敗（「not known after fetching origin master」），因為本機 clone 的 origin 是落後的 NAS 主樹，不是上游。
- 2026-10-27：NAS 主樹已跟上上游（含本專案），本機 clone fast-forward 到 `085d06c`，本機與上游已一致。

### 2026-11-24

- Peer review 素材：使用者要給 Yuki Chen 參考填問卷，整理 SynoCam to SynoCI 合作資料，存 `reports/2026-peer-review-synoci-yuki.md`（時間軸、分工、決策、雙向 code review、成果、連結），尚未傳給 Yuki，由使用者決定是否轉交。
  - 來源：DM 36755、頻道 353735（含 thread）、2025／2026 會議記錄、細部規格、申請書、python-synocamlib git log（在 NAS clone）、週報。
  - 限制：MR comment 需 GitLab token 讀不到；週報沒有專門的成果投影片，改列相關報告與簡報。
  - 對話裡有帳號密碼，整理檔已排除。
  - 使用者改方向：是 Yuki 幫 Rumi 寫 peer review；SynoCam 主要是 Yuki 出力，Rumi 是協助角色，不要誇大，著重 Rumi 寫 code 給 Yuki review 的往來。整理稿與網頁已依此重寫（更正：#2309、#2324 的 reviewer 是 Hew、shouhung 等人，不是 Yuki）。
  - 使用者回饋對話往來寫太多、沒幫助，要改成問卷素材：整理稿與網頁改以 git 實際改動為主（synowebapi MR 1363／1371、synocamlib #2294 的功能清單、review 後的修改），另列 Rumi review Yuki、協助工作、交付後延續、問卷參考表。
  - 使用者要求存回專案：網頁 HTML 收進 `web/synoci-peer-review/index.html`（與線上版相同），NAS 主樹 fast-forward 到上游。
  - 一頁式網頁：http://10.17.173.1/Rumi_tmp/synoci-peer-review/index.html（規格見 SPEC；2026-11-25 使用者指出連結要寫到 index.html 別人才打得開），部署後 curl 比對一致、密碼字串掃描無結果。
  - synoagentcli chat 原本報 Missing username：`~/.synoagentcli/setting.json` 補上 hosts.chat.auth（從 office 複製）與 serviceHosts.chat，備份 `setting.json.bak-20261124`。
- WK46 週報更新暫停中，2026-11-26 已完成（見下）。

### 2026-11-26

- 使用者要求整理本週週報 WK46[11/23~11/26]（WK46 段原本是 WK45 原樣複製）：SVS 9.3.1 今天 release；幫忙跑 DP 自動升級測試（Jenkins sqa `pkg.SurveillanceDevicePackUpgrade.manual` #18、`pkg.SurveillanceDevicePackUpgrade-DSM7-1-branch.manual` #15），中間 DVA7400 換硬碟後正常。Jenkins 要登入讀不到報告內容，使用者說附連結、標題寫 report 即可。
  - 查到的進度：SVS PM 表 Code Freeze 2、SW version lock 11/20 打勾，Official Release 1 改 11/26，新增 Android 3.15.1。SRM 時程表 11_27 對 11_20：VPNPlus 1.4.13 Upgrade 11/30～12/01、Rolling 12/02～12/15；TPS 1.3.5 Upgrade 12/09～12/10、Rolling 12/10～12/24；SRM 1.3.2 nano4 Upgrade 12/21～12/23、Internal 12/24～12/30、Rolling 2027/01/07～01/21；iOS 兩項不變。SNQ 11/23 週報：Rumi 的 VPN Plus Bug Verify 11/19～11/26、Upgrade Test 11/30～12/01；績效面談 11/26～11/27；自動化會議 11/26。SNM-307 仍 To do。UI autotest：11/18 起改以兩個主要目標推進，DC400 改由 DC800 接手；階段數字不變。
  - 經 AskUserQuestion 確認草稿後寫入：Bug Status 標題改 DP 6.3.2（四項 0）；SVS 移到 Completed（附兩個 report 連結、DVA7400 換硬碟），Ongoing SVS 只留「注意會議記錄 DP 事件」；SRM 三項日期更新、VPN Plus 子項改成 Bug verify／Upgrade test 日期；UI autotest 加兩個主要目標一行；Others 改績效面談與自動化會議。
  - 寫法：現有工具都不能新增超連結，改用單次腳本直接改 document.xml 並在 rels 加 External hyperlink（腳本隨暫存歸檔）。My Drive 試轉 `cmp_docx.py`：只有預定段落變動，format diffs 0，comments 30、bookmarks 59、media 2、colored shd 170 全同，hyperlinks 1017→1019；試轉檔已刪；覆蓋前重新匯出 document.xml 與原匯出相同；覆蓋後比對結果與試轉一致，permanent link 不變。WK46 段存 `reports/2026-WK46.md`。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261126.odoc`，已匯出成 docx，連同暫存（含單次腳本 `scr/edit46.py`）一起打包，用 `archive-move` 搬到 NAS `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\todo-report-backups-20261126.zip`（SHA256 277782AE…2301CFD），再 `drive delete`；`drive ls --parent` 確認 My Drive 已無週報備份。本機原暫存資料夾刪除被 hook 擋下，已移到 `C:\ClaudeCode\tmp\.trash\20261127\`。
  - 發布後 NAS 主樹 ff 失敗：NAS 獨有的兩個 commit，其樹與上游 18423eb3 相同，所以直接對齊上游（細節見 synology-agent-script-maintain `todo-realign-main-tree-no-discard-…` 的 2026-11-27 更新）。
- 待改善：現有 tools（`replace_para.py` 等）不能新增含超連結的段落，WK46 改用單次腳本；之後如果還需要新增連結，把這個能力併進 `tools/`。

### 2026-12-04

- 使用者要求整理本週週報 WK47[11/30~12/04]，來源除會議記錄外加 `/home/jenkins/agent-workspace/release`（VPN Plus 1.4.13 STATE 等）；建議與做法用 /initiative 檢查。
  - 查到的進度：VPN Plus 1.4.13 Bug verify 全關（Milestone 15087：234 筆，Verified 233、Not a bug 1）；新增 CRITICAL #3298（softethervpn 對外管理介面）已 Verified，最終版改 0705、Release 延後一週到 12/09，升級測試用 0705 重跑；Release note 待 RD／PM 補齊。DP 6.3.3（Milestone 14420，Integration Freeze 12/21、預定 12/29）；SVS 9.4.0（FS meeting 11/30、FC2 12/04、只有 x86_64 能當 CMS Host）；SRM 1.3.2 nano4 由 Rumi Host；DSM 7.5（Owner Rumi，2027/01/26）multiple homes 驗證原則說明會 12/02；UI autotest 12/01 起改三個優先順序；DSM 7.5 轉 checklist 12/11 前完成 review；自動化會議 12/31。
  - 使用者回答：Bug Status 放 DP 6.3.3（Assigned 10，其餘 0）與 VPN Plus 1.4.13（全 0），另加 SRM 1.3.2-9366 nano 4 四項留空由使用者自己填；同意寫進線上。
  - 寫法：clone_week.py 的 set／after 不能處理含超連結段落、不能改清單層級，改用單次腳本 `build_wk.py`（以 WK46 段落為樣板，spec 指定保留／換字／改 ilvl／附加，`{{字|url}}` 產生新 External hyperlink），新段插在 WK46 前。My Drive 試轉 `cmp_docx.py`：只多 WK47 96 段，format diffs 1 為空白段對齊誤判（A12/B108 draw），comments 30、media 2、colored shd 170 全同；bookmarks 59→60、hyperlinks 1019→1041（複製 18＋新增 4）；試轉檔已刪；覆蓋後比對與試轉一致，permanent link 不變。WK47 段存 `reports/2026-WK47.md`。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261204`（odoc＋import 用的 docx），本機同一份 docx 連同暫存（含 `build_wk.py`、spec、cmp 結果）打包，用 `archive-move` 搬到 NAS `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\todo-report-backups-20261204.zip`（SHA256 C8321574…0BBE949B），再 `drive delete` odoc 與 docx；`drive ls --parent` 確認 My Drive 已無週報備份。
- 待改善：新增含超連結段落的能力（`build_wk.py`）仍是單次腳本，下次再需要時併進 `tools/`。
- 同日二版：使用者要求「內容幫我排版濃縮一下 用 /initiative 現在內容不太好閱讀 可以參考其他會議記錄的排版 也可以做成表格 另外 nano 4 的數字我填好了」，ASK 選「全部表格化」；另要求把 12/03 AI 分享會（https://office.synology.com/oo/r/1AB15qSvLakbOu1cuT5EH14DW47bGk7e ）加進週報。
  - 寫法：單次腳本 `build.py` 把 WK47 的 Bug Status／Ongoing（SVS、SRM 以 vMerge 合併產品欄）／Autotest 改成三張表（框線 A6A6A6、表頭底 #d9e2f3、10pt），Completed 兩項各併成一段；Future Plan 之後原樣保留，「心得與分享」的改善項目後插入 AI 分享會 5 段（DP 驗證用專案、qa-wiki-editing／web-browser-control、credential-security、web-builder）。nano 4 的 13 由 assert 確認沿用使用者填的值。
  - 轉檔地雷：`office import` 會丟掉沒有 `w:val` 的 `<w:shd w:fill="#..."/>`（舊週 170 處 #fff001 黃底），未改檔直接往返也會掉；補成 `<w:shd w:val="clear" w:color="auto" w:fill="#..."/>`（`fixshd.py`）後往返 0 差異。之後任何 import 前都要先跑這一步。
  - 驗證：My Drive 試轉 `cmp_docx.py`：77 處 format diffs 全在 WK47 段，WK46 以下 0 差異；tables 0→3、hyperlinks 1041→1050、colored shd 170→182（＋12 格表頭）、comments 30、bookmarks 60、media 2 不變；覆蓋後線上匯出與試轉 0 差異，permanent link 不變；試轉檔已刪。`reports/2026-WK47.md` 換成線上匯出的二版段落。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261204b`，本機 docx 連同 `build.py`、`fixshd.py`、t3.docx、cmp 結果用 `archive-move` 搬到 NAS `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\todo-report-backups-20261204b.zip`（SHA256 1818C4BE…1FC403220），再 `drive delete` My Drive 備份；`drive ls --parent` 確認已無週報備份。

### 2026-12-07

- 使用者要求：「在 Onging 裡面表格的 重點 裡面的項目再幫我縮排分行分類排版過」。
  - 覆蓋前先匯出線上版：與 12/04 覆蓋後只差 mesh 格使用者多一個空段（保留不動）。
  - 寫法：單次腳本 `restyle.py` 只換 Ongoing 表 DP 6.3.3、SVS 9.4.0、VPN Plus server 1.4.13、SRM 1.3.2 nano4、DSM 7.5 五列的「重點」儲存格：粗體分類標題（進度／時程／注意／限制／負責／待補 Release note／參考），底下用 numId 29 bullet 清單（ilvl 0／1，`w:ind` 縮成 280／560），時程箭頭拆成一行一項；既有超連結沿用原 rId。其餘列（TPS、iOS app、SRM 1.4、mesh、POE）不動。import 前照例跑 `fixshd.py`。
  - 驗證：My Drive 試轉 `cmp_docx.py`：差異全在 A47～A94（Ongoing 五個重點格），tables 3、hyperlinks 1050、colored shd 182、comments 30、bookmarks 60、media 2 不變；覆蓋後線上匯出與試轉 format diffs 0、md 相同，permanent link 不變；試轉檔已刪。注意：`office import` 回傳的 permanent_link 不是轉好的 odoc，export 會回 57391，要用 `drive ls` 找 odoc 的連結。`reports/2026-WK47.md` 換成三版。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261207`，本機 docx 連同 `restyle.py`、r2.docx、cmp 結果 `archive-move` 到 NAS `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\todo-report-backups-20261207.zip`（SHA256 5C7D41A6…D075273E22），再 `drive delete` My Drive 備份。

### 2026-12-09

- 使用者要求：「VPN plus 已經 release 了 /home/jenkins/agent-workspace/release/VPN_plus_1-4-13 幫我更新週報狀態」。依 NAS release 專案 STATE：PM 12/09 release，上架檢查七項 Rumi 12/09 完成。
  - 線上週報 WK48：Completed 的「無」換成 VPN Plus server 1.4.13 - Release (12/09)（0705 升級測試 - Done＋QChecker 26986／26972、上架後檢查 - Done、已知問題 Macbook Neo #3323 掛 1.4.14），格式照 WK46 Completed（numId 11，ilvl 0／1／2）；Ongoing 表刪掉 VPN 列，把它 vMerge restart 的「SRM - 時程」格交給 nano4 列。Release note 待補項目隨 release 拿掉。Bug Status 不動（截至 12/08）。
  - 寫法：單次腳本 `edit.py`（超連結沿用原 rId12～14），import 前跑 `fixshd.py`（tools 裡沒有，這次重寫一份，170 處補 w:val）。My Drive 試轉 `cmp_docx.py`：只有預期增刪，format diffs 0，comments 30、bookmarks 61、hyperlinks 1075、colored shd 194、media 2 不變；試轉檔已刪；覆蓋前 modified_time 未變；覆蓋後與試轉 tables 相同、format diffs 0，permanent link 不變。`reports/2026-WK48.md` 同步更新。
  - 覆蓋前備份：本機 docx 連同暫存 `archive-move` 到 NAS `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\todo-report-backups-20261209.zip`（SHA256 5AAA1F62…FE0DA4AA），再 `drive delete` My Drive 備份；`drive ls` 確認已無殘留。
- 待改善：`fixshd.py` 每次都是單次腳本，之後併進 `tools/`。

### 2026-12-11

- 使用者要求：「幫我整理本週的週報」（WK48 週五更新）。草稿經使用者確認後寫進線上週報。
  - 查到的進度：SVS／SRM 時程表（12/04 對 12/11）SVS 9.4.0、DP 6.3.3、nano4、TPS 1.3.5、iOS 兩項時程不變；DP 6.3.3 Milestone 14420 增為 24 筆（Verified 9、Verifying 1、Fixed 3、To do 4、No longer relevant 3）；nano4 Bug verify Verified 9、Verifying 2；Domotz #1286 仍 Fixed 待驗證；SNM-307 仍 To do（bochengk）。NAS：SynoCam UI autotest 12/11 新增 WorkPlus SNQAUTOTEST-4（結果信列測試機型）、自動觸發工作紀錄 SNQAUTOTEST-2、正式環境測試機改用公用機器；VPN Plus 升級測試 Jenkins job vpn-plus-upgrade 的 server1_preflight 試跑通過、報告頁 500 查出根因（build #22）。
  - Bug Status 由 QC Dashboard 取得（數字截至 12/11）：DP 6/0/0/0、nano4 9/0/9/0、Domotz 1/0/0/0、SVS 5/0/0/0；VPN Plus 1.4.13 event 12/10 已關閉，刪列（使用者選）。
  - 線上週報：Bug Status 換新數字並刪 VPN Plus 列；DP 與 nano4 重點格更新；Autotest 表 UI autotest 加自動觸發與 SNQAUTOTEST-4、新增「VPN Plus 升級測試 Jenkins 整合」列；Others「AI 分享會 12/10」標 Done；DSM 7.5 轉 checklist 沒有完成證據，維持 Working（使用者選）。
  - 做法：匯出線上 docx → 一次性腳本改 WK48 段 → `fixshd`（補 `<w:shd>` 缺的 w:val）→ My Drive 試轉 `cmp_docx.py` 只有預期差異 → 刪試轉檔 → 覆蓋前 modified_time 未變（1796874222）、備份 `Rumi_2026_Weekly_Report_backup_20261211` → 覆蓋 → 再匯出 `cmp_docx.py`：format diffs 0，tables 6、comments 30、bookmarks 61、hyperlinks 1075、colored shd 194、media 2 全同，permanent link 不變。`reports/2026-WK48.md` 同步更新。
  - 待確認：DSM 7.5 轉 checklist 是否已完成（12/11 預定）；下週 WK49 建段時照此刪／加。

- 同日追加：
  - Auto 會議記錄（`16XFPdwQk3aBKsamjabk8Ax10LFyLFUU`）新增 2026 十二月份區塊：「會議討論記錄」「個人進度及討論項目」與 Rumi 段（只寫自己的，Hew／Hall／HS 個人進度未寫）。流程同週報，覆蓋後重新匯出比對 format diffs 0。
  - 使用者要求「SNQAUTOTEST-2 要做超連結」「我的週報裡面的也是」：會議記錄與線上週報的 SNQAUTOTEST-2 都加超連結（連 SNQAUTOTEST-4 一併加，屬我延伸）；`reports/2026-WK48.md` 同步。超連結一次性腳本整理為 `tools/add_link.py`、`tools/pack_docx.py`（回應舊「待改善：超連結要有工具」）。
  - 使用者要求把格式要求整理成 SPEC：已在 `SPEC.md` 新增「線上文件格式」（週報、Auto 會議記錄、寫回驗收），每項附來源，供 `/spec-check` 使用；未執行 spec-check。

### 2026-12-08

- 使用者要求：「先幫我整理這周的周報 這個 wiki 的頁面更新也加到週報裡面 http://wiki.synology.qc/doku.php?id=ai_%E4%BD%BF%E7%94%A8%E7%AD%86%E8%A8%98」，新增 WK48[12/07~12/11]。
  - 經 ASK 裁示：Bug 數字以 QC Dashboard 為準；VPN Plus 1.4.13 還沒 release，留在 Ongoing（0705 升級測試完成、等 release，QChecker 26986／26972，#3323 Macbook Neo 掛 1.4.14）；其餘照草稿寫入。
  - Bug Status 首次由 agent 自己從 QC Dashboard 取得（數字截至 12/08）：DP 6.3.3 8/0/0/0、VPN Plus 1.4.13 0/1/0/0、nano4 17/0/0/0、Domotz 7.2.2 1/0/0/0（新增）、SVS 9.4.0 5/0/0/0（新增）。做法：NAS clone `qc-dashboard-mcp-server` 原始碼，以 stub mcp 在本機直接呼叫查詢函式，token 由使用者當次提供、只放環境變數 `QCD_ACCESS_TOKEN`，原始回應放 repo 外暫存、用完刪除。
  - 內容：Completed 寫「無」；Ongoing 更新 DP 6.3.3（21 筆）、SVS 9.4.0（FC2 Done、NFT2、FC3 12/18）、新增 Domotz 7.2.2（#1286）、VPN Plus、nano4（整體延一週，預定 2027/01/14）、TPS 1.3.5（Shou，12/17）；Autotest 改 SNM-307 assignee、UI autotest 下一步、DSM 7.5 轉 checklist 由 Hew & Kathy 分享；心得與分享加 AI 使用筆記 wiki 改版與 SNQ AI 協作框架；Others 加 AI 分享會 12/10。
  - 寫法：單次腳本 `build48.py` 複製 WK47 段改寫後插在 WK47 前（新增 6 個 rels），import 前照例跑 `fixshd.py`。My Drive 試轉 `cmp_docx.py`：只多 WK48 段（draw 差異為分隔圖對齊誤判，6 個 drawing 都在），tables 3→6、hyperlinks 1050→1075、bookmarks 60→61、colored shd 182→194，comments 30、media 2 不變；試轉檔已刪；覆蓋前重新匯出 online unchanged；覆蓋後與試轉一致、format diffs 0，permanent link 不變。WK48 段存 `reports/2026-WK48.md`。
  - 覆蓋前備份：本機 docx 連同暫存（`build48.py` 等）`archive-move` 到 NAS `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\todo-report-backups-20261208.zip`（SHA256 9477083A…5B6C），再 `drive delete` My Drive 備份；週報資料夾無殘留檔。

### 2026-11-12

- 使用者要求整理 2026 年度報告，目標有兩處：年度表 SNQ 分頁 18～26 列（1AUlbld2etFm7mvMqlyteHfjM2InE8v6#tid=20），以及 HRM 系統表格。
  - 草稿已存 `reports/2026-annual-draft.md` 備查，尚未寫入任何線上文件。
  - 來源：
    - 週報 WK01～WK43。
    - 2025 自評。
    - 2026 年度目標（年中面談）。
    - QA AI & Automation Log（19HGWb3edVKFZlJ2ErgpyQzq75R9shkN#tid=4）：Rumi 有 6 筆；Improvement Log 沒有 Rumi 的紀錄。
  - 讀不到「Autotest 本年度目標」（16UvFhRW…，匯出回 1003 權限錯誤）。
  - 等使用者回覆三件事：分類與順序、目標文件、DSM 7.5 是否列入。
  - 確認後才寫入 SNQ B18:D26，流程照週報：備份 → modified_time 檢查 → 覆蓋 → 比對，不動其他人的內容與格式。之後再準備 HRM 可貼上的文字。

### 2026-11-18

- 年度表排版：使用者要求「參考別人的換行跟排版」。
  - 參考 Daphne / Kathy 的格式，把 SNQ C18:D26 改成多行排版：Contribution 為標題＋「1.」分段＋縮排「- 」子項；Reference 為「標籤」行＋縮排「- 連結」，組間空一行。文字不變，用程式比對確認連結全部保留。
  - 經 AskUserQuestion 確認後寫入。寫前重讀 A1:F60，與前一次讀取相同；寫後整張比對，只變 C18:D26 的 18 格，內容相符。

### 2026-11-16

- 年度報告：使用者回覆三件事（照草稿排、目標文件再試、DSM 7.5 不列），HRM 要可貼上的文字。
  - 「Autotest 本年度目標」用 synoagentcli 重試仍回 1003，判斷未分享給此帳號，改以年中面談目標為準。
  - 年度表 SNQ B18:D26 依 WK44 進度更新後寫入：`spreadsheet values update --range 'SNQ!B18:D26' --values-json`，只寫目標格、不必整份覆蓋。寫入前重讀 A1:F40 與先前相同且目標格全空；寫入後比對只有 B18:D26 的 27 格改變、內容相符。
  - HRM 可貼上文字存 `reports/2026-annual-hrm.md`（A～E＋建議，E 列 4 位候選讓使用者挑 3 位），由使用者自行貼上並填分數。
  - 使用者提供年中面談文件（1944DIBEMxUZ4lacXe02y6ydVK3vRzvU，2019～2026 各年記錄）要求加入整理：HRM 文字補上 2026 書面記錄的 Claude 應用／自動化項目與主管回饋；年度表 21、24、26 列經 AskUserQuestion 確認後補寫（逐列 `values update SNQ!Cn:Dn`），寫前重讀與上次寫入後相同，寫後只變 5 格。
  - 使用者貼出 HRM 表格全部欄位（A 1～11、B 1～10、C／D 用 Add goal item、E Peer Review 與建議），`reports/2026-annual-hrm.md` 改成逐格草稿：每格附建議分數（有成果 5、一般 4、參與少 3 並寫下一步）與可貼上的補充說明，分數由使用者決定。

### 2026-11-13

- 使用者要求「幫我整理本周的進度到我的週報」：新增 WK44[11/09~11/13]，逐項查進度後用 AskUserQuestion 確認，存 `reports/2026-WK44.md`。
  - 查到的進度：SVS PM 表 Nov 13, 2026 (WIP) 對 Nov 6：Project notes「Code Freeze 2：11/10 -> 11/17、Release：11/17 -> 11/24」，Official Release 1 改 11/24，Release note review 與 Software Spec freeze 11/10 打勾，Bug Verification 2 尚未打勾。SRM 時程表 11_13：VPNPlus 1.4.13 Rolling 11/24～12/08；TPS 1.3.5 Rolling 12/01～12/17；SRM 1.3.2 nano4 Verify 11/30～12/04、Rolling 12/30～2027/01/21；iOS VPN Plus 1.1.0 Rolling 2027/01/12～01/18；iOS DS Router 2.2.0 Rolling 2027/01/26～02/01；新增 Draft 欄 [For Duo] VPN Plus 1.1.1、DS Router 2.2.1。11_6 分頁現在的值和 WK43 寫的不同（推測上週後被改過），以 11_13 為準。SNM-307 仍 To do。UI autotest（NAS STATE）階段 3 仍 3/32、階段 4 仍 2/4；階段性結案驗收 11/10 開始：驗收 1 Done，驗收 2 build #4 有 3 群錯誤（各開 item，投影片後修），驗收 3 成果投影片進行中；QA wiki 頁 11/12 建立。SNQ 11/16 週報：績效考核 11/10～11/16 填 HRM、QA 貢獻總表（Must）。
  - 使用者回答：Bug Status 四項都是 0（之後改從 QC Dashboard 取，見待辦）；Completed 寫 NA；SVS 照上週文字只改日期；SRM 照 11_13 更新並加 TPS 1.3.5；UI autotest 加一行驗收進度；Others 寫績效考核。
  - 寫進線上週報：`tools/clone_week.py` 複製 WK43 整段改寫。My Drive 試轉驗證後刪除，覆蓋前重新匯出比對 0 差異。覆蓋後 `cmp_docx.py`：只多 WK44 70 段、0 刪除，format diffs 0，comments 30、media 2、colored shd 170 全同；bookmarks 56→57、hyperlinks 961→977；permanent link 不變。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261113.odoc`，依 close-check-rumi 收尾規則歸檔到 NAS 後刪除。

### 2026-11-06

- 使用者要求「協助我更新這禮拜的週報」：新增 WK43[11/02~11/06]，逐項查進度後用 AskUserQuestion 確認，草稿存 `reports/2026-WK43.md`。
  - 查到的進度：SVS PM 表 Nov 6, 2026 (WIP) 對 Oct 30：Bug Verification 2 11/04 開始（大佈建：環境架設 2 天＋Stress 7 天；Project notes：結束日 11/9 -> 11/12），Code Freeze 2 日期清空，Private Beta 11/05，Official Release 1 仍 11/17。SRM 時程表 11_6 對 10_30：iOS VPN Plus 1.1.0 Rolling Release 延到 2027/01/25～02/01、iOS DS Router 2.2.0 延到 2027/03/10～03/17、SRM 1.3.2 nano4 去掉 Draft（Rolling Release 2027/01/06～01/21）、新排 VPNPlus 1.4.13（Rolling Release 11/24～12/08）、VPNPlus 1.4.12 已消失。SNM-307 仍 To do。UI autotest（NAS STATE）階段 3 仍 3/32，階段 4 FC600 魚眼 0070／0072 結案、0069／0071 間歇失敗蒐證中。SNQ 11/09 週報：Auto 會議 11/26，周三 14:00 前把進度寫進 Automation 會議記錄。
  - 使用者回答：Bug Status 先沿用 WK42；Completed 寫 NA；SVS 照預覽；SRM 更新 iOS 日期並新增 VPN Plus server 1.4.13、SRM 1.3.2 nano4；UI autotest 進度從 NAS 專案抓（階段 4 加「已完成 2 項」）；其餘沿用 WK42。
  - 寫進線上週報：新工具 `tools/clone_week.py` 把 WK42 整段原樣複製到 WK42 前（拿掉複製段的書籤／註解範圍），再依指令檔 set／del／after 改段。My Drive 試轉驗證後刪除，覆蓋前 modified_time 未變。覆蓋後 `cmp_docx.py`：只多 WK43 68 段、0 刪除，format diffs 0，comments 30、media 2、colored shd 170 全同；bookmarks 55→56（新標題）、hyperlinks 945→961（複製段沿用 WK42 的 16 個連結）；md 匯出 WK42 以下與覆蓋前逐字相同，permanent link 不變。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261106.odoc`，同日依 close-check-rumi 收尾規則處理（見下）。
- 使用者裁示「備份都依照 /close-check-rumi 裡面的方法處理」「git branch 的問題依照 /git-fix 處理」，都記進 README 作業規則，不再問：
  - 20261030、20261106 兩份 Drive 備份匯出成 docx，連同本機 /tmp 暫存（tmp.* 四個、wk43s、wk43d）打包，用 synology-agent-script `archive-move` 搬到 NAS `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\todo-report-backups-20261106.zip`（SHA256 CFA54BFC…74219E2D 兩端相同，110 個檔），再 `drive delete` 兩份備份，`drive ls` 確認 My Drive 已無週報備份。
  - `backup/todo-report-local-ca98c33`：upstream git-fix 已到 v0.6.0（本機 clone 原為 v0.4.4，先 `merge-ff` NAS 主樹到上游、本機 rebase 對齊 `af98469`），`branch-absorb.py` 量得 100% 已併入，用 wrapper `git-delete-branches` 收掉（`ok:true`，NAS／上游本來就沒有，本機分支與 origin 追蹤 ref 已移除）。

### 2026-10-30

- 使用者要求「用 ASK 協助我整理我的 report」：逐項查進度後用 AskUserQuestion 確認，更新本週 WK42（不新增 WK43）。
  - 查到的進度：SVS PM 表 Oct 30 (WIP) 與 Oct 23 的 9.3.1 欄相同；SRM 時程表 10_30 未變；VPN milestone 14429 仍 5 張全關；SNM-307 仍 To do；UI autotest（NAS STATE）階段 3 的 32 個排除測項已修好 3 個（test_0057／0058／0066，另新增 test_0067）、剩 29 個，階段 4 新寫 FC600 魚眼測項 test_0069～0072 在 dev；SNQ 11/02 週報：績效考核 11/06 開始、要更新 2026 工作流程改善項目。
  - 使用者回答：Bug Status 自己手改好了（Assigned 2／Create 0／Verified 4／Re-do 0）；VPN plus server 已上架、已完成上架後檢查 → 移到 Completed；UI autotest 加測項完成數目（階段 3＋4 都寫）；Others 加績效事項；其餘不變。
  - 寫進線上週報：新工具 `tools/move_paras.py` 把 Ongoing 的 VPN plus server 四段原樣搬到 Completed（補「上架後檢查 - Done」），`replace_para.py`（新增第 7 個參數：第幾個同文段落）改標題、階段 3／4、Others。My Drive 試轉驗證後刪除；覆蓋前發現 modified_time 變了（內容比對 0 差異，推測開著文件自動存檔），改用新匯出重做，產出 XML 與前次完全相同後才覆蓋。覆蓋後 `cmp_docx.py`：只有預定段落變動，format diffs 0，comments 30、bookmarks 55、media 2、hyperlinks 945、colored shd 170 全同，permanent link 不變。
  - 覆蓋前備份：My Drive `Rumi_2026_Weekly_Report_backup_20261030.odoc`，2026-11-06 已歸檔到 NAS 後刪除（見 2026-11-06）。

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

依線上 weekly report 的 Ongoing Task 分組；細節與連結見最新的 `reports/2026-WK48.md`（已寫進線上週報）。

- SVS
  - SVS 9.3.1 + DP 6.3.2 已於 11/26 release（WK46 移到 Completed，DP 自動升級測試 Done）
  - 留意會議記錄有沒有 DP 相關事件
  - DP 6.3.3：預定 12/29；Integration Freeze 12/21、Bug verify 12/22～12/23、Upgrade test 12/24～12/28；Milestone 14420
  - SVS 9.4.0：預定 2027/02/23 APAC、03/02 Germany、03/16 Global；FC2 12/04 Done、NFT2 12/07 起（LT 18→26 天）、FC3 12/18；只有 x86_64 能當 CMS Host
  - Domotz 7.2.2：預定 12/24；#1286 Fixed 待驗證
- DSM 7.5（Owner Rumi，支援 Hall、Hew；預定 2027/01/26）：Checklist 12/21～12/31、Upgrade 01/04～01/08、Internal 01/11～01/15；multiple homes 驗證原則（12/02 說明會）
- SRM（時程：2026_Router Schedule Overview，查法見 README；以下為 11_27 分頁）
  - iOS VPN plus app（[iPhone] Synology VPN Plus 1.1.0，預定完成日 2027/01/12＝Rolling Release 起日）：Rolling 01/12～01/18
  - iOS DS router app（[iPhone] DS Router 2.2.0，預定完成日 2027/01/26）：Rolling 01/26～02/01
  - TPS 1.3.5（Shou）：預定完成日 12/17（原 12/15），Upgrade test 12/15～12/16
  - SRM 1.3.2 nano4（Host：Rumi，整體延一週，預定 2027/01/14）：Bug verify 12/07～12/18、Checklist 12/21～12/24、Upgrade 12/28～12/30、Field test 12/31～01/06、Verify milestone 01/07～01/13
  - Draft：[For Duo][iPhone] VPN Plus 1.1.1、DS Router 2.2.1（只有 Code Freeze 日期，未列入週報）
  - SRM 1.4：週報寫 TBD；時程表沒有這個產品
  - 同仁家用 mesh 環境問題協助（長期，沒事不更新）：協助 Edward 更換 CAP RT6600ax（emmc life low）
- Autotest
  - SynoCam hardware reset：Pending RD，等 SNM-307 處理完 default param 才能把預設值整理進 script
  - SynoCam UI autotest：12/01 起改依三個優先順序推進：(1) 正式環境測項修好、11 台 CI 跑完（含驗收 2 的 3 群錯誤、build #6 svs test_0009 登入失敗）Working；(2) 第 1 階段排除的 29 項修好、4 機 CI 跑完；(3) 文件通過成果檢查。成果投影片 Working
  - DSM 7.5 轉 checklist：12/11 前完成 review，沒完成的先標 Pending Review
  - SynoCam 定版測試 to 新版 synocamlib：code review: Hall 還要做
- 已完成：WK42 列入 Completed 的 SRM 項目（VPN plus server 1.4.12、Android VPN plus app、Android DS router app）；WK43～WK45 Completed 寫 NA；WK46 Completed：SVS 9.3.1 + DP 6.3.2 release（11/26）；WK47 Completed：VPN Plus 1.4.13 Bug verify 全關、DSM 7.5 multiple homes 說明會（12/02）；WK48 Completed：VPN Plus server 1.4.13 release（12/09，上架後檢查 Done，#3323 Macbook Neo 掛 1.4.14）
- WK47 Bug Status 的 SRM 1.3.2-9366 nano 4 已由使用者填入（Assigned 13、Create 0、Verified 0、Re-do 0）
- 績效面談 11/26～11/27（WK46 Others Note）；QA 貢獻總表 SNQ 18～26 列已於 11/16 寫入，HRM 由使用者照 `reports/2026-annual-hrm.md` 自行貼上
- Bug Status 改從 QC Dashboard 取得：2026-12-08 起可用（NAS clone `qc-dashboard-mcp-server` 原始碼＋stub mcp 直接呼叫，見 12-08 紀錄）；每次需要使用者提供 token（只放環境變數，不寫進任何檔案）；qc-dashboard 只在內網、只有統計資料，不必提醒撤銷 token（2026-12-09 使用者裁示）
- Future Plan：嘗試改用 SQA，取代舊版 jenkins（WK44 無進度）
- Auto 定期會議（Host，見 `meetings/auto-monthly/`）
  - 2026 十二月份：12/31（週三 14:00 前將進度寫進 Automation 會議記錄；WK47 Others Note）
  - 2026 十一月份：11/26（四）15:00（SNQ 11/09、11/23 週報）；與會者周三 14:00 前把進度寫進 Automation 會議記錄
  - 十月份 10/29 會後：在「會議討論記錄」寫結論（九月份這一格也是空的）；把 SynoCI 議題整理到週五 10:00 @10B103 的 SynoCam to SynoCI 會議
  - 開會時間：SNQ 每周報告（團隊共用文件）寫「每個月最後一周的周四 15:00 @10B201」，與九月 9/24、十月 10/29 實際排程相符。仍不一致、待確認：會議文件置頂寫「倒數第二周」，十、九月區塊地點寫 11A102；我的 weekly report 概要寫「週四 AM 10:00 10B204」
- SNQ 每周報告（整組週會，每週一 14:00～15:00 @10B101，見 `meetings/snq-weekly/`）裡指派給我的事
  - Android DS Router 2.2.0：Submit Check 10/21～10/23；Release 10/27 上架後檢查（備註：無 Release 後 Plan 刪除）——WK42 兩項都 Done
  - DSM 7.5 Checklist 轉自動化：我是先鋒（見 `meetings/auto-monthly/` 九月份 HS 項目）；10/26 週報提醒各 Team 把所需環境（含陪測，每份一台 NAS）布好，期限 10/21（三）下班前
  - 我在週報的 owner 身分：「流程優化改善會議」的自動化會議

若待辦項目變多、或單一項目內容變長，改把該項目移到 `items/`（見 `items/README.md`），這裡只留索引。

## Blockers

- 線上 weekly report 沒有編輯 API：寫入改用整份覆蓋（見 README「寫回線上文件」）。
