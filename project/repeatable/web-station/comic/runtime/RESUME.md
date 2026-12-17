# RESUME — 最權威進度

## 現況（2026-10-27）

專案骨架剛建立；已唯讀掃描 NAS 現況（見 PROJECT.md）。**尚未動任何漫畫檔案、尚未寫程式。**
註：同日另有 Remote Control session「漫畫收藏整理與閱讀 APP」同時進行，動手前先看 `PROCESS_LOG.md` 與 `work-script\comic\` 是否已有成果，避免重複。

## 閱讀器進度（2026-10-29）

- 已寫：`C:\ClaudeCode\work-script\comic\web\`（`server.js`、`public\index.html`、`manifest.json`、3 個 PNG 圖示由 `gen-icons.js` 產生、`config.json`）。零 npm 依賴；前端 ES5。
- 已複製到 NAS `\\192.168.14.14\web\comic-reader\`；`todo-app\index.html` 已加第四分頁「漫畫」（iframe → `http://<host>:8002/`）。
- 功能：資料夾瀏覽（目錄／zip／cbz）、**預設左右翻頁（由左往右，往左滑＝下一頁；點左右側也可翻；可切換成上下捲動，2026-10-30）**、延遲載入、上一話／下一話、**閱讀進度存 NAS `comic-reader\data\progress.json`（全裝置共用、免登入）**、首頁「繼續閱讀」清單。進度每 1.2 秒節流存檔，離開頁面時也存。
- 【實測，本機 18002 + 讀 `\\192.168.14.14\Private\Comic`】`/api/ls` 103 個作品；zip 單元 `201室的井森小姐/第1回.zip` 46 頁、首尾頁圖片位元組正確（JPEG 檔頭）；進度 PUT／GET／最近清單正常；`..` 路徑穿越回 400；瀏覽器實開：續讀還原到存檔頁、捲動後進度存檔、重新載入還原正確。
- **未測**：資料夾型單元（`/api/img` 資料夾分支，本機掃前幾層沒找到有圖的資料夾，程式碼簡單但未跑過）；zip64、rar、pdf（v1 不支援，列表標「尚不支援」）；真機 iPad／iPhone／Android；NAS 上實際執行；PWA「加到主畫面」實機。
- **NAS 啟動（待使用者）**：DSM 任務排程表新增開機觸發使用者定義指令碼 `node /volume1/web/comic-reader/server.js &`（root）。`config.json` 的 `root` 目前填 `/volume1/Private/Comic`（**推測，未驗證**）；啟動後看 `:8002` 能否列出作品，不行再改 `root`。
- PWA 說明：無 service worker（需 https）；http 下「加到主畫面」仍可，行為等同網頁捷徑（iOS：Safari 分享 → 加入主畫面；Android：Chrome 選單 → 加到主畫面／安裝）。

## 待使用者決定

