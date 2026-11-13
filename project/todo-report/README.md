---
kind: project
---

# todo-report

## 目標

- 我手上的工作待辦都記在這裡，每件事的狀態（進行中／完成／放棄）查得到，不會漏掉或重複追
- 每週 weekly report 能直接從這裡已完成與進行中的事項整理出來，不必每週從頭回想
- 整理好的 weekly report 內容能直接貼回線上的 weekly report 文件，格式與既有週次一致

## 範圍

- 待辦事項：項目少時直接寫在 `STATE.md`；變多或單件內容變長時，一件一檔放 `items/todo-<slug>.md`，完成後搬到 `archive/`
- Weekly report：每週一檔 `reports/<YYYY>-WK<nn>.md`，週次沿用線上文件自己的 `WKnn[MM/DD~MM/DD]` 編號（不是 ISO 週）；內容由本週完成／進行中的待辦整理而來，段落與線上文件相同：Bug Status／Completed Task／Ongoing Task／Future Plan／心得與分享／Others Note
- 線上 weekly report 文件（Synology Office）：https://office.synology.com/oo/r/16StZhR6bze5j8VLapZFkjvJqkWwPDil#heading_id=E3uk8VfMDo ——新週次在文件最上方；讀取用 synoagentcli（見 `agent-knowledge/synology-office/synoagentcli`）：
  `synoagentcli office export --link-id <上方 URL> --format md -o <本機暫存路徑>`
  全文含全年歷史（數百 KB），只把需要的週次段落存進 `reports/`，不存整份匯出檔；寫回線上文件見下方「寫回線上文件」
- Auto 定期會議（我是 Host，每月一次）：會議前準備當月會議區塊並提醒與會者、會後整理「會議討論記錄」結論、把 SynoCI 相關議題轉到週五的 SynoCam to SynoCI 會議。每月一檔 `meetings/auto-monthly/<YYYY-MM>.md`，存當月段落與我整理的內容；置頂規則存 `meetings/auto-monthly/pinned.md`
  - 線上文件：https://office.synology.com/oo/r/16XFPdwQk3aBKsamjabk8Ax10LFyLFUU#heading_id=2aSrApGEVf ——新月份在置頂／文件區塊下方最上面；同樣用 synoagentcli `office export` 讀取。匯出檔內含 base64 截圖（約 800 KB），存進 repo 前要拿掉圖片
- SNQ 整組每周報告（週會，每週一 14:00～15:00 @10B101；我是參與者，不是 Host）：從中蒐集指派給我的任務、release 時程與跟我主持的會議有關的提醒，整理進 `STATE.md`。每週一檔 `meetings/snq-weekly/<YYYY-MM-DD>.md`（日期＝週會當天），存該週段落、拿掉截圖
  - 線上文件：https://office.synology.com/oo/r/18oNmx22pyM2N17QyDUaJV5uJSd71Mad ——頂端是常駐資訊（會議時間、時程、各會議 owner），下面每週一段，最新在上，以「==== MM/DD 會議內容結束 ====」分隔；匯出約 1.2 MB，含 base64 截圖

## 週報各項進度的查法

整理每週 report 時，逐項用下列方法查現況，再用 AskUserQuestion（中文）向使用者確認。

- SVS 時程異動：
  1. 匯出 PM 時程表 https://office.synology.com/oo/r/13xdcggllZU3IfRlSVuBk3AO6fLSsFIB#tid=6 ：`synoagentcli office export --link-id <URL> --format ms --ms-extension xlsx -o <暫存>.xlsx`（`--format xlsx` 無效、不會產檔）。
  2. 用 openpyxl（`read_only=True, data_only=True`）讀：每週一個分頁（例「Oct 30, 2026 (WIP)」），B 欄 Milestone、C～F 欄 Start／Finish／Owner／Done；最新分頁與前一週分頁逐列比對日期。
  3. 讀「Notes / Project notes」那一列（延期原因與新舊日期都寫在這），再對照 SNQ 整組每周報告的時程段落。
  4. 使用者裁示：weekly report 的日期照 PM 表更新（「預定完成日」用 Official Release 1）。
