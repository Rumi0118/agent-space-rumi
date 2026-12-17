# Balalink() 使用的 Chrome 沒有登入 Level Infinite Pass／Blablalink（使用者 2026-10-11 觀察）

優先級：**高**（2026-10-26 使用者指定：對應的新函式已建好、尚未收尾）；函式：`BalalinkLoginNew`

**優先度**：高（2026-10-26 使用者裁示：新函式已建、尚未收尾）

**狀態**：由 BalalinkLoginNew 觀察期承接（11-26～11-30 log 均為已登入分支、貼文迴圈 visited 5～8；11-29 晚場 visited 6 liked 5）；2026-11-30 /game-fix --all 不另處理，晉升時一併結案
**發現日期**：2026-10-11（使用者在 23:48、23:54 親眼看到並貼了兩張螢幕截圖，說「這邊沒有登入，點了都是白費的」）
**關係**：與 [[todo-balalinkpostclick-f15-fix-triggered-still-failing-f17]]（F17）、[[done-1778550144057-context-mismatch]] 出現在同一個 `Balalink()` 流程，**各自分開記錄，沒有證據證明其中任何一個是另一個的原因**。

## 事實（使用者截圖 ↔ log ↔ 自動失敗截圖，三者對時）

| 時間（2026-10-11） | 來源 | 看到什麼 |
|---|---|---|
| 23:47:48 | 主 log | `Balalink_take mouthly`（第二次 `ChromeOpen("levelinfinite")`） |
| 23:48 | 使用者截圖 1 | `pass.levelinfinite.com/rewards` 被「Account will be created automatically for new emails. / Email address / Get code / Register / Log in」登入對話框蓋住 |
| 23:48:28、23:48:53 | 主 log | `Failed: 1777976182280.png`、`Failed: 1777975767541.png`（`Nikke.py:1241`、`:1243`） |
| 23:48:28 | 自動失敗截圖 `0AutoLog\Detail\234828_1777976182280.p.png` | 與使用者截圖 1 同一個登入對話框（我打開比對過） |
| 23:54 | 使用者截圖 2 | `blablalink.com/post/detail?post_uuid=3459674140833901576`，貼文頁被「登入」對話框（電郵地址／密碼／登入／第三方登入）蓋住 |
| 23:54:00～23:55:14 | 主 log | `BalalinkPostClick_URL` 同一個 `post_uuid=3459674140833901576`（visited 3 不動，同一篇出現 7 次） |

- 同一台 Chrome 的其他取樣日：NAS `Record\Detail\000949_1777976182280.p.png`（工作列時間 2026/10/5 00:09）與 `140434_1777976182280.p.png`（2026/10/1 14:04）**也是同一個登入對話框**。所以至少 10-01、10-05、10-11 三個取樣日看到的畫面一樣；**不能由此推論「之前從沒登入過」或「是哪天開始登出」**。
- NAS `Record\Detail` 裡 `*_1777976182280.p.png`（月獎勵步驟失敗截圖）10-01～10-10 每天都有（依檔案修改日：10-01 2、10-02 2、10-03 1、10-04 1、10-05 2、10-06 3、10-07 1、10-08 2、10-09 1、10-10 2 張）；**我只打開過 10-01、10-05 的兩張**，其餘日期沒看畫面內容，不能說也是登入對話框。
- NAS／本機 log 10-01～10-10：`1777975767541.png`／`1777976182280.png`／`1778550144057.png` 三張圖的 `Failed:` 每天 4 或 8 筆（10-10：`1777975767541`×2、`1777976182280`×2、`1778550144057`×4＝2 輪 ×4）；10-11 這輪：這四筆都出現（23:48:28、23:48:53、23:50:03、23:59:38）。
- `Nikke.py:1257-1258` 的 `pic_click("1780019536919.png")`（圖是「簽到」按鈕）命中才會印 `check levelinfinite login`；10-01～10-11 的 log 該字串 0 筆。**未解讀這個 0 的意思**（可能是按鈕沒出現，也可能是別的原因）。
- 時間成本（只量 10-11 這輪）：`Balalink_take daily` 23:47:07 → 最後一筆 `Failed: 1778550144057.png` 23:59:38，約 12.5 分鐘。

## 2026-10-12 追加（事實，game-log-review）