- [x] 閱讀 APP 形態：Web，放 NAS `\\192.168.14.14\web`（2026-10-27 已定）
- [x] NAS 上 Web 的 runtime：**Node 直跑，不用 Docker**（2026-10-27 使用者改選；取代稍早的 Docker 決定）。比照 `todo-app\server.js`（純 Node、零依賴）；port 避開 8001（建議 8002）。**前提更新（2026-10-28）**：NAS 上 `node` 可用（DSM 任務排程 `todo-app` 以 `node /volume1/web/todo-app/server.js &` 開機啟動，見總綱）；自啟方式比照該任務。**仍待確認**：Comic 在 NAS 的實體路徑（`web` 是 `/volume1/web/`，Comic 推測在 `/volume1/Private/Comic`，未驗證）。因此閱讀器實作須**零 npm 依賴或依賴可隨專案資料夾帶走**（縮圖與 zip 讀取自己用 Node 內建模組寫）。
- [x] 分類夾：**只保留 日漫／港漫／台漫 三個作為分類層**（2026-10-27 已定）。`0_已完結`、`WOW漫畫` 不保留為分類層，其內容的去向待看內容再議（「已完結」可改為作品標籤）。
- [x] `0_已完結` 的 47 個作品：**依國別分進 日漫／港漫／台漫**（2026-10-27 使用者選）；「已完結」不再是資料夾層，狀態改記在清單資料裡。
- [x] `WOW漫畫`（《國王歸來》《灰燼使者》共 17 個 zip）：**新增第四個分類 `美漫`，作品夾名加統一前綴 `WOW_`**（如 `美漫\WOW_國王歸來`、`美漫\WOW_灰燼使者`）（2026-10-27 使用者選定）。國別為使用者推測，尚未用內容驗證。分類層因此是 日漫／港漫／台漫／美漫 四個。
- [x] 疑似重複作品：由 Claude 用掃描資料逐組比對出合併建議（結果見 PROJECT.md「重複作品比對」）；合併前須再做內容比對（首頁圖／雜湊），不能只憑名稱。
- [x] 補圖網站：使用者之後再給站名；先做通用 downloader 骨架，站點 adapter 晚點補。
- [ ] 統一成 ZIP（需求 5）還是解壓成圖片（需求 3）？建議先做 APP 再選。
- [ ] 同作品重複夾（如 `[海賊王]…` vs `One Piece`）怎麼合併？
- [ ] `0_已完結`／`日漫`／`港漫`／`台漫`／`WOW漫畫` 是否保留為分類層？
- [ ] 要補圖的漫畫網站名稱。

## 已完成

