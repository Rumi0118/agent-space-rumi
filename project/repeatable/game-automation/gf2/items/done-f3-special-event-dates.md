# F3 — `LimitEvent()` 兩段限時活動 `SpecialEndDate` 到期狀態

**狀態**：待辦（open）
**發現日期**：2026-08-28（2026-09-17 更正）

## 內容（原 `RESUME.md` F3，含 09-17 更正）

**原始記錄（2026-08-28）**：`GF2.py:35,43` `SpecialEndDate1 = 2026-08-06`、`SpecialEndDate2 = 2026-08-26` 均已過期 → `LimitEvent()` 兩段 Special 區塊靜默跳過，只剩前線推進。

**09-17 更正**（見 `../items/done-f10-0913-hang-unresolved.md` 同一輪 session 查證）：現在原始碼 `GF2.py:36,44` 顯示 `SpecialEndDate1` 已被改成 `2026-09-17`（今天到期，這段期間使用者已處理過一次活動更新，該區塊目前活動中，**不是**靜默跳過）；`SpecialEndDate2` 仍是 `2026-08-26`，**這段依然過期**，持續靜默跳過。

09-12 log 查到 `SpecialEnter1` 區塊（活動中那段，`GF2.py:397-398`）連續 2 次 `[pic_click][wait] Failed`（`1753840575956.png`），可能是活動畫面又改版，樣板該重抓——詳見 `../runtime/wait-click-fails.md` 2026-09-12 條目。

**disposition**：open。

## 待使用者決定

- `SpecialEndDate1` 今天（09-17）到期，新一輪活動要不要延期／重抓圖？
- `SpecialEndDate2`（08-26 起持續過期）那段要不要抓新活動？
- `SpecialEnter1` 區塊 09-12 兩次 wait-click Failed 是否需要重抓圖？

## 2026-10-07 使用者遊戲內回報：「活動每天三場資源」那段沒有成功

**使用者回報（遊戲內觀察）**：10-07 `LimitEvent()` 的「# 活動每天三場資源」區塊（`if SpecialEnter1_run and game_day < SpecialEndDate1:`）沒有成功。

**log／原始碼對照（事實）**
- 原始碼：`GF2.py:36` `SpecialEndDate1 = datetime.date(2026,10, 7)`，`GF2.py:409` 條件是 `game_day < SpecialEndDate1`（嚴格小於）；`common.get_game_day(5)`（`common.py:21-28`）在 10-07 06:22 回傳 `2026-10-07`。→ `10-07 < 10-07` 為 False，**整個區塊（含 `EnterPage`、`Complete LimitEvent daily mission`、`BackTitle`、`Guild end`）被跳過，不報錯、不留 `pic_click` 行**（`PROJECT.md` §4 已記的「到期後靜默跳過」）。
- 主 log 對照：10-07 06:22:26 `LimitEvent_Start` → 06:24:56 `Get frontline pushing reward` → **同一秒** `BossWeekly_Start`，**沒有** `Complete LimitEvent daily mission`、**沒有** `LimitEvent_Guild end`；10-06 兩輪（06:35:50／21:21:28）同一區塊都有這兩行（06:40:39／21:25:51 `Complete LimitEvent daily mission`）。
- 所以 10-07 這輪這段是「條件為 False 沒進去」，不是「進去後點失敗」；無 wait-Failed。

**沒有直接證據的部分**
- 遊戲內這個活動 10-07 實際還開不開、到哪天結束：log 與原始碼都看不出來，要使用者告知。`SpecialEndDate1` 的 10-07 是使用者自己在工作區改的（09-19 查到、未 commit），語意是「最後一天含不含」沒有記載（`<` 不含當天）。
- 活動若繼續，現有樣板（`SpecialEnter1`／`SpecialEnter2`／`SpecialRepeatPage`／`SpecialRepeatEnter`）是否還對得上目前活動畫面：沒有證據。09-12 該區塊曾有 `1753840575956.png` 兩次 wait Failed（見上）。
- 10-07 晚上輪次（約 21:10）同樣會因 `game_day = 10-07` 而跳過，除非先處理日期。

**使用者後續回報（同日 12:4x）**：「活動到 10/7 今天能動」——活動在 10-07 當天仍可進行，結束日 10-07 含當天。→ 這證實 `<`（不含當天）與使用者對日期的語意不一致。

