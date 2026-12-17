# RESUME — 最權威進度／下一步

> **這份是進度的唯一權威**。與其他檔案衝突時以本頁為準。
> 每個 session 結束前必須更新。

**最後更新**：2026-12-08 22:15 ｜ 第二批 C1～C4 已套用並比對完成，剩新來信驗證；現況見最下方「進度（2026-12-08）」

---

## 現在的狀態

2026-12-01：已用 Chrome 唯讀盤點（帳號 rumi0118@gmail.com，62 條篩選器，0 封鎖地址），結果見 `AUDIT_20261201.md`（F1–F12，皆待使用者定 disposition）。**沒有任何變更套用到 Gmail。** 尚未備份匯出 XML。

2026-12-01 後續：使用者提出三項關注（收件匣乾淨、保留 00.unread 閱讀流程並擋廣告、重整篩選器）；已唯讀檢視收件匣與 00.unread（見 AUDIT 新章節）。待查：00.unread 標籤移除機制、「上限」確切含意。

2026-12-01 23:43：已匯出篩選器 XML 備份 `runtime/backups/mailFilters_20261201_2343_before-any-change.xml`（62 entries，與 62 條一致）。尚未改動 Gmail。使用者裁示見 AGENT.md §1.5。

2026-12-01：使用者確認 00.unread 是手動移除、「上限」是單條字數上限；XML 實測 5 條 from 超過 ~1000 字（見 AGENT.md §1.5）。待辦：提出重整方案給使用者確認。

2026-12-01：/initiative 審核方案並取得使用者裁示（見 PROJECT.md）。關鍵發現：標為已讀是否阻止 00.unread **未驗證**；收件匣髒是因寄件地址覆蓋不到（Instagram 例）。

## 下一步

已拆成 `../items/todo-*.md` 六個 item（一件一檔；細節以 item 為準，以下 A–F 是對照）：
collect-ad-sender-addresses(A)、mixed-senders-distinguish(B)、restructure-split-and-unify(C)、verify-markread-vs-00unread(D)、f1-f12-dispositions(E)、apply-rules-to-existing-inbox（C 確認後）。

A. 蒐集收件匣各廣告寄件者的**實際寄件地址**（Instagram、Meta、OneDrive、ELTA.TV、萬家福/樂家康、CGTrader、Feedly、Notifications2 等）。
B. 混合寄件者（Anthropic、Microsoft）：蒐集區分重要/行銷的方式，暫不建規則。
C. 列變更清單（拆條、統一 11.新聞 已讀、新擋規則、套用舊信）給使用者確認；套用前先匯出 XML。
D. 建第一條擋廣告規則後，用真實來信驗證是否仍被貼 00.unread。

E. 使用者對 `AUDIT_20261201.md` 的 F1–F12 逐條決定 fix / accept / defer（尚未問）。
F. 每次改動前重新匯出 XML（使用者裁示）。

## 進度（2026-12-02）
F1–F12 使用者裁決已齊（items/todo-f1-f12-dispositions.md）；廣告寄件者地址已蒐集（items/todo-collect-ad-sender-addresses.md），標籤歸屬待問；Gmail 尚未改動。下一步：標籤歸屬 ASK → 列「改前→改後」清單（U9）→ 匯出 XML → 逐條改。

## 進度（2026-12-02 更新）
變更清單 `items/todo-change-plan-before-after.md` 已完成且 simply-1 yes；等使用者點頭（U9）。點頭後：匯出 XML（U1）→ Gmail 介面逐條改（U10）→ 套用舊信（U5）→ 驗證已讀 vs 00.unread。未判定：明日方舟、paypal@e.paypal.com、#23 補永不移至垃圾郵件的效果、F12 拆條／U6。Gmail 尚未改動。

## 進度（2026-12-02 最新）
使用者回「照這份做」（U9 點頭），隨即說「先停下 等之後我叫你繼續做再繼續」（原話見 requirements-raw.md）。Gmail 仍完全未改動（只開了 #settings/filters 頁）。基準 XML 備份仍等於現況。使用者叫繼續後才動；連 Chrome 的偵錯橫條會推動畫面，造成使用者的操作出錯（使用者原話見 requirements-raw.md），要先處理這點。

