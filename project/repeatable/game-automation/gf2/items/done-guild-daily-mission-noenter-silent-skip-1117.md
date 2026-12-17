# Guild 公會每日要務 11-17 早輪沒打（FinishBattle 回 NoEnter 被靜默忽略）

來源：使用者 2026-11-17 回報「今天公會的每日要務沒有完成」（`/game-log-review`）。

## 事實（2026-11-17）
- 主 log `GF2_2026-11-17_Log.txt` 06:40:46 `Guild_Start` → 06:41:05 `Guild reward get` → 06:41:15 `Get guild reward` → 06:42:11 `Complete guild daily mission`／`Guild end`，Guild 全段 56 秒。
- 這段**沒有** `Guild daily mission finished already.`（`GF2.py:788`），也**沒有** `FinishBattle_Wait mission complete`（`GF2.py:178`）、`Mission complete`。對照 `GF2.py:170-175`：`FinishBattle()` 在 `1753838636249.png` exist 失敗時直接 `return "NoEnter"`，不留 log；`Guild()`（`GF2.py:790`）不看回傳值，接著印 `Complete guild daily mission`。log 序列與「NoEnter 被忽略」相符，但沒有畫面證據直接證明。
- 對照：11-16 早輪同一段 06:37:30 起有 `Wait mission complete`＋`Mission complete`（約 2 分 40 秒）；11-16 晚、11-10～11-15 晚輪皆為 `finished already`。11-10～11-17 只有 11-17 這一次缺這兩種標籤。
- 該段時間 `Detail\` 只有 `063921_WaterVerifyOk.png`，沒有 Guild 的截圖（`exist` 探測失敗不截圖）。
- 11-17 06:42:11 之後 LimitEvent、EventCoinSpend、Mission、PeakWeekly 皆正常往下，整輪 Failed 0、Exception 0。

## 不能說
- 不能說成因：`1753838567117.png`（進公會要務）後畫面停在哪、`1753838602480.png` 點擊是否進了戰鬥入口、`1753838636249.png` 為何沒 exist，都沒有畫面證據。
- 不能說是樣板圖失效（11-16 同圖成功）或單次畫面延遲（只有 25 秒＋10 秒偵測，沒看到當下畫面）。
- 不能說晚輪會補上：下一輪 Guild 會再走 `exists(1753934759544)` 判斷，若仍未完成則重打，但目前尚未發生。
- 11-16 晚輪 `finished already` 屬 11-16 遊戲日；11-17 遊戲日以 05:00 換日，不是同一天的完成狀態。

## 規則 10 對照
- `FinishBattle` 的 `NoEnter` 出口是「回傳後被呼叫端忽略並印完成」＝逾時／探測失敗後跳過，違反規則 10（逾時只能復原重試）。`Guild()` 為使用者既有函式，只記錄，不動。

## 待裁示
- 目標項：追蹤 fail／異常並決定修／接受／延後。症狀＝公會每日要務 11-17 早輪靜默跳過。
- 候選：(a) 先在 `FinishBattle` NoEnter 出口加 `common.CapturePic(... ) #DBG` 只留證，等下次再發生（規則 6 以外的最小做法，仍需你同意因為動你的函式）；(b) 等今晚輪看是否補打，若補打成功先記為單次、不修；(c) 另建 `GuildNew`（NoEnter 時重進重試，符合規則 10）走 `/game-fix`。

## 裁示結果（2026-11-17）
- 使用者選「直接做重試版」：另建 `GuildNew`（NoEnter／找不到入口時重進公會再試，符合規則 10），舊 `Guild()` 原封保留；實跑成功後依規則 6 接入主流程（舊呼叫留註解）並登記晉升追蹤。`待裁示` 已裁示。走 `/game-fix` 流程。

## 處理進度（2026-11-17 11:30）
- 已在 `GF2.py` 新增 `GuildNew()`（緊接 `Guild()` 後；舊 `Guild()` 未動、尚未接入主流程）：NoEnter 時留 `_GuildNoEnter` 截圖（`#DBG`）→ BackTitle 重進 → 最多 5 次；5 次仍未進入會印 `NOT done after retries`（此出口仍是放棄，與規則 10 的衝突待實跑後在此補：升級路徑與鎖佔用時間）。Jython 編譯 OK。
- 尚未實跑：11:20 時 Nikke／Ankulua 的 `java -r`（pid 9384、2432）佔鎖，非我啟動，不動；鎖釋放後單跑（今日遊戲日公會要務未完成，單跑會真的打）。