**處理（2026-10-07 12:46，使用者回報後）**：只改 `GF2.py:409` 一行 `game_day < SpecialEndDate1` → `game_day <= SpecialEndDate1`，行尾加一行指標註解；`SpecialEndDate1` 日期值（10-07）、`SpecialEndDate2` 區塊（`<`、早已過期）、其餘邏輯都沒動。過 11 組 checklist：與本改動相關的是群組 1（註解只留一行指標）、群組 5（派遣次數是另案，不併入）、群組 6（日後 commit 用 HEAD 快照隔離；本次未 commit）；其餘不適用。改前 P1 通過（GF2 沒在跑，今天主 log 最新是 07:02:00 `GF2_End`）；P2 有一個無 `-r` 的空白 IDE（javaw 21232，12:04:41 起）——依 AGENT.md 要殺必須先問使用者，沒有動它。`GF2.py` 就地生效，不需要重打包 `.skl`（10-07 06:44 的排程輪次已證實直接跑 `GF2.sikuli` 內的新碼）。離線只驗了日期邏輯：10-06／10-07 為 True、10-08 為 False。

**驗證（未完成，不得宣稱已修復）**：10-07 晚上輪次（約 21:10）主 log 要出現 `LimitEvent_Complete LimitEvent daily mission` 與 `LimitEvent_Guild end`；Detail log 看 `SpecialEnter1`／`SpecialEnter2`／`SpecialRepeatPage`／`SpecialRepeatEnter` 的 `pic_click` 是 Found 還是 `[wait] Failed`（樣板是否還對得上目前活動畫面至今沒有證據，09-12 這區塊曾有 `1753840575956.png` 兩次 wait Failed）；最終要使用者在遊戲內確認三場資源有領到（規則 7）。**這次改動只讓區塊「會進去」，不保證進去後點得成功。**

## 2026-10-07 14:2x 首輪 `<=` 部署後的真實輪次（`/game-log-review gf2`，12:51:07～13:53:32）

- 這是 12:46 改 `GF2.py:409` 之後的第一輪（`GF2_Start` 12:51:07，改碼時 GF2 沒在跑）。
- 主 log：`13:02:32 LimitEvent_Start` → `13:05:30 Get frontline pushing reward` → **`13:07:02 LimitEvent_Complete LimitEvent daily mission`** → **`13:08:06 LimitEvent_Guild end`** → 同秒 `BossWeekly_Start`。早上輪缺的那兩行這輪有了（區塊有進去）。
- Detail log 13:05:58～13:06:39（區塊本體，逐步）：`1753839789616.png`（`EnterPage` 入口）Found → `1787936027431.png`（SpecialEnter1）[exist] Found 13:06:08 → `1789703642925.png`（SpecialEnter2）[wait] Found → `1787936062134.png` S 0.8（SpecialRepeatPage）[wait] Found → `1789703678429.png`（SpecialRepeatEnter）[exist] Found 13:06:22 → `1753840552895.png` Found → `1753840575956.png` Found ×2 → `1753840599708.png` Found 13:06:39（之後 `sleep(14)`＋`GetRewardClick()`＋`BackTitle()`）。整段 **0 筆 wait-Failed**。耗時與 10-06（06:39:13→06:40:39、21:24:12→21:25:51）同量級。
- **不能因此說三場資源有領到**：`Complete LimitEvent daily mission` 是 `GF2.py` 在 `if` 之後無條件寫的（不管裡面有沒有點成功），且成功路徑沒有截圖；`SpecialRepeatEnter` 被 Found 只代表「畫面上還有可進的那個入口」。log 層證據齊全，**畫面證據缺——需要使用者在遊戲內確認今天的每天三場資源是不是已經有消耗／領到**。10-07 晚上輪次（約 21:10）會再跑一次（`game_day` 仍是 10-07）。
## 2026-10-07 22:5x 晚上輪結果（`/game-log-review gf2`，21:50:09～22:38:52）