## 進度（2026-12-02 夜，連線受阻）
使用者說「現在可以處理了」後，Gmail 仍完全未改動（基準 XML 仍等於現況）。連不上 Gmail：
- Claude in Chrome：`list_connected_browsers` 為空；`Get-Process chrome` 為 0（Chrome 沒在執行）。
- 內建瀏覽器：開 Gmail 設定頁只到未登入頁／Google 登入頁；使用者明說「我不要用你的內建瀏覽器登入Google／我覺得危險」→ **內建瀏覽器不得再用於 Gmail／登入**，已關閉該分頁與面板。
- 上次成功的是使用者的 Chrome（PROCESS_LOG：「Chrome 重試後連上」，Gmail 已登入）；橫條問題見上節與記憶 chrome-debug-banner。
**下一步**：改前先匯出 XML（U1），做 A1→B12；11.新聞 #35 #38 #55 需讀信內容後再問使用者（「確認內容再問我」）。

## 更正（2026-12-02 23:47，與 GF2 session 討論後）
- 本節原先寫的「排程器暫停、沒有遊戲在跑」是錯的：game-scheduler log 新的在最上面，我用 `-Tail` 讀到當天最舊的紀錄；實際 23:44:33 有觸發 Ankulua。
- 橫條影響（GF2 回覆，未由本 session 重驗）：12-02 08:47 GF2 截圖有橫條、內容下移約 56px，時間落在本 session 的 claude-in-chrome 呼叫期間；下移是否為比對失敗原因未驗證。GF2／Nikke／PokeCard 都經 Chrome Remote Desktop。
- 事實：自建鎖檔擋不住排程（孤兒鎖會被清掉，`game-scheduler.ps1:193-195`）。
- 相關待辦（別的專案，未動）：`game-automation/game-scheduler/items/todo-claude-in-chrome-banner-during-game-runs-1202.md`。

## 裁示（2026-12-02 23:55）：在本機挑空檔做
使用者選的選項說明：「照原方式在這台改，等所有腳本都停。手動單跑或中途啟動的腳本仍可能被橫條影響。」（原文見 requirements-raw.md）

2026-12-02 simply-1 `no`（本檔夜間各節與變更清單「執行前對照」的無出處限制：時段、其他 session 回覆關卡、一口氣做完、存檔失敗停止）→ 同日已刪除或改為事實附註。

## 進度（2026-12-03）：變更清單已套用
（上面「下一步」各節是歷史紀錄，以本節為準。）

- 備份：改前 `backups/mailFilters_20261203_0007_before-exec.xml`（62 條）、改後 `backups/mailFilters_20261203_0022_after-exec.xml`（62 條：刪 1、增 1）。
- 逐條比對改前改後：29 條未變、33 條有差異（含刪除的 #3）、新增 1 條；差異都在變更清單內。
- 已套用：A1（套用舊信 43 串）、A2、A3（套用舊信）、B1–B11、B12（#23 除外）。
- A1 少放 `service@eltaott.tv`：同一地址也寄開通收視、停止續約、會員驗證信（U4 混合寄件者先不動）。系統信主旨帶「系統信件請勿回覆」，可否用來區分未驗證。
- B 類搬移的地址沒有回頭套用舊信（只有 A1–A3 套了舊信）。
- A2 勾「套用舊信」時，#29 整條的動作套到它所有符合的舊信。

**未做**
- ~~#23（`is:unread`→00.unread）的「永不移至垃圾郵件」~~：使用者裁示「不加，維持原樣」（2026-12-03，requirements-raw.md）。Gmail 編輯時對 `is:` 條件有警告「永遠無法在您收到的郵件中找到相符的結果」。
- 11.新聞 #35 #38 #55 是否統一標已讀：讀信內容後再問（「確認內容再問我」）。
- 標已讀是否阻止貼 00.unread：等實際新信驗證。

**給使用者看的重疊（照清單未改）**：#38 `paypal@mail.paypal.com` 同時符合 #13 `*paypal.com`；#29 `*@plus.google.com` 與 #40 `*google.com` 重疊；`service@pinkoi.com` 移到 #31 後不再自動標已讀。