- 10-12 早上那輪（04:08:08～06:10:57）`Balalink_take daily` 06:01:02、`take mouthly` 06:01:43：`1777976182280.png` 06:02:23、`1777975767541.png` 06:02:49 各 Failed，`1778550144057.png` 06:04:00、06:10:34 Failed（共 4 筆）。10-11 早上那輪（06:09:07、06:09:32、06:10:45、06:16:10）同樣 4 筆。
- 打開 `060223_1777976182280.p.png`（工作列 2026/10/12 上午 06:02）：**`pass.levelinfinite.com/rewards` 仍被「Register / Log in」登入對話框蓋住**，與 10-11 23:48 使用者截圖同款。也就是 10-12 早上那輪看起來仍是未登入（使用者沒有回報已登入，我也沒有動過登入狀態）。
- 同一輪 `061034_1778550144057.p.png`（06:10）：`blablalink.com` 首頁右上角有頭像、右側有「每日簽到／簽到」卡片，沒有登入對話框；`060423`／`061003` 的貼文頁截圖右上角也有頭像。**Blablalink 這一邊在這幾個時間點看起來是登入狀態，Level Infinite Pass 看起來是未登入**——與使用者 10-11 23:54 那張 Blablalink 貼文頁登入對話框不一致，原因未知，不推定（兩個網站是否共用登入、對話框何時彈出都沒有證據）。
- `check levelinfinite login`（`Nikke.py:1257-1258`）在 10-12 log 也是 0 筆（未解讀）。
- 沒有程式碼改動，disposition 維持 defer，待使用者手動登入或裁示偵測。

## 2026-10-13 追加（事實，game-log-review）

- 10-13 這輪（03:22:36～05:00:28；`Balalink_take daily` 04:51:26、`take mouthly` 04:52:07）：`1777976182280.png` 04:52:48、`1777975767541.png` 04:53:13、`1778550144057.png` 04:54:24 與 05:00:05 共 4 筆 Failed，與 10-11、10-12 同型。
- 打開 `045248_1777976182280.p.png`（工作列 2026/10/13 上午 04:52）：`pass.levelinfinite.com/rewards` 仍被「Register / Log in」登入對話框蓋住（含 Get code、Password login）。三個取樣日（10-11、10-12、10-13）同款。
- 同一輪 `045448`、`045932` 兩張 Blablalink 貼文頁截圖右上角有頭像、沒有登入對話框。與 10-12 觀察一致；兩個網站的登入狀態為何不同、與使用者 10-11 23:54 那張 Blablalink 登入對話框為何不一致，原因未知，不推定。
- `check levelinfinite login`（`Nikke.py:1257-1258`）10-13 log 仍 0 筆（未解讀）。
- 沒有程式碼改動，disposition 維持 defer，待使用者手動登入或裁示偵測。

## 2026-10-14 追加（事實，game-log-review；補 10-13 ②③兩輪）

- 10-13 ② 12:20:38～14:19:58：`Balalink_take daily` 14:11:08、`take mouthly` 14:11:50；`1777976182280.png` 14:12:31、`1777975767541.png` 14:12:56、`1778550144057.png` 14:14:07 與 14:19:34 共 4 筆 Failed。③ 21:11:12～22:44:15：`take daily` 22:35:46、`take mouthly` 22:36:28；`1777976182280` 22:37:10、`1777975767541` 22:37:35、`1778550144057` 22:38:46、22:43:52 共 4 筆 Failed。
- 打開 `141231_1777976182280.p.png`（工作列 2026/10/13 下午 02:12）與 `223710_1777976182280.p.png`（下午 10:37）：兩張都是 `pass.levelinfinite.com/rewards` 被「Register / Log in」登入對話框蓋住，與 10-11、10-12、10-13 早上同款。至此取樣的 10-11～10-13 每一輪都是同一個畫面（我沒有逐輪都打開）。
- `224320_1778040700414.p.png`（22:43）Blablalink 貼文頁右上角有頭像、沒有登入對話框，與 10-12、10-13 早上觀察一致；兩站登入狀態為何不同，原因未知，不推定。
- `check levelinfinite login` 10-13 全天 log 仍 0 筆（未解讀）。
- 沒有程式碼改動，disposition 維持 defer，待使用者手動登入或裁示偵測。