## 實跑結果（2026-11-17 11:28–11:38）
- 單跑 `GuildNew()`（`#TMP` 區塊，已移除）：11:31:16 Start → 11:35:10 `Wait mission complete` → 11:35:40 `Mission complete` → 11:36:03 `GuildNew_FinishBattle Win attempt 1`／`Complete guild daily mission`；ExitAPP 後 11:38:22 鎖釋放、exit 0。今日公會要務因此實際打完（遊戲內畫面我沒看，依 log 序列）。
- **只驗到正常路徑**：NoEnter 重試分支沒走到，不能說該分支已驗證。
- 注意：11:31:41 `[wait] Failed: 1753838479564.png` 1 筆（之後仍 Found 獎勵流程），舊 `Guild()` 同圖同位置，非本次新增；未歸因。
- 已接入：`GF2.py:1435` 改呼叫 `GuildNew()`，舊呼叫留註解；晉升追蹤表已登記（0／3）。`#TMP` 已清、無 `_GuildNoEnter` 截圖產生；Jython 編譯 OK。
- 規則 10 殘留：5 次重試後的 `NOT done` 出口仍是放棄，升級路徑待你裁示或下次補。

## 裁示結果（2026-11-17，規則 10）
- 使用者：「一直重試到成功」。`GuildNew` 已改成無次數上限的 `while True`，移除「NOT done」出口。
- 升級路徑：每輪重試累計超過 15 分鐘仍失敗 → `utility.RebootRemoteByChrome()` 並重新計時（與 `BackTitle` 同套）。
- 規則 10 ③：升級仍失敗時，整段重試期間 `RemoteRun_lock.txt` 持續被佔（無上限，直到進入成功路徑或重開機後恢復）；擋到同一遠端機上排隊的 Nikke／PokeCard／Ankulua。
- 保留 `_GuildNoEnter` CapturePic（理由：留下 NoEnter 當下畫面；證據見下）。
- 待裁示：已裁示。

## 實跑結果（12:10–12:15，單跑）— 重試路徑自然走到
- log：`GuildNew_NoEnter retry 1`（12:11:45）→ 重進後 `Guild daily mission finished already.` → `Complete` → `ExitAPP_Start`，鎖 12:14:59 釋放。
- 畫面證據：`items/evidence/20261117_121144_GuildNoEnter.png` ＝ 停在「班組領取記錄（分配中／已分配）」頁，不在公會戰鬥入口頁。
- 事實：領獎後畫面可停在此頁，導致找不到戰鬥入口；回大廳重進即恢復。這與 11-17 早輪「FinishBattle 回 NoEnter 卻印完成」相符，但早輪當時無畫面，仍不能說已證實同因。
- 單次單跑成功，不算驗證完成；仍待排程輪累計（晉升追蹤 GuildNew 計數 0）。

## 追加（2026-11-18 /game-log-review）— 自然 NoEnter 三次，皆 retry 1 復原
事實：
- 11-17 12:11（單跑）、11-17 19:12（排程輪）、11-18 06:47（排程輪）各出現一次 `GuildNew_NoEnter retry 1`，之後都復原：12:12 與 19:12 以 `Guild daily mission finished already.` 結束；11-18 以 `FinishBattle Win attempt 2`（06:50:04）結束。三次都沒走到 15 分鐘升級，沒有 GuildNew 觸發的 RebootRemote。
- 截圖：`064711_GuildNoEnter.png`、`191227_GuildNoEnter.png`、`121144_GuildNoEnter.png`（已在 items/evidence 與 OldData 存檔）三張**畫面一致**，都停在「班組領取記錄（分配中／已分配）」頁。
- 11-17 11:31 那次 `GuildNew` 一次就 `FinishBattle Win attempt 1`，沒走 NoEnter。
不能說：
- 「GetRewardClick() 後殘留此頁」是三張同畫面支持的假設，還沒直接證明（沒有拍到 GetRewardClick 之前／之後的畫面）。
- 11-17 早上那次未完成的成因仍無截圖，不能併入此假設。
待裁示：無（規則 10 的重試已實作並自然走到三次）。晉升追蹤 GuildNew 計 2/5（11-17 晚排程輪、11-18）；11-17 晚同一輪的 RebootRemote 是 LivingRoom 觸發，不是 GuildNew。


## 晉升收尾（2026-11-20）
使用者裁示「兩個都收尾」：舊版移除（封存 OldData\game-fix\gf2\2026-11-20）、去 New 後綴、清測試碼。正名後 GF2Test 單跑 09:34–09:45：Guild() 與 EventCoinSpend() 皆走完，無 Failed/Exception，ExitAPP 後鎖已刪。注意：當天任務已完成，兩者都只走到「已完成」路徑（Guild: finished already；EventCoinSpend: purchases=0），購買正向路徑由 11-15~11-20 排程輪證據覆蓋。Guild 內 log 標籤仍為 'GuildNew'。待裁示：已裁示。