## 進度（2026-12-08）：第二批已核准「整批改」，套用中
- 改前備份：runtime/backups/mailFilters_20261208_1522_before-batch2.xml（62 條）。
- C1、C2、C3 完成並在清單確認過（共 64 條）。
- C4 完成（22:08 重新載入清單確認：64 條；該條為 `is:unread -from:{…}` 共 50 個寄件者／網域，動作仍只有套用 00.unread）。
- 改後備份：runtime/backups/mailFilters_20261208_2212_after-batch2.xml（64 條）。與改前比對：移除 4 條、新增 6 條，全部屬 C1～C4；寄件地址前後都是 530 個、無增減；C4 條件與核准字串逐字相同（1151 字元，Gmail 接受）。
- **剩**：用新來信確認廣告不再帶 00.unread、混合型寄件者仍有。
- C4 成功作法：編輯該條 → `form_input` 填「包含字詞」→ 點欄位、按 End、空白、Backspace →「繼續」→ `is:` 警告按「確定」→ 網址列帶完整字串 →「更新篩選器」→ 重新載入清單驗證。用 JavaScript 設值兩次都沒存進去（有無 focus() 皆然），Gmail 仍顯示「已更新篩選器」。
- 作法：先載入 #settings/filters 約 18 秒再進 #create-filter 網址，否則「建立篩選器」連結不回應。
- 開 Chrome 的時機：Ankulua 結束後排程可能約 20 秒後再啟動 PokeCard（12-08 16:50 Chrome 就開在 PokeCard 啟動前一刻）；等 40 秒再確認無鎖、無 java 才開。

- 使用者裁示：只把確定是廣告的標已讀；00.unread 排除廣告寄件者（原文見 requirements-raw 2026-12-08）。
- 清單 C1～C4 在 items/todo-change-plan-before-after.md「2026-12-08 第二批」。
- 套用順序：匯出 XML → C1～C3 → C4 → 用新來信確認廣告不再帶 00.unread。
- 使用者已裁示「整批改」（2026-12-08）。字串在 runtime/apply-batch2-strings.md。NIKKE 14:27 前已回報結束；14:28 LockHolder 持鎖中，已請 Ankulua-gf session 放鎖後回訊，收到後查鎖與 java 再套用。
- 12-08 傍晚前 NIKKE session 在本機實跑，期間不開 Chrome；套用時每個排程空檔改一條、改完關 Chrome。
- 已驗：Gmail 接受 1151 字元的條件；cmoney／sogo／mgplay 網域寫法用搜尋確認搜得到。待驗：新來信是否照預期貼標籤。
- 判讀明細：todo-restructure-split-and-unify；混合寄件者：todo-mixed-senders-distinguish。
- 另一件待點頭（不自行改）：`~/.claude/CLAUDE.md` 加「打 /initiative 時一律 Read commands/initiative.md」。

## 進度（2026-12-09 16:55）第三批：收件匣舊信
使用者回報收件匣沒清理。16:51 讀取：61 封已讀舊信，寄件者皆無篩選器（原因＝無篩選器，非 C1～C4 失效）。已 ASK 並獲裁示（見 items/todo-change-plan-before-after.md「第三批」）。下一步：空檔開 Chrome → 匯出 XML（U1）→ 建 4 組篩選器＋C4 排除名單加愛爾達促銷／OneDrive → 驗證收件匣。

