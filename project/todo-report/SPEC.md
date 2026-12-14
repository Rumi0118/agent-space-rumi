# SPEC

## 網頁

### SynoCam to SynoCI Peer Review 參考頁

- 用途：Yuki 幫 Rumi 寫 peer review 時參考，可直接點開各對話、文件、git 連結（2026-11-24 使用者要求，依 `agent-knowledge/tools/web-builder` 製作）。
- 內容方向（使用者裁示）：SynoCam 開發幾乎是 Yuki 出力，Rumi 是協助角色，語氣不誇大；重點放在「Rumi 寫 code、Yuki review」。定位是給 Yuki 填問卷用的素材，寫實際工作內容（git 改動：做了哪些功能、改了什麼），不寫對話往來。
- 網址：http://10.17.173.1/Rumi_tmp/synoci-peer-review/index.html（給別人的連結一律寫到 `index.html`，只寫到資料夾的話別人的電腦打不開）
- 存放位置：`\\10.17.173.1\web\Rumi_tmp\synoci-peer-review\index.html`（目標端，跟 queue-status 同一處）；專案內存一份相同的 `web/synoci-peer-review/index.html`，改網頁時兩處一起更新。
- 形式：單一靜態 HTML，沒有排程、背景工作或登入資料，所以不需要 credential-security。
- 內容來源：整理稿 `reports/2026-peer-review-synoci-yuki.md`；頁尾有資料來源連結，頁內「連結清單」列出原始對話（DM 36755、頻道 353735）、會議記錄、申請書、規格、python-synocamlib。
- 更新方式：先改整理稿，再照它改 HTML、複製到上方位置，用 `curl` 抓網址跟本機檔比對是否一致。
- 限制：已排除對話中的帳號密碼；每次更新前都要掃一次密碼字串。

## 線上文件格式

適用文件：Rumi 週報（`16StZhR6bze5j8VLapZFkjvJqkWwPDil`）與 Auto 會議記錄（`16XFPdwQk3aBKsamjabk8Ax10LFyLFUU`）。每項都以線上匯出的 docx 為檢查對象，答案只有是／否。

### 週報（Rumi_2026_Weekly_Report）

1. 新週次放在文件最上方、標題為 `WKnn[MM/DD~MM/DD]`，週次沿用線上文件編號；段落順序固定為 Bug Status／Completed Task／Ongoing Task／Future Plan／心得與分享／Others Note。（來源：README「範圍」）
2. Bug Status 是表格，欄位為 產品／Assigned／Create／Verified／Re-do；Ongoing 是表格，欄位為 產品／項目／預定完成／重點；Autotest 是表格，欄位為 項目／狀態／重點。三張表框線 A6A6A6、表頭底色 #d9e2f3、字 10pt。（來源：2026-12-04 使用者「可以參考其他會議記錄的排版 也可以做成表格」，選「全部表格化」）
3. Ongoing 表「重點」格用粗體分類標題（進度／時程／注意／限制／負責／參考等）加底下的 bullet 清單；時程一行一項，不寫成箭頭串。（來源：2026-12-07 使用者「重點 裡面的項目再幫我縮排分行分類排版過」）
4. 工單編號（`#1286`、`SNM-307`、`SNQAUTOTEST-2`）、QChecker／Jenkins／報告編號一律是超連結，網址為 `https://workplus.synology.inc/key/<專案 KEY>/issues/<序號>`（或該報告自己的網址），不留純文字。（來源：2026-12-11 使用者「SNQAUTOTEST-2 這個要做超連結」「我的週報裡面的也是」）
5. 日期寫法 `MM/DD`；已完成項目結尾用「- Done」，進行中用「- Working」，未開始用「- To do」，與同表其他列一致。（來源：既有 WK42～WK48 寫法，無使用者另行裁示）
6. 新週次以外的段落（含舊週次與其他人的內容）與寫入前逐段 0 差異。（來源：2026-10-27 使用者「不要改到原本的其他人的內容和格式」）
7. Bug Status 的數字由使用者提供或取自 QC Dashboard，不自行填寫；使用者已填的數字不覆蓋。（來源：README「Bug Status」、2026-12-04 使用者「nano 4 的數字我填好了」）

### Auto 會議記錄

1. 只在當月區塊內新增「會議討論記錄」「個人進度及討論項目」與自己的「Rumi:」段；別人的段落、專案進度表格內部不改。（來源：2026-10-27 使用者「不要改到原本的其他人的內容和格式」、「那個表格內部不要動」）
2. 新增段落的清單層級、字型、顏色與同區塊既有段落（上一個月份）相同；「Rumi:」下依 專案 → 子項 → 細項 分層。
3. 專案名稱與工單編號的超連結規則同週報第 4 項；Checklist、Report 等已有的連結沿用原連結。

### 寫回線上文件的驗收

1. 一律用匯出 docx → 改 `word/document.xml` → `tools/fixshd.py` → `office import --conflict-action overwrite` 的整份覆蓋；不用 HTML 貼上、不 import md 再貼上。覆蓋後 file_id 與永久連結不變。（來源：2026-10-27 使用者「這樣貼上去格式整個就不對」「想辦法自動處理 我實在沒有心力在這邊跟你校對格式」）
2. 覆蓋前先匯入 My Drive 試轉，再匯出用 `tools/cmp_docx.py` 比對：只有預期的段落增刪或換字，其餘 format diffs 為 0；表格數、圖片 hash、註解、書籤、螢光（colored shd）數量不變，超連結數量只增加預期的數目。
3. 試轉檔（.docx 與 .odoc 兩個）用 `drive delete --permanent` 刪掉；覆蓋前再查一次線上 `modified_time` 與讀取時相同，不同就用新匯出重做。
4. 覆蓋後重新匯出，與試轉匯出比 format diffs 為 0。
5. 備份與暫存依 `/close-check-rumi` 處理，不問使用者：暫存資料夾用 `archive-move` 搬到 NAS 並驗 SHA256，My Drive 不留備份。（來源：2026-11-06 使用者裁示）