- [x] 唯讀掃描腳本 `C:\ClaudeCode\work-script\comic\scan_library.js`（Node，零依賴）。2026-10-27 全庫實跑成功：200 秒、103 作品、15,252 單元、598,400 張圖。報告在 `work-script\comic\reports\2026-10-27T10-00-12\`（units/series/anomalies.csv + summary.json）。

## 掃描結果摘要

- 格式分佈（作品數）：純資料夾 68｜純 zip 24｜資料夾+zip 5｜純 rar 3｜資料夾+zip+rar 2｜資料夾+pdf 1。
- 單元：pdf 2,247、zip 1,855、rar 162（rar／pdf 尚未計頁數）。
- 異常：`.!ut` 2,614、無副檔名 914（多為 `.nomedia`）、`.html` 41、`.tmp` 41、`.txt` 12、`.url` 9、`.htm` 5、`.iso` 4、空資料夾 2。zip 的 central directory 皆可讀（只驗了目錄結構，內容完整性沒驗）。
- 單元辨識（啟發式）：輯 3,724｜話 5,123｜只有數字無法判定 3,776｜完全辨識不出 2,629 → 命名規則是下一步最大工作量。
- 有 3 個資料夾「自己有圖又有子資料夾」（`dir-has-subdirs`），整理時需人工看。

## 下一步

- [ ] 確認 NAS Container Manager 已安裝、Comic 實體路徑（如 `/volume1/Private/Comic`）。本機探測（實測）：預設的 22／5000／5001 不通（不代表 SSH／DSM 未啟用，可能改過埠）；8002 未佔用；8001 回 200，頁面標題 Dashboard，無法確定是 todo-app 還是 ipad-todo-app（兩者 README／程式都寫 8001）；`net view` 的共用清單（download、home、homes、music、OldData、photo、Private、surveillance、video、web）沒有 `docker`。**NAS 上有沒有 Node、Container Manager，沒有任何證據。**
- [ ] 列出 `0_已完結`、`WOW漫畫`、`日漫`／`港漫`／`台漫` 內容與重複作品夾比對清單，給使用者決定歸屬
- [ ] rar／pdf 計頁數（目前空白）
- [ ] 建 `names.json` 譯名表草稿，交使用者確認
- [ ] 挑 1~2 部試跑整理流程（dry-run）
- [ ] 寫 Web 閱讀器（本機 `work-script\comic\web\` 開發 → 複製到 `\\192.168.14.14\web\comic-reader\`）

## 2026-10-30 電子書（mobi／epub／txt）
- Books 目錄 \\192.168.14.14\Private\Books（NAS /volume1/Private/Books），config.json 加 booksRoot；虛擬路徑前綴 @books，首頁顯示「📚 電子書」。
- 調查：951 檔；mobi 578（皆無 DRM；漫畫 264／文字 79／混合 236）、pdb 75（BOOKMTIT，尚不支援）、txt 280、epub 23（在 mobi\Comic-魔偶馬戲團，是漫畫 epub）。
- 後端：books.js（mobi PalmDOC 解壓、epub、txt 編碼偵測 UTF-8/Big5/GB18030）；server.js 新增 /api/section、/api/res；/api/pages 回 kind=images|text；進度加 k:'t'、f(0..1)。
- 前端：文字閱讀器（章節、A-/A+、日夜、左右滑換章、進度還原）。mobi 漫畫沿用圖片翻頁模式。
- 本機測試通過（對真實 Books 分享）：mobi 漫畫/文字、txt(UTF-8 與非 UTF-8)、epub 漫畫、章節進度還原、列表進度標籤。
- 已複製到 NAS comic-reader（books.js/server.js/config.json/public/index.html），**待使用者重啟 8002 服務**（停止任務→等2秒→開機任務）後才生效；NAS Node 版本/ICU 對 big5 解碼未驗證。
- 未驗證：pdb（不支援）、實機 iPad 文字閱讀、NAS 上 Big5 txt。

## 2026-10-30 新需求：Books 整理 + 下載補齊（待使用者回答細節）
- 使用者要求：Books（\\192.168.14.14\Private\Books）也比照 Comic 做整理，並能下載補齊缺漏。沿用需求 1/2/6 的流程（dry-run → 執行；站點 adapter + 缺漏比對）。
- Books 現況（2026-10-30 live）：頂層 epub(空)／GawrGura(散圖+pdo)／mobi(19 夾+9 檔)／pdb(9 夾+9 檔，與 mobi 疑似同書不同格式)／txt\18／作者九把刀(epub 3+《殺手系列》)。
- mobi 漫畫夾（Kmoe 來源）缺卷偵測：魔偶馬戲團 缺第29卷(31 檔，編號1-32)；灌籃高手 26 檔、編號1-24（有重複/加編號需看）；迷宮飯 編號0-14 但17 檔；其餘連號。
- 非漫畫夾：倪匡、冰與火之歌、古文小說、大唐雙龍傳、86、柏楊、福爾摩斯、水野良、經營、金庸(40)；空夾：輕小說、連載中-Comic-一拳超人、風雲-天下畫冊。
- 待問：整理結構（按類型/作者）、pdb 與 mobi 重複處理、下載來源站點與帳號。
- 使用者回覆（2026-10-30）：想把 Comic 併進 Books（Books\comic\ 資料夾），作品夾名後加內容屬性 (zip)(jpg)(mobi)(txt)；要我再給建議。下載來源不限 Kmoe，其 Kmoe 帳號被取消無法登入，詢問其他下載途徑。
- 我的建議（待使用者決定）：①屬性標籤不烘進夾名，改由閱讀器/manifest 即時算並顯示（夾名烘標籤，內容一變就要改名，且進度 key 是路徑會失效）；若仍要烘進夾名，用腳本統一重算＋進度 key 遷移。②併入前先改 config 與進度 key 遷移；同 volume 搬移是改名、即時，但閱讀器路徑全換。③pdb 與 mobi 同書→留 mobi。④譯名表 names.json 共用。⑤下載：先做缺卷清單；來源待使用者給站名，Kmoe 可寄信詢問帳號。
- 使用者決定（2026-10-30）：重複的書只留一份，其餘**不刪除**，集中封存到 NAS \\192.168.14.14\OldData，比照 Game Log 封存（ 0 Old Game Log\<年>\...，OldData 內  0  開頭為常駐封存夾）。
- 採用方案：\\192.168.14.14\OldData\00 Old Books\<原相對路徑>\（保留原結構，搬移非刪除）＋ 同夾 manifest.csv（原路徑→封存路徑、原因、日期，可還原）。重複判定先 dry-run 給使用者看；mobi 與 pdb 同書留 mobi。尚未執行任何搬移。
- 使用者決定（2026-10-30）：Books\txt\18 **不併入整理**，維持原位，整理腳本與重複判定、分類、下載補齊一律排除該夾。待決：小說按作者或作品分夾；屬性標籤寫進夾名或閱讀器即時顯示。
- 2026-10-30 已執行：Books\GawrGura（8 檔）依使用者指示搬到 \\192.168.14.14\Private\My Doc\GawrGura（搬前後檔數皆 8，來源已不存在）。不再放 _unsorted。

## 2026-10-30 Books 整理決議彙總（以此為準）
**已決定**
1. Comic 併入 Books\comic\；小說等放 Books\novel\、lightnovel\、
onfiction\；判不出來放 _unsorted\。Comic 的來源／分類夾（0_已完結、日漫、港漫、台漫、WOW漫畫）打平，完結與否改記在清單。
2. 資料夾命名：作者-書名(檔案類型)（使用者規劃）。
3. 重複的書只留一份，其餘不刪除，搬到 \\192.168.14.14\OldData\00 Old Books\<原相對路徑>\ + manifest.csv；mobi 與 pdb 同書留 mobi；先 dry-run 給使用者確認。
4. Books\txt\18 不併入，整理／分類／下載一律排除。
5. GawrGura 已搬到 Private\My Doc\GawrGura（已執行，8 檔前後一致）。
6. 下載補齊不限 Kmoe（其帳號被取消）；來源站名待使用者提供，先做缺卷清單。
**我提議、待使用者同意（未回覆前視為預設）**
a. 分隔符固定「 - 」只切第一個（書名含 -，如《86-不存在的戰區》）；b. 無作者資料先用 佚名-書名，建 
ames.json（作品→作者／台灣譯名）；c. 多格式標籤順序固定 mobi、epub、zip、jpg、txt；d. 一書一夾（單本也是）；e. 夾內檔名 書名 第01卷.副檔名；f. 替換 SMB 非法字元 ? : * " < > | / \；g. 標籤寫進夾名時，改名腳本同步遷移閱讀進度 key；h. 閱讀器加書名搜尋。
**電子書功能狀態**：程式已複製到 NAS，**待使用者重啟 8002**；NAS 上 Big5 txt 與 iPad 實機未驗證。
## 下一步（順序）
1. 使用者重啟 8002 → 我驗證 :8002 各格式。
2. 產出唯讀報告：重複清單（mobi/pdb 及 Comic 內重複）＋缺卷清單（只看不動）。
3. 使用者確認後做 names.json 與整理計畫 dry-run → 執行搬移＋進度遷移 → 閱讀器 config 改路徑、加搜尋。
4. 缺卷清單確定後，依使用者給的站名寫下載 adapter。

## 2026-10-31 電子書上線驗證
- 重啟成功：8001／8002 皆恢復；NAS 上 mobi 漫畫、mobi 文字、epub、@books 列表、pdb 回 unsupported、路徑穿越 400 皆通過。
- **踩雷（重啟）**：DSM 任務 web-app-kill 原本兩行 pkill -f "node .../todo-app/server.js" / pkill -f "comic-reader/server.js"；DSM 用 sh -c "整段" 執行，pkill -f 的比對字串也比對到外層 shell，第一行殺掉 todo-app 的同時殺了外層 shell，第二行沒執行（8001 掛、8002 仍在）。修法：比對字串加方括號 "todo-app/[s]erver.js"、"comic-reader/[s]erver.js"，兩行並存可用。（ps.txt 查證行程為 
ode /volume1/web/comic-reader/server.js，已刪 ps.txt。）
- **踩雷（編碼）**：NAS 的 Node 是 v12（small-icu）沒有 big5／gb18030 的 TextDecoder → 非 UTF-8 txt 變亂碼。修法：gen-cjk-tables.js 在本機產生 cjk-tables.js（Big5／GBK 雙位元組對照表），books.js 改查表解碼。本機對照 40 個非 UTF-8 txt：36 一致，4 為 UTF-16 檔（BOM 分支處理，比對基準誤差）。GB18030 四位元組不支援（出現記為亂碼字元）。已複製到 NAS，**待再重啟 8002 驗證**。
- 2026-10-31 pdb 調查：75 檔全是 BOOKMTIT，第一筆記錄壓縮欄位 = 8224（0x2020），非標準 PalmDOC（1/2），也非 MOBI 標頭 → 不是我們支援的格式，內部格式尚未確認。其中 23 個有同名 mobi，52 個沒有同名 mobi（多為拆分檔，例如 大唐雙龍傳 191a–h、金庸\射鵰 55a–c；是否已被 mobi 涵蓋未驗證）。待 B1 以「書名／內容」比對 mobi，唯一的才需要轉檔或寫解析。

- 2026-10-31 B1 報告完成：runtime\B1_books_report.md（唯讀）。重點：70 個 pdb 疑為 mobi 重複、僅 5 個 pdb 唯一（文言、水野良）；缺卷：魔偶馬戲團 29、轉生成蜘蛛 15。待使用者確認後進 B3（整理計畫 dry-run）。

- 2026-10-31 pdb 內容比對完成：75 個 pdb 全部在 mobi 找到內容相同的副本（抽 12 段文字比對 12/12 或 ≥75%；含先前無同名的 文言\三國演義 → mobi\古文小說、水野良×4 → mobi\水野良 新羅德斯島戰記一）。結論：不必寫 pdb 解析器，75 個 pdb 全部列入封存。pdb 內部格式=BOOKMTIT：記錄 1..N 為未壓縮 Big5 純文字（記錄 0 為標題）。books.js 僅把 openTxt 拆出 textSections（行為不變），openPdb 已移除。
- 2026-10-31 Comic 盤點：runtime\B1_comic_report.md（185 個作品條目）。跨位置同名：IBITSU(根 zip31 vs 0_已完結 dir52)、魁男塾(0_已完結 zip vs 日漫 dir34)、火鳳燎原(根 vs 台漫)、火影忍者(根 zip51 vs 日漫 dir62)、天子傳奇1(港漫 兩版)、One Piece(根 兩夾)。同夾混有「話」與「卷／集」共 17 部（東京食尸鬼、黑子的籃球、火鳳燎原、進擊的巨人、死神、獵人、美食的俘虜、魔笛MAGI、七原罪等）。

- 2026-10-31 使用者決議：(1)同作品『話』資料夾與『卷／集』zip 並存 → 保留兩者只標記；(2)跨位置重複作品（IBITSU／魁男塾／火鳳燎原／火影忍者…）→ 留較完整的一份，另一份封存 OldData，每部在 dry-run 列理由。B3 dry-run 第一份：runtime\B3_dryrun_pdb.md（75 pdb，未執行）。

- 2026-10-31 B3 dry-run 第二份：runtime\B3_dryrun_comic_dups.md（Comic 6 組跨位置重複，未執行；待決火影忍者重疊卷規則）。

- 2026-10-31 已執行：75 個 pdb 封存到 \\192.168.14.14\OldData\00 Old Books\pdb\...（逐檔位元組比對後才刪原檔，manifest.csv 同夾）。Books\pdb 剩 3 個 epub（轉生成蜘蛛 1-13／14／15-16 合集）與空資料夾。更正：轉生成蜘蛛『缺 15』為誤報——15-16 在 epub 合集內，與 mobi 論壇夾 13–16 重疊。決議：火影忍者重疊卷留資料夾。

- 2026-10-31 已執行 Comic 跨位置重複封存（B3_dryrun_comic_dups.md 前 5 組；天子傳奇1 兩版皆留）：IBITSU(31 zip)、日漫\魁!男塾(6708 檔)、[海賊王]Vol_01、火鳳燎原 zip 1–39、火影忍者 zip 1–40+51 → OldData\00 Old Books\comic\（manifest.csv 84 行）。過程失誤：腳本變數 $d 覆蓋 $D 致 23GB 先誤放到 comic\web\，已重新複製到正確位置、逐項檔案數／位元組驗證後清除誤放副本。教訓：PowerShell 變數不分大小寫，目的地變數勿與迴圈變數同名；大量搬移先小量驗證目的地再刪來源。

- 2026-10-31 B3 dry-run 第三份：runtime\B3_dryrun_books.md（Books 41 個搬移項目：comic 277／lightnovel 251／novel 84／nonfiction 13 檔；依來源資料夾分類，未執行）。待使用者確認後執行並遷移 progress.json 的 @books 路徑。

- 2026-10-31 B5 Books 整理已執行：41 個項目搬移（同一 share 內 rename，無刪檔），總檔數 625 前後相符（comic 277／lightnovel 251／novel 84／nonfiction 13）；對照表 runtime\B5_books_move_map.json；空的 epub／mobi／pdb 夾已移除，txt\18 未動。progress.json 無 @books 鍵，免遷移。閱讀器實測 @books 新結構與藍血人開啟正常（不需重啟服務）。待辦：Comic 本體（185 條目）併入 Books\comic 的命名／攤平計畫（B3 之後），缺卷下載（B7）待提供來源網站。

- 2026-11-01 B3 dry-run 第四份：runtime\B3_dryrun_comic_merge.md（Comic 198 項併入 Books\comic，攤平分類夾，未執行）。

## 2026-11-01 Comic merged into Books\comic (executed)
- 198 renames done, file count 477431+277=477708 matches; map: B5_comic_move_map.json; Z:\Comic holds only empty category dirs (not deleted).
- progress.json backed up (.bak-1101); key migrated to '201�Ǫ����ˤp�j(zip)/��1�^.zip' (root-relative), One Piece orphan removed.
- NAS config.json root=/volume1/Private/Books/comic (backup .bak-1101); local 18002 test of ls/pages/img passed; takes effect after user restarts the comic-reader DSM task.

## 2026-11-03 B6 search
- server.js: in-memory index (dirs/zip/mobi/epub/txt names, image folders are leaf units, txt\18 and duplicate @books/comic skipped), /api/search?q=&refresh=1; index.html: search box on home, route #/s/<q>.
- Local test (SMB) index took ~160s, queries 6-10ms; NAS copies deployed (backups *.bak-b6); needs user restart of comic-reader task.

## 2026-11-03 重複項目整併（A1–A6、B1–B16）已執行
決定與結果（全部 copy→驗證檔數/位元組→才移除來源，無刪除；封存在 OldData\00 Old Books\comic\，manifest.csv 已追加）：
- A1 一拳超人(mobi) 封存；A6 魔偶馬戲團(epub+mobi) 封存（保留 zip）
- A3 → `岸本齊史-火影忍者(zip)`：72 個 zip（41–50 沿用，其餘 62 集由 jpg 打包並逐檔比對），jpg 舊夾封存
- A4 → `火鳳燎原(png+jpg)`：png Cover+Vol1–49（.!ut 殘檔 2505 個 3.5GB 已封存）+ jpg 的 Vol50–52 與 420–448 話（共 10562 檔）；舊 jpg 夾封存。注意 Vol50–52 為 jpg（約100張/卷）與前 49 卷 png（約200張/卷）畫質不同。
- A5 → `神劍闖江湖(zip)`（30 個 zip；補做 Kenshin_01/02；Kenshin_03.zip 比資料夾多 067.jpg，zip 為超集）；jpg 資料夾與 `(mobi)` 封存
- B1–8 `天子傳奇(jpg)` 改名 `天子傳奇-合集版(jpg)`
- B11 灌籃高手全國大賽篇(rar) 封存；B12–13 神兵玄奇Ⅰ、Ⅱ 封存
- B16 改名 `銀之匙(Silver Spoon)(13卷版)` / `銀之匙(Silver Spoon)(110話版)`
- A2、B9、B10、B14–15 兩份保留不動
- progress.json 只剩 201室 一筆，不受影響。搜尋索引需 `?refresh=1` 或重啟服務才會更新。

### 2026-11-03 追加：火鳳(jpg+png) 併入
- `火鳳(jpg+png)`（png Vol1–49 + jpg Vol50–62）比對後併入 `火鳳燎原(png+jpg)`：補 Vol 53–62，並把 Vol1–49 每卷缺的 `_001.png` 共 49 張補回（其餘同名檔大小全部相同）。舊夾封存於 OldData\00 Old Books\comic\火鳳(jpg+png)。
- 最終 `火鳳燎原(png+jpg)`：Vol 1–62 + Cover + 420–448 話（11627 檔）。搜尋索引需重啟或 refresh 才更新。

### 2026-11-04 追加：2017高清漫畫系列 .!ut 封存
- 109 個 `.!ut` 殘檔（17.7GB，皆有同大小完整 pdf；逐位元組比對 pdf 無空白區塊）逐檔 copy→大小驗證→移除，封存於 OldData\00 Old Books\comic\2017高清漫畫系列(!ut+pdf)\…；資料夾改名 `2017高清漫畫系列(pdf)`。manifest.csv 已追加。

## 2026-11-06 補齊漫畫（JComicDownloader＋manhuagui）現況
- JComicDownloader 已修好 manhuaren.com 支援（ParseManhuaren）；細節、踩雷、建置/執行見 runtime/JComicDownloader_manhuaren_fix.md。
- 偏好與來源：agent/PREFERENCES_AND_SOURCES.md（補齊與重複留存優先順序皆為 ① 繁體中文 ② 單行本；來源 tw.manhuagui 優先、manhuaren/dm5 備援；重複內容搬 OldData\00 Old Books，不刪除）。
- 火影忍者：72/72 卷齊全、zip 皆可開。風雲：549–675 補齊（127 zip，在 風雲(iso+rar)\510~）；115–121 站上缺。
- 海賊王：單話 368–1197 共 830 zip（manhuaren 825 + manhuagui 5：741/1120/1150/1176/1181）；單行本 53–113 卷 61 zip（manhuagui，7z t 全通過，3.14GB）；既有 01–52 卷為小良HMM版資料夾。
- manhuagui 下載腳本：work-script\comic\mhg\mhg.js（node mhg.js <章節id> <輸出夾>）。
- 待辦（已登記 TODO.md [娛樂]）：重複單話封存（先對照表→dry-run→確認→搬 OldData）、新卷繁簡抽查、Kindle 4 遠端閱讀設計、風雲 mobi 98 檔驗證與 115–121 缺章。
- 更正（2026-11-06）：上面「已登記 TODO.md [娛樂]」不對——root TODO.md 已停用，待辦改記在 `items/`：todo-onepiece-dup-chapters-archive、todo-onepiece-new-volumes-language-check、todo-kindle4-remote-reading、todo-fengyun-mobi-and-missing-chapters。

## 2026-11-06 A/B/C 待辦完成
- A 海賊王重複單話封存：368–1155（788 zip）已搬 OldData\00 Old Books\comic\One Piece(jpg+png)\單話\，manifest 見 runtime/manifest_onepiece_dup_archive_2026-11-06.tsv；單話保留 1156–1197。第 113 卷＝1145–1155 話（對照表 runtime/onepiece_volume_chapter_map.json）。
- B 新卷繁簡：看漫畫卷、小良HMM卷、單話皆繁體字，依「單行本優先」留卷。
- C 風雲：mobi 98 檔結構驗證通過；115–121 話不缺（繁中 ISO 第一部全）。
- 事故：UNC 路徑被 Join-Path 吃成單斜線，檔案先落本機 C:\192.168.14.14\（空樹留著，系統保護路徑刪不掉），已重搬 NAS 並驗證。
- 剩下的待辦：items/todo-kindle4-remote-reading.md。

## 2026-11-06 D（Kindle 4）原型
- 新增 `work-script/comic/web/kindle.js`＋server.js 轉接（備份 server.js.bak-kindle），已複製到 NAS `web\comic-reader\`，服務尚未重啟。
- 重啟後開 `http://192.168.14.14:8002/k/diag` 看 NAS 有無轉檔工具；詳見 `items/todo-kindle4-remote-reading.md`。