## 2026-10-14 追加（事實，game-log-review；10-14 早上那輪）

- 10-14 06:07:33 `take daily`、06:08:15 `take mouthly`；`1777976182280.png`、`1777975767541.png`、`1778550144057.png` 各 Failed（截圖 `060855_1777976182280`、`060920_1777975767541`、`061030_1778550144057`、`061651_1778550144057`），`BalalinkPostClick_End` 06:16:36。
- 打開 `060855_1777976182280.p.png`（工作列 2026/10/14 上午 06:08）：`pass.levelinfinite.com/rewards` 仍被「Register / Log in」登入對話框蓋住（Email／Verification code／Get code／Password login）。取樣的 10-11～10-14 每一輪都是同一個畫面。
- 同輪 `061053_1778040700414`、`061619_1778040700414` 的 blablalink 貼文頁右上角有頭像、沒有登入對話框，與 10-12／10-13 一致；兩站登入狀態為何不同，原因未知，不推定。
- `check levelinfinite login` 10-14 log 仍 0 筆（未解讀）。沒有程式碼改動，disposition 維持 defer，待使用者手動登入或裁示偵測。

## 反向觀察（不能忽略）

- 自動失敗截圖 `235003_1778550144057.p.png`（blablalink 首頁）與 `235533_1778040700414.p.png`（貼文頁）**沒有**登入對話框：首頁右上角有頭像、右側有「每日簽到／簽到」卡片。也就是登入對話框不是每一刻都在；只看這兩張無法分辨登入狀態。使用者截圖 2 的對話框是在 23:54 看到的，時間上比 23:55:33 那張早。
- 沒有證據顯示這兩個畫面「在什麼動作之後」彈出（例如點「讚」或「GO」之後才彈）。

## 未知

- 登入是何時掉的、關掉 Chrome（`ChromeClose()` 的 `Ctrl+W`、`Alt+F4`）後登入狀態會不會跟著消失。
- 這跟 F17 的 `1778040700414.png` 100% 失敗是否有關（F17 看過的 21 張截圖裡，我沒有逐張重查有沒有登入對話框；**不推定**）。
- 使用者要的是「手動登入就好」還是「自動化要能偵測未登入就略過」。

## 解除條件／待使用者決定

1. **登入只有使用者能做**（我不輸入帳號密碼）：在自動化開的那個 Chrome 設定檔登入 Level Infinite Pass（Blablalink 同一個帳號）。
2. 登入之後的觀察法（被動）：下一輪 `Balalink()` 看 `1777976182280`／`1777975767541`／`1778550144057`／`1778040700414` 的 `Failed:` 是否消失、`BalalinkPostClick_visited` 是否到 5。成功的步驟不會留截圖，所以要看 log。
3. 若要加「未登入就略過 Balalink」的偵測：要新裁一張登入對話框樣板圖（例如「Register / Log in」按鈕），新裁圖須使用者同意；動 `Nikke.py` 前先確認 Nikke 沒在跑（P1）、過 `sikulix-maintain-checklist`、commit／push 另問使用者（AGENT.md 規則 6）。

## 2026-10-18 追加（事實，game-log-review）
- 10-17 run2（23:46～23:57）的 `BalalinkPostClick` timeout 期間，3 張失敗截圖（`234553_1778040700414`、`235021_1778037886190`、`235629_1778040700414`）是 Blablalink 首頁＋Level Infinite Pass 登入對話框；最後一張是空白載入中的對話框。這是 10-11 之後再次在失敗截圖看到登入對話框。
- 10-16 run1 那輪 timeout 的 2 張截圖**沒有**登入對話框（首頁、有頭像）。
- 登入狀態何時掉、為何兩天不同：未知。細節見 [[todo-balalinkpostclick-15min-timeout-visited-stuck]]。沒有程式碼改動。