- SRM 時程（週報 SRM 標題後的「時程」連結）：
  1. 匯出 2026_Router Schedule Overview https://office.synology.com/oo/r/19kPh4Za5Blci7sAYoBMbmuAhr3SEqXb#tid=18 ：`synoagentcli office export --link-id <URL> --format ms --ms-extension xlsx -o <暫存>.xlsx`。
  2. 每週一個分頁（例「10_30」「10_23」，最新在專案分頁之後的第一個）。第 1 列是各產品名稱（例「VPNPlus 1.4.12」「[iPhone] Synology VPN Plus 1.1.0」「[iPhone] DS Router 2.2.0」），每個產品佔 5 欄 Start／Finish／Owner／Result／Remark；第 3 列 WorkPlus Milestone 連結（用 openpyxl 非 read_only 讀 `cell.hyperlink.target`）；A 欄 Stage、B 欄 Item。已上架的產品會從新分頁消失。
  3. 對照方式：VPN plus server＝VPNPlus 1.4.12（milestone 14429），「預定完成日」用 Official release / Rolling Release 的 Start；iOS VPN plus app＝[iPhone] Synology VPN Plus 1.1.0（VPNPLUS_I 14471），iOS DS router app＝[iPhone] DS Router 2.2.0（DSROUTER_I 14472）。最新分頁與前一週分頁逐列比對日期。
- VPN Plus server bug：`synoagentcli workplus issue search --project VPN_PLUS --query "Milestone = 14429" --page-size 50`，看每張 status。
- SynoCam hardware reset：等 RD 處理 default param，進度看 WorkPlus SNM-307（`synoagentcli workplus issue get <URL>`）。
- SynoCam UI autotest：NAS `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/STATE.md` 的「主要運作順序」四階段與「階段 item 索引」。
- Bug Status：使用者手動查 qc-dashboard（https://qc-dashboard.synology.qc/BugPage/Index#165 、 https://qc-dashboard.synology.qc/progress-review/index ），需帳密登入；本機 Browser pane 不能開外部網址，agent 讀不到，數字由使用者提供（2026-10-27 WK42 沿用上週）。
  - 之後改從 QC Dashboard 取得（2026-11-13 使用者提供，待實作，見 STATE 待辦）：作法指引在投影片 https://office.synology.com/oo/r/1Acw12QA9XowZjFdLNXl6Afm90rLJR31#slide_id=MSOFFICE_SLIDE_0 。實作前數字仍由使用者提供（WK44 四項都是 0）。