### 2026-12-09 17:08 第三批進度
- 17:02 匯出前備份 `runtime/backups/mailFilters_20261209_1702_before-batch3.xml`（64 條，與 12-08 after 備份逐條比對無差異）。
- 17:07 建了第 1 組之 (a)：`from:service@eltaott.tv subject:系統信件` → 03.帳號通知＋略過收件匣＋套用到 4 封舊信（Gmail 無報錯；尚未用重新載入驗證篩選器數＝65、4 封是否已離開收件匣）。
- 快速建法：網址 `#create-filter/from=<寄件者>&subject=<字>` 直接開對話框 → 點「建立篩選器」→ 勾「略過收件匣」「套用標籤」「套用到相符對話」→ 標籤下拉用 JS 點 `[role=menuitem]` 文字 → 建立篩選器。單條約 1 分鐘。
- 剩：愛爾達促銷、Anthropic、OneDrive、其餘單封、C4 排除名單。
- 17:18 建了 (b)：`from:service@eltaott.tv -subject:系統信件`（14 封）→ 11.新聞＋標已讀＋略過收件匣＋套用舊信（Gmail 無報錯，未驗證）。(a)(b) 皆待下次載入篩選器清單驗證（預期 66 條）。每次 Chrome 冷啟動載入約 1 分半，一個空檔只夠建 1 條。
- 17:28 建了 (c)：`from:{mail.anthropic.com email.anthropic.com}`（16 封）→ 03.帳號通知/數位生活＋略過收件匣（不標已讀）＋套用舊信（未驗證）。17:22 那次嘗試因設定視窗畫面換掉、連點落到列表而未建成，之後改為每步截圖確認。剩：OneDrive、單封 17 個、C4 排除名單；(a)(b)(c) 待重新載入驗證（預期 67 條）。
- 17:33 建了 (d)：`from:photos@onedrive.com`（7 封）→ 11.新聞＋標已讀＋略過收件匣＋套用舊信（未驗證）。剩：單封 17 個、C4 排除名單（加愛爾達促銷、photos@onedrive.com）；(a)–(d) 待重新載入驗證（預期 68 條）。
- 17:38 驗證結果（重新載入篩選器清單）：共 65 條，只有 (a) 愛爾達系統信存在；(b) 愛爾達促銷、(c) Anthropic、(d) OneDrive **沒有建成**（收件匣仍 57 封）。先前「建立後畫面回到列表」不是建立成功的證據；按下 (785,455) 後的畫面其實是搜尋結果。更正前面三筆 17:18/17:28/17:33 的「已建」紀錄。下次：按下後必須立刻截圖確認是否有「已建立篩選器」提示，並以篩選器清單筆數為準。
- 17:43 重做 (b) 愛爾達促銷：按建立後等了 8 秒，網址變成 `...&query=from:(service@eltaott.tv)+-subject:系統信件`（與 (a) 建成時相同的結果），疑似前三次是按完 2 秒就關 Chrome、請求沒送出。仍待下次載入篩選器清單驗證（預期 66 條）。每次建立後須等 ≥8 秒再關 Chrome。
- 17:48 驗證（重新載入篩選器清單）：66 條，(a) 愛爾達系統信、(b) 愛爾達促銷（略過收件匣、標示為讀取、11.新聞）都存在。確認前三次失敗原因＝按建立後太早關 Chrome；規則：按建立後等 ≥8 秒再關。剩：(c) Anthropic、(d) OneDrive 重做，單封 17 個，C4 排除名單。收件匣舊信是否已被套用尚未檢查。
- 17:53 重做 (c) Anthropic：`from:{mail.anthropic.com email.anthropic.com}` → 03.帳號通知/數位生活＋略過收件匣＋套用舊信（16 封）。按建立後 10 秒截圖左下角出現「已建立篩選器／復原」提示。待下次清單驗證（預期 67 條）。剩：(d) OneDrive、單封 17 個、C4 排除名單。
- 17:58 重做 (d) OneDrive：`from:photos@onedrive.com` → 11.新聞＋標已讀＋略過收件匣＋套用舊信（7 封）。按建立後 10 秒截圖左下角出現「已建立篩選器」提示。待清單驗證（預期 68 條）。剩：單封 17 個（先讀內容）、C4 排除名單。
- 18:02 重載收件匣驗證：只剩 20 封（全已讀），ELTA／Anthropic／OneDrive 舊信已離開收件匣 → (a)(b)(c)(d) 的舊信套用有效（間接證據；篩選器清單條數 68 尚未直接數）。剩下 20 封＝單封寄件者：uni-prosperity、meta×2、wechat、Safe@cht、microsoft、patreon、beanfun、openai、cwa、decathlon、ecpay、line、uxb2b、xsolla×2(mailer/…)、crahealth×2。內容摘要已讀（驗證碼／登入通知／條款更新／發票／註冊確認／醫院預約），patreon「本月熱門文章」屬推播。下一步：單封逐條建 03.帳號通知＋略過收件匣；C4 排除名單；清單條數驗證。
- 18:08 建單封合併篩選器（一條）：`from:{17 個寄件者 uni-prosperity/meta/wechat/Safe@cht/microsoft/patreon/beanfun/openai/cwa/decathlon/ecpay/line/uxb2b/xsolla/crahealth/cc.yahoo/supabase}` → 03.帳號通知＋略過收件匣＋套用舊信（25 封）。按建立後 10 秒左下角出現「已建立篩選器」提示。待清單驗證（預期 69 條）與收件匣重載驗證。合併成一條是因每個空檔只夠做一條。剩：C4 排除名單加愛爾達促銷／photos@onedrive.com、清單條數驗證、匯出 XML。
- 18:12 清單驗證：篩選器共 69 條，(a)(b)(c)(d) 與合併單封篩選器五條都在清單中（Anthropic／OneDrive／單封為 skip inbox＋對應標籤，OneDrive 另含標已讀）。收件匣重載 0 列（空；Gmail 已載入 30 秒後讀取）。剩：C4 `00.unread` 排除名單加 `service@eltaott.tv`（促銷）與 `photos@onedrive.com`（需整段空檔做編輯）、匯出 XML 備份、新信驗證（MOMO 等）。
- 18:17 嘗試編輯 C4（00.unread 排除名單）：空檔只剩約 2 分鐘，載入篩選器清單就用掉 1 分多（清單表格約 60 秒才渲染），來不及完成編輯 → 中止，未改任何篩選器（C4 仍為 66 條時的內容）。教訓：編輯 C4 需要 ≥4 分鐘的空檔；gap2.sh 若回報空檔太短就先關 Chrome 等下一個。C4 編輯鈕在清單中以 JS 取得座標為 CSS px（1762,527），螢幕截圖座標系為 1568 寬，點擊前要換算或用 find 取 ref。
- 18:22 第二次嘗試編輯 C4：這次進到編輯畫面（清單 40 秒後以 JS 派發 mousedown/mouseup/click 點「編輯」成功開啟對話框；空檔約 2 分 20 秒，剛好夠進到「確認建立篩選器」）。但輸入框讀回的值尾端沒有新增的 `service@eltaott.tv photos@onedrive.com`（click 包含字詞欄位→End→Left→type 之後讀回仍是舊結尾）。我在確認對話框按「取消」，**未更新任何篩選器**（C4 未變）。下次：點欄位後先截圖確認游標在欄位內，type 後立刻 zoom 檢查文字有進去再按繼續；結尾 `}` 前插入較易出錯，可改為 End 之後 BackSpace 刪掉 `}` 再打 ` service@eltaott.tv photos@onedrive.com}`。
- 18:27 第三次嘗試編輯 C4：找到原因——放大看到文字打進了「主旨」欄（標籤「主旨」在 y≈150–200 的放大區），不是「包含字詞」欄。編輯對話框的欄位位置會隨版面不同而偏移，(600,171) 不是包含字詞欄；第二次（18:22）也是同樣原因，所以讀回的 is:unread 欄位沒變。未按繼續／更新，**C4 未改**。下次：開啟編輯對話框後先全螢幕截圖，依畫面上「包含字詞」標籤位置點欄位，輸入前確認，再 zoom 驗證。完整一輪（清單 40s＋編輯）約 100 秒，空檔 ≥2 分鐘可完成。
- 18:33 第四次編輯 C4：用 JS `input.focus()`+`setSelectionRange` 取代座標點擊後，文字正確進入「包含字詞」欄（截圖確認），網址 has= 也帶出 `service@eltaott.tv photos@onedrive.com`。繼續→確認建立篩選器→確定 後畫面停在搜尋結果列表，**沒有出現動作面板、也沒按「更新篩選器」**，因空檔已到（18:33:30）而關閉 Chrome。**C4 仍未更新**（待下次清單驗證確認）。下次：確定之後要再點搜尋框右側的篩選圖示→繼續（或等動作面板出現），再按「更新篩選器」；從清單開編輯到更新需約 2.5 分鐘。
- 18:38 第五次編輯 C4：文字再次正確（has= 帶出 service@eltaott.tv photos@onedrive.com），但「確定」後畫面回到搜尋結果（網址仍是 #create-filter/has=...），沒有動作面板。再點搜尋框右側篩選圖示(830,24)會開出同一組欄位對話框，右下「建立篩選器」連結在約(738,306)。18:38:18 才看到，空檔已盡，未點，18:38:32 關閉 Chrome。**C4 仍未更新**。下次：確定→篩選圖示→(738,306)建立篩選器→動作面板→確認動作仍為「略過收件匣以外」原設定→按「更新篩選器」（注意若變成「建立篩選器」按鈕，代表走成新增而非更新，要先停下查清單避免重複）。開編輯到此約需 2 分鐘，須在空檔開始後立刻動作。
- 22:08 第六次編輯 C4：清單→編輯→JS focus 打字→繼續→確定 後，網址變 `#search/...`（不是 #create-filter），點(738,307)/(830,24)都沒進動作面板，反而一次點擊開啟了一封台北富邦廣告信（service@mhu.taipeifubon.com.tw，原為未讀，因此被標已讀；信件未動其他）。對照 RESUME:85 的成功作法：要用 `form_input` 填「包含字詞」＋點欄位 End/空白/Backspace，而非只靠 JS focus；JS 方式 Gmail 內部狀態沒更新所以「確定」後落入搜尋。**C4 仍未更新**。22:08:11 關閉 Chrome。下次改用 form_input（find 取 ref）完整填入整串（結尾含新增兩個寄件者）→點欄位 End 空白 Backspace→繼續→確定→應見「更新篩選器」。**盲點修正：「確定」後若網址是 #search 就停手，不要亂點。**
- 22:12 第七次編輯 C4：改用 form_input 填整串＋End/空白/Backspace＋繼續，結果「確認建立篩選器」框出現，但網址 has= 仍是舊字串（沒有 eltaott/onedrive）→ form_input 在這個欄位沒讓 Gmail 吃到新值；反而第4/5次的「JS focus+setSelectionRange+鍵盤打字」網址有帶新字串。未按確定，22:12:49 關 Chrome，**C4 仍未更新**。下次：用第4次的方法（JS focus→BackSpace→type），按確定後**不要馬上判斷，等 ≥15 秒**（搜尋結果載入）再截圖，找動作面板/「更新篩選器」；前幾次都只等 2–4 秒就下結論。
- 22:17 第八次編輯 C4：第4次方法（JS focus→BackSpace→type→繼續→確定）後等 18 秒，畫面是搜尋結果列表（4 封），仍無動作面板；網址仍為 #create-filter/has=…（Tab Context 顯示的 URL 可能落後）。22:17:48 才截圖，空檔已盡，22:18:03 關 Chrome，**C4 仍未更新**。結論：「確定」後等待不會自動出現動作面板；唯一沒走完的路徑是：確定 → 點篩選圖示(830,24) → 點對話框「建立篩選器」連結(738,306) → 動作面板 →「更新篩選器」（第6次因誤點信件改成 #search 而中斷，這一步其實沒驗證過）。下次直接走這條，確定後等 4 秒即可，不要再多等。
- 22:23 第九次編輯 C4：JS 打字法→繼續→確定→點篩選圖示→(738,306)建立篩選器 → 又跳回同一個「確認建立篩選器」框（循環，沒到動作面板），22:23:10 關 Chrome，**C4 仍未更新**。JS 打字法已試 4 次（第4/5/8/9）皆無動作面板，棄用。回頭看 12-08 成功作法（RESUME:85）是 `form_input` 整串填入＋End/空白/Backspace＋繼續＋確定→更新篩選器；第7次用 form_input 但在確認框就停手、沒按確定，所以這條路沒有被否定。下次：batch1 導覽→JS 點編輯→find 包含字詞 ref；batch2 form_input 整串(含新增兩寄件者)→點欄位 End 空白 Backspace→繼續(find ref)→確定(961,429)→等3秒→find「更新篩選器」→點。整個流程不截圖省時間。
- 22:28 第十次：C4 更新成功。作法=form_input 整串（含 service@eltaott.tv photos@onedrive.com）→點欄位 End/空白/Backspace→繼續→確定（第一次確定後仍停在確認框，**再按一次確定**才出現動作面板）→更新篩選器。重新載入列表驗證：69 條、C4 同時含 eltaott 與 onedrive。Chrome 22:28:50 前已關。待辦：改後匯出 XML 比對備份、更新 item 狀態、等新信驗證。