## 2026-10-25 另建 BalalinkLoginNew 試驗（使用者要求依修改流程、另建函式）
**事實**
- 10-24 排程實跑（23:44）：預設頭像偵測成功並點開，登入視窗為 LEVEL INFINITE PASS（Google／X／Facebook／Apple／LINE），Facebook 圖示在 (927,801)。
- 新增 Nikke.py `BalalinkLoginNew()`：點預設頭像（1792850302986.png，random_click=False）→ Facebook 圖示（1792850900001.png，similar 0.92）→ Facebook 小視窗「以○○的身分繼續」（1792850900002.png）→ 等 10 秒確認預設頭像消失。
- 單跑 `NikkeBalalinkLoginTest.sikuli`（00:00～00:05 共 4 次）：第 1 次頭像點在邊緣、Facebook 樣板（預設相似度）誤中 Chrome 右上角個人頭像 (1863,57)；改 random_click=False＋similar 0.92 後第 2 次點到 (927,801)，小視窗出現；加確認樣板後第 3 次 log 「click confirm → login OK → Result True」。
- 已把 `Balalink()` 內的頭像區塊改成呼叫 `BalalinkLoginNew()`（排程實跑尚未驗證）。
**不能說**
- 「login OK」只是以預設頭像消失判斷，沒有看登入後截圖；Balalink 之後的 5 篇貼文／Failed 是否因此消失，要看下一輪排程。
- 7 次 Balalink Failed 的成因是否就是未登入，仍未確定。
**待裁示**
- 觀察一輪後：確認 `BalalinkLoginNew` 的 log 與後續 `1778550144057.png`／`1778040700414.png` 是否仍 Failed；測試資料夾 `NikkeBalalinkLoginTest.sikuli` 觀察期後刪。
- 殘留偵測截圖：只剩 `_BalalinkLoginNewFail`（失敗時才拍，已保留作為失敗證據）。

## 2026-11-24 /game-log-review 追加（BalalinkLoginNew 實跑觀察）
**事實**
- 11-24 05:58:57 Balalink 起；05:59:27 `BalalinkLoginNew_click avatar`；05:59:38 `facebook icon Failed`（1792850900001）；05:59:45 `sign-in clicked`；05:59:49 `sign-in button still there Failed`；同秒 `visited: 0 liked: 0`。
- 自動失敗截圖 `Detail\055937_P(1792850900001.png`（05:59）：Blablalink 首頁、右上頭像下拉只有「設定／登入」＝當下是**未登入**；沒有 LEVEL INFINITE 登入對話框。
- `Detail\060010_1778037886190.p.png`（06:00:10）：同一首頁，頭像已是個人頭像、右側出現「發佈作品」＝此時**已登入**。
- 之後 06:00:02～06:02:08 共 7 次 `like clicked (scroll x0)` → `URL: https://www.blablalink.com/`（仍在首頁）→ `1778037886190` Failed；06:02:13 才第一次進到貼文頁（New post, adding）。最終 `visited: 3 liked: 3`（11-23 早 8/5、晚 5/3）。
**不能說**
- 不能說 Facebook 圖示 Failed 是樣板問題：截圖顯示該時刻沒有登入對話框，可能是點頭像後登入已自動完成／本來就是下拉選單，未證。
- 不能說「sign-in button still there Failed」＝登入失敗：06:00 截圖已是登入狀態。log 判斷與畫面不一致，成因未定。
- 前 3 分鐘 7 次在首頁空轉與登入狀態的關係未證，分開記，不編因果。
- 本項不是「已修復」：`BalalinkLoginNew` 仍會在已登入時誤報 Failed，且有 3 分鐘空轉。
**建議（待排入 game-fix 階段 C）**
- 先查 `BalalinkLoginNew` 的流程：點頭像後若已登入應以「頭像已變／下拉出現登出」判斷，不走 Facebook 圖示分支；再查 `BalalinkPostClickNew` 在首頁點讚後 URL 沒變時的處理（規則 10：復原重試）。用 `XxxNew` + 單跑 Balalink 驗證。