- 中文輸出：Git Bash console 會把中文印成亂碼，先寫進 UTF-8 檔再用 Read 讀。
- 寫回線上文件：synoagentcli 沒有編輯既有 Office 文件的指令（office 只有 export／import 成新檔／create-office／spreadsheet），改用「整份覆蓋」自動寫入，不必使用者貼上（使用者要求自動處理、不要人工校對格式）。
  - 不要用 HTML 複製貼上：使用者回報清單層級／編號跑掉、字型大小不一致。
  - 不要 import md 再貼上：2026-10-27 試過，貼上後跟上週有落差。字一律 12pt，週次標題變成灰色斜體 12pt，段落標題沒有底線、前後多空行，行距單行。每一層清單各自成一個獨立清單，編號樣式跟上週不同。暫存 odoc 由使用者複製貼上的做法也一樣會跑格式。
  - 做法（2026-10-27 WK42 實際用過）：
    1. 匯出線上週報：`office export --link-id <週報 URL> --format ms --ms-extension docx -o wr.docx`，解壓到 `x/`。
    2. 備份：把 wr.docx 改名（例 `Rumi_2026_Weekly_Report_backup_<YYYYMMDD>.docx`）`office import --parent 371535656500863909`（My Drive 根目錄）。
    3. `python -I tools/gen_wk_docx.py x/ <週報 md，去掉第一行註解> wk.docx`：以上週段落為樣板產生新週次，每段沿用上週對應段落的 pPr（清單 numId／ilvl、行距）與 run 格式。樣板對照表在腳本的 `tmpl`，結構有增減時要改；腳本目前寫死 WK42 的超連結 rel 前綴與 WK41 標題段落編號，下一週要跟著改。
    4. `python -I tools/splice_week.py wr.docx wk.docx Rumi_2026_Weekly_Report.docx WK43 WK42`：把新週次插在上週標題前（已存在就整段取代），並把 Synology 匯出的螢光筆 `<w:shd w:fill="#fff001"/>` 轉成標準 shd——不轉的話 import 會把全文 171 處螢光標記全部丟掉。
    5. 覆蓋：`office import Rumi_2026_Weekly_Report.docx --parent 926001061303482860 --conflict-action overwrite`。同資料夾同名會覆蓋原 odoc 內容，file_id 與永久連結不變；上傳的 docx 原檔會自動進垃圾桶。
  - 新增一週（2026-11-06 WK43 起改用，取代上面 3～4 步）：`python -I tools/clone_week.py wr.docx <指令檔> out.docx <上週 如 WK43>`：把上週整段原樣複製到上週標題前（書籤、註解範圍拿掉，超連結與格式全留），再依指令檔（`set`／`del`／`after`，用法見腳本開頭）改段，同時轉螢光 shd；不必再改寫死的段落編號。後續流程同下方「改既有某一段」（試轉 → cmp → 刪試轉 → 確認 modified_time → 備份 → 覆蓋 → cmp）。cmp 預期：只多新週次段落，bookmarks +1（新標題）、hyperlinks 增加數＝複製段的連結數，其餘全同。
  - 驗證：覆蓋後再 export 成 docx，和步驟 1 的 wr.docx 比：新週次之前、上週標題之後的段落逐段 pPr／rPr 與文字 0 差異；新週次段落與上週樣板比；註解、書籤、圖片、超連結、螢光標記數量相同（WK42：13／3333 段 0 差異，comments 30、bookmarks 55、media 2、hyperlinks 944、highlights 171）。`w:pict` 會變 `w:drawing`，圖片數不變，無害。
  - 驗證通過後刪掉 My Drive 上的暫存 odoc。覆蓋前備份與本機暫存不必問使用者，依 `/close-check-rumi` 收尾規則處理：備份 odoc 匯出成 docx，連同暫存打包，用 synology-agent-script `archive-move` 搬到 NAS（SHA256 驗證），再 `drive delete` 備份（2026-11-06 使用者裁示）。
  - 多人共用文件（Auto 會議）只插幾段時：用 `tools/insert_paras.py <匯出 docx> <文字檔> <輸出 docx> <區塊標題字> <錨點段落開頭>`，新段落接在錨點後、格式照錨點，其他段落不動。流程：匯出 → 插入 → 用暫存名 import 到 My Drive 試轉、再匯出，跑 `tools/cmp_docx.py` 比對 → 刪試轉檔 → 覆蓋前重新匯出、`drive get` 看 modified_time 沒變（有變就用新匯出重做，避免蓋掉別人剛寫的）→ 備份 → 輸出檔命名成線上文件同名 .docx，`--conflict-action overwrite` 覆蓋 → 再匯出跑 cmp_docx。Auto 會議文件 parent 資料夾 ID：727155303564492049。
  - 改既有某一段（例：拆成兩項、改日期）：`tools/replace_para.py <匯出 docx> <文字檔> <輸出 docx> <起點段落開頭 如 WK42[> <終點段落開頭 如 WK41[> <原段落全文>`，在起訖之間把全文相符的唯一段落換成文字檔各行（行內用 Tab 分 run，各 run 沿用原段落對應 run 的格式），清單層級照原段落、自動編號會自己順延。後續流程同上一條（試轉 → cmp → 刪試轉 → 確認 modified_time → 備份 → 覆蓋 → cmp）。週報 parent 資料夾 ID：926001061303482860。注意 import docx 會產生同名 .docx 與 .odoc 兩個檔，試轉要 export 的是 .odoc 的 permanent_link，兩個都要刪（import 輸出有 `deletedOriginal` 時 .docx 已自動刪掉，只剩 .odoc；刪完用 `drive ls` 確認）。同文段落有好幾個（例：POE 與 Others 都是「NA」）時，第 7 個參數給區間內第幾個（從 1 起）。
  - 整塊搬段落（例：Ongoing 某項完成移到 Completed）：`tools/move_paras.py <匯出 docx> <輸出 docx> <起點段落開頭> <終點段落開頭> <第一段全文> <段數> <錨點段落全文> <錨點是區間內第幾個同文段落> [補段文字檔]`，原段落 XML 原樣搬到錨點後（超連結、格式都保留），補段格式照錨點；搬完要改標題字再接 replace_para。後續流程同上。
  - `tools/cmp_docx.py <前> <後> <報告>`：依文字對齊段落、列出增刪，對上的段落比樣式／清單層級／縮排／行距與每個 run 的格式、連結網址，另比表格格子、圖片 hash、註解、書籤、連結、彩色螢光數量。合格標準：只有預期的新增段落，format diffs 0，其餘全部相同。
  - My Drive 根目錄 ID 的查法：`drive ls --path /mydrive` 會失敗；改用 `drive recent --limit 100` 找 display_path 以 `/mydrive/` 開頭的檔案，取它的 parent_id。

## 作業規則

- 讀取、蒐集資料（本機檔案、synoagentcli 匯出線上文件、WorkPlus 等）可以直接做，不必先問
- 寫回本專案（STATE／items／reports／meetings 等檔案，含 commit／push）可以直接做，不必先問
- 備份、暫存檔依 `/close-check-rumi` 收尾規則處理，git 分支問題依 `/git-fix` 處理，都不必先問（2026-11-06 使用者裁示）
- 專案以外的內容（Synology Office 的 weekly report、會議記錄，或其他要寫進外部系統／貼回線上文件的內容）：先整理好要寫的內容給使用者看，經使用者確認後才寫入或交給使用者貼上