- 主 log：`22:04:12 [wait] Failed: P(1787936062134.png) S: 0.8`（SpecialRepeatPage，即「物資」分頁）→ `22:04:24 Complete LimitEvent daily mission`（無條件寫的）→ `22:04:36 Guild end`。`<=` 讓區塊進去了（10-07 `game_day`），但 `SpecialRepeatPage` 的 `method="wait"` 這輪 **Failed**（13:06 那輪同一步是 Found）。Detail 同段：`22:03:56 SpecialEnter1` exist Found、`22:04:02 SpecialEnter2`（`1789703642925.png`）wait Found、`22:04:12` 物資分頁 Failed、`22:04:24 SpecialRepeatEnter`（`1789703678429.png`）exist Not Found；之後 `22:04:29` 起是 BackTitle 流程。
- 已開圖：`220412_P(1787936062134.png`＝「鏡像冗餘」活動總覽頁（沒有進到關卡頁）。畫面上：左右共六個子活動（拓界征途／強襲演繹／挑戰模式·上篇／派對·豐盈慶典／火線突圍／挑戰模式·下篇）與下方「鏡像冗餘·上篇／下篇」兩個按鈕**每一個都標「已結束」**；中央寫「6天20小時後結束」、「活動時間 2026.08.27/09:00-2026.10.14/18:59」；「鏡像冗餘·上篇／下篇」旁寫「劇情100%　物資100%」（是完成度還是倍率，我從畫面無法判斷，不當證據）。
- 樣板對照（開圖）：`1787936062134.png`＝文字「物資」、`1789703642925.png`＝「…下」字樣（對應「鏡像冗餘·下篇」按鈕）、`1789703678429.png`＝「1-5」。
- **事實層結論**：這輪 SpecialEnter2 點了下篇按鈕但沒進到有「物資」分頁的頁面，總覽頁上該按鈕當下標「已結束」；13:06 同一步成功。兩輪之間（13:08～22:03）下篇狀態是否轉為已結束，沒有直接證據（沒有 13:06 的畫面、成功路徑不留圖）。這與使用者「活動到 10/7」相符，但「何時結束」我不知道。畫面上主活動倒數到 10-14 18:59，與 `SpecialEndDate1`（10-07）不是同一個日期——兩者關係未釐清，不要因此改 `SpecialEndDate1`。
- 影響：這是 `wait` Failed（規則 8：不改 `exist` 掩蓋），耗 10 秒＋一張截圖，之後 BackTitle 正常收尾。10-08 起 `game_day` > 10-07，整區塊會再被日期條件跳過，不需動程式。
- **仍未知／仍缺**：10-07 的「每天三場資源」到底有沒有領到——12:51 輪 log 全 Found（見上節），畫面證據缺；使用者要在遊戲內確認。若這個活動已結束，這項只能看資源／任務紀錄回溯，不能補跑。
- 待使用者決定（沒有裁示不動）：新一檔活動要不要接（`SpecialEndDate1`／四個樣板要重抓；`SpecialEndDate2` 區塊 08-26 起仍過期）。


## 2026-10-30 新兩檔活動接上（忒彌斯棋局＋夢中的永無島）
**事實**
- 兩檔活動結束時間皆 2026.11.18 18:59（兌換 11.25）。入口：限時開啟頁卡片 → 活動首頁「物資模式」→ 關卡 WF-1-5／FF-1-5 → 自律；無二層分頁。
- 改 GF2.py：EndDate1（<=）＝2026-11-18、EndDate2（<）＝2026-11-19；SpecialEnter2Enable(_2) 皆 False；Enter／RepeatPage／RepeatEnter 兩組換新圖（SpecialCard_*、SpecialSupply_*、SpecialStage_WF15/FF15，皆 .similar(0.90)）。新圖備份在 session scratchpad。
- 實跑：toggle 單跑 BackTitle()+LimitEvent()，兩個區塊都走完「卡片→物資模式→關卡→固定自律圖鏈→GetRewardClick」，log 兩筆 Complete LimitEvent daily mission，exit code 0；收尾 ExitAPP() 關遊戲，toggle 已恢復註解。
**不能說**
- 沒逐張看截圖確認獎勵實際領到（Complete log 是無條件寫入）；下一輪排程 log 再看。
**待裁示**：無