## 2026-11-24 game-fix 階段 C 處理（BalalinkLoginNew／BalalinkPostClickNew）
**事實（單跑 10:47、11:08，快照 2026-11-24_1046）**
- 10:47 單跑重現 11-24 早上症狀：頭像命中 → Facebook 圖示 Failed → 首頁空轉（`URL: https://www.blablalink.com/` 連續出現）。截圖 `105124_P(1792850900001.png`：Blablalink 首頁，**頭像下拉只有「設定／登入」**＝未登入；`104924_1777976182280.p.png`：`pass.levelinfinite.com/rewards` 被 Register / Log in 對話框蓋住＝這個 Chrome 當下沒有登入 LIP。
- 根因（截圖證據）：未登入時點頭像出現的是**下拉選單**，不是登入視窗，所以 Facebook 圖示樣板找不到。10-24 當時點頭像直接出現登入視窗，之後頁面行為不同；11-23 兩輪「avatar not found」＝當時已登入。
- 修法（`BalalinkLoginNew`）：點頭像後若 3 秒內沒有 Facebook 圖示，點下拉選單的「登入」（由頭像命中位置偏移 -156,+132，沿用既有樣板、無新圖）。
- 修法（`BalalinkPostClickNew`）：點貼文卡後 URL 不含 `/post/` ＝沒進貼文頁，不再呼叫必定失敗的 `go_back`，改按 Esc 關閉可能的對話框後重試；拿掉 #DBG 截圖碼。
- 單跑 11:08 最後版：`click avatar → click dropdown login → click facebook → click confirm → login OK`（11:11:53–11:12:28），之後 `sign-in button not found (already signed)`，貼文迴圈只在首頁多繞 1 圈（11:17:49），`End visited: 7 liked: 2`（11:27:54）。首頁空轉由 7 圈降為 1 圈。
**不能說／未驗證**
- 「登入後 LIP 月獎勵／每日（`1777976182280`、`1777975767541`）是否恢復」未驗證：單跑時 11:10 這兩圖仍 Failed（登入發生在其後的 Balalink x5 段）；下一輪排程才看得到。
- liked 只有 2（多篇 `like not found after scroll`）屬既有症狀（見 f17／各 like item），與登入無關，沒有處理。
- Esc 能否關掉「登入狀態已失效」警告彈窗未測到（該彈窗此次沒再出現）。
- 觀察期：接進主流程已是現況（`Balalink()` 呼叫 `BalalinkLoginNew`）；規則 11 起算 11-25 排程，連續 5 日看到 `login OK`／`already signed` 且貼文迴圈無首頁空轉才晉升。

## 2026-11-27 /game-fix --all NIKKE 階段 A 查現況
- 11-26、11-27 各輪 log：`BalalinkLoginNew_avatar not found (maybe logged in)`（已登入分支），貼文迴圈 `End visited: 5～8 liked: 4～5`，無首頁空轉。符合規則 11 觀察期的確認事件；觀察日仍在累積（11-25 起算，連續 5 日），本輪不需裁示、不動程式。

## 2026-12-04 /game-log-review：LIP 登入沒有恢復
- 06:00:23 `1777976182280`、06:00:48 `1777975767541` Failed；截圖 `060023_*`、`060048_*`：`pass.levelinfinite.com/rewards` 被 Register / Log in 對話框（email＋驗證碼）蓋住（`evidence-2026-12-04-nikke-review/`）。
- 11-28～12-04 每天兩圖 Found 0 次、各 Failed 1～2 次：這 7 天 LIP 每日／月獎勵沒有領到的 log。回答上面「登入後是否恢復」＝沒有恢復。
- 需要的動作：遠端機 Chrome 的 LIP 登入（含信箱驗證碼，使用者本人操作）。
- 同日 Blablalink 端正常：`already signed`、`End visited: 9 liked: 5`。

## 2026-12-05 /game-log-review：LIP 仍未登入
- 07:22:13／07:22:39、20:25:30／20:25:55 `1777976182280`、`1777975767541` Failed；`202530_1777976182280.p.png` 仍是 `pass.levelinfinite.com/rewards` 的 Register / Log in 對話框（已開圖確認）。
- 同晚 Blablalink 端 20:34:13 `like_done=True browse_done=True`。

觀察檢查：起算=2026-11-25 天數=5 事件=BalalinkLoginNew

## 2026-12-11 晉升收尾（/game-fix --all）
觀察期 5/5 已滿，已晉升：舊版移除（前線基地舊版兩支）、New 正名（函式名與 log 標籤去掉 New／FlowNew，事件改為去掉 New 後的名稱）、測試備註拿掉。最終版單跑 23:10–23:29（PVPSpecial battle 1/2、FrontlineBaseLevelUp finish、RemotePrep done、BalalinkLogin avatar not found、ExitAPP、鎖已放）。