## 2026-10-30 晚班首次排程實跑（21:27:32～22:36:07，Start／End 皆有）
**事實**
- 活動一（忒彌斯棋局）：21:55:53 Get frontline pushing reward → 21:57:25 Complete LimitEvent daily mission（約 1.5 分，鏈上無 Failed）。
- 活動二（夢中的永無島）：22:00:09 Guild end（BackTitle 後）→ 22:00:50 [pic_click][wait] Failed: P(SpecialSupply_Neverland.png) S: 0.9（10 秒）→ 22:01:02 LimitEvent_2 Complete，只隔 12 秒，後面的關卡／自律圖鏈沒有任何點擊紀錄。
- 失敗截圖 Detail\220050_P(SpecialSupply.png：畫面仍停在「限時開啟」清單頁（兩卡「開啟中」、倒數 18天20小時），沒進到夢中的永無島首頁。即：SpecialEnter1_2 卡片 exist 命中並點擊後，頁面沒有切換。
- 對照：同日白天 toggle 單跑時第二區塊走完整條鏈（卡片→物資模式→關卡→自律鏈）。
**不能說**
- 沒證據判定卡片點擊為什麼沒切頁（點擊落空？轉場過慢？命中位置？）；單一樣本。這輪活動二的三場資源**沒有打**（Complete log 是無條件寫入，不代表有領）。
**待裁示**：下一輪再出現同樣失敗才有第二個樣本；要不要先處理需你決定（候選：卡片點擊後加確認／重試——屬新增動作，須你同意）。

## 2026-11-01 追加（`/game-log-review gf2`，11:08 輪）
**事實**
- 11:20:21～11:24:28 活動一 `Complete LimitEvent daily mission`；11:27:11 起活動二，11:28:28～11:29:03 四個 wait Failed（`1753840552895`／`1753840575956`×2／`1753840599708`），11:29:39 `LimitEvent_2_Complete`。
- 截圖 `Detail\112828_1753840552895.p.png`（已開圖）：夢中的永無島「物資模式」頁，FF-1-3、FF-1-4、FF-1-5 皆打勾，左下「章節獎勵已全部領取」；本次已進到物資模式（10-30 卡在限時開啟清單頁）。
**不能說**：四個樣板在畫面上對應哪個步驟、為何比不到未判定；活動二三場資源是否打到未知（`Complete` log 無條件寫入）。
**待裁示**：活動二該畫面下的正確流程（是否今日已打完而樣板鏈對不上）需使用者確認。
## 2026-11-09 永無島活動 11-01 待裁示處理
- 使用者裁示：依 game-fix 規範處理乾淨（未回答「是否已領完」）。
- 事實：同類 Failed（`1753840552895/575956/599708`）出現在 11-01 11:28、11-04 21:53（晚班）；11-04 早班、11-05、11-06～11-09 同區塊無 Failed，`LimitEvent_2_Complete` 每輪都有。11-01 的畫面證實當時已全領。
- 不能說：11-04 晚班是否同為「早班已領完」；Complete log 無條件寫入。
- 處置：不改程式。`待裁示` 已處理，維持觀察，再現再查。

## 2026-11-11 下午正式輪
### 事實
- 14:54:21 `SpecialSupply_Neverland.png` wait-Failed（0.9）；`145422_P(SpecialSupply.png`＝「限時開啟」總覽頁，左側兩張活動卡（試彌斯棋局、夢中的永無島）皆「開啟中 7天4小時」。14:54:34 起活動二仍印 Complete。
### 不能說
- 失敗是否影響獎勵：該輪印 `Complete LimitEvent daily mission`；未對照活動二頁內實際可領項目。
### 待裁示
- 無（沿用本 item 既有記錄）。

## 2026-11-20 追加
- 新活動：伊利昂之圍（2026.11.19–2027.01.06）。slot1=上篇至 12/17、slot2=下篇 12/18 起（待樣板）。細節見 todo-f3-iliad-event-1120.md。


## 2026-11-21 `/game-fix --all` 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-20／11-21 四輪皆 `LimitEvent_Complete LimitEvent daily mission`，另 11-20 晚輪 `Frontline pushing deployment`；無活動二（`LimitEvent_2`）行。到期日設定本輪未動，12/17 下篇換圖見 iliad item。

## 結案（2026-12-05 /game-fix --all gf2）
- 原症狀（限時活動到期日過期）已被現行活動設定取代；下一次換圖追蹤在 todo-f3-iliad-event-1120.md 與 TODO.md「GF2 12/17 伊利昂活動下篇」。
