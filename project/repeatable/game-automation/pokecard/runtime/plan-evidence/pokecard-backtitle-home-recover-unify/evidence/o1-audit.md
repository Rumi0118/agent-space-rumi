# O1 Evidence（執行中）— (A) 83 條配對

基線：修改前工作區 `PokeCard.py` 備份（含上一個 Contract 尚未 commit 的 `EnterGame` 改寫與使用者 WIP），sha256 `c0238d5f7d27e584a7329fc0ad960ff17e12ab812f63fdca1e9ecbecd9a5e375`、1347 行。計數單位：「(行, 字樣)」配對。
10 種字樣：`BackTitle(` 23、`ExitAPP(` 3、`RebootRemote(` 2、`STATUS_EXIT` 17、`reboot_count` 10、`home_since` 10、`HOME_TIMEOUT` 3、`BACKTITLE_TIMEOUT` 3、`secondary_timeout` 10、`RunningCheck(` 2，合計 **83**（不重複行數 78）。

判定圖例：影響＝本次改動會改變該行或其語意；無影響＝程式碼與語意皆不變。disposition：fix／accept／defer。

| # | 行 | 字樣 | 判定 | disposition | 說明 |
|---|---|---|---|---|---|
| 1 | 123 | `BackTitle(` | 無影響 | accept | 常數行註解（行內提到 BackTitle()）；本行註解不需改 |
| 2 | 328 | `BackTitle(` | 影響 | fix | `def BackTitle(acc)` → `BackTitle(acc, force=False)`，escalation 階梯、`not region`／HOME 標記順序調整 |
| 3 | 602 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 4 | 610 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 5 | 616 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 6 | 623 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 7 | 650 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 8 | 691 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 9 | 750 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 10 | 816 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 11 | 827 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 12 | 836 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 13 | 852 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 14 | 903 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 15 | 906 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 16 | 949 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 17 | 1087 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 18 | 1111 | `BackTitle(` | 無影響 | accept | 各 handler／FLOW 以非 force 呼叫；行為與舊版相同，差異只有 escalation 重開機路徑多一個 `recover_count++` 與移除 `reboot_count>3 -> STATUS_EXIT`（差異 (b)(c)(f)） |
| 19 | 856 | `BackTitle(` | 無影響 | accept | 註解行（提到 BackTitle()） |
| 20 | 982 | `BackTitle(` | 影響 | fix | `handle_home` 內呼叫，改為 `BackTitle(acc, force=timed_out)` |
| 21 | 1270 | `BackTitle(` | 無影響 | accept | `MaintainAccount` 的 `while not BackTitle(acc)`：非 force；舊版 `reboot_count>3` 設 `STATUS_EXIT` 後此迴圈仍會繼續，新版不再設 `STATUS_EXIT`，行為差異無實質影響 |
| 22 | 1335 | `BackTitle(` | 無影響 | accept | 註解行 |
| 23 | 1338 | `BackTitle(` | 無影響 | accept | 註解行 |
| 24 | 954 | `ExitAPP(` | 影響 | fix | `def ExitAPP(acc)` → `ExitAPP(acc, strict=False)`，加 strict 模式 |
| 25 | 1172 | `ExitAPP(` | 無影響 | accept | `handle_exit` 內非 strict 呼叫；strict=False 行為逐字不變。`region` 為 None 時 `pic_click` 退回全螢幕搜尋的既有風險（差異 (h)）：accept——既有風險，本次不擴範圍（`handle_exit` 的 self_pvp 分支會保留 MuMu 視窗給 RunPool 接著用，故另一帳號視窗可能仍開著；strict=False 不改、`handle_exit` 邏輯不改） |
| 26 | 1337 | `ExitAPP(` | 無影響 | accept | 註解行 |
| 27 | 351 | `RebootRemote(` | 影響 | fix | BackTitle escalation 內的整機重開：成為階梯第二階，改為 `recover_count` 遞增並由 `force`／非 force 兩條路徑共用 |
| 28 | 1314 | `RebootRemote(` | 無影響 | accept | 主流程 RunSelfPVP 後條件式重開機，不改 |
| 29 | 118 | `STATUS_EXIT` | 無影響 | accept | 常數定義 |
| 30 | 346 | `STATUS_EXIT` | 影響 | fix | `BackTitle` 內 `reboot_count>3 -> STATUS_EXIT` 的 log 行，隨分支刪除 |
| 31 | 347 | `STATUS_EXIT` | 影響 | fix | 同上，`acc["status"] = STATUS_EXIT` 刪除（使用者裁示不跳 `STATUS_EXIT`） |
| 32 | 621 | `STATUS_EXIT` | 無影響 | accept | `PersonalEnterLimit` 的 `CRD gone -> STATUS_EXIT` log，不屬本次範圍 |
| 33 | 622 | `STATUS_EXIT` | 無影響 | accept | 同上，不改 |
| 34 | 975 | `STATUS_EXIT` | 影響 | fix | `handle_home` 的 `home timeout -> STATUS_EXIT` log 行，隨 HOME_TIMEOUT 分支改寫 |
| 35 | 976 | `STATUS_EXIT` | 影響 | fix | 同上，`acc["status"] = STATUS_EXIT` 刪除 |
| 36 | 993 | `STATUS_EXIT` | 無影響 | accept | `handle_enter` 達標後設 `STATUS_EXIT`（win_count>=win_target 且 daily_reward 已存在），不改 |
| 37 | 1099 | `STATUS_EXIT` | 無影響 | accept | `daily_get` secondary 逾時 log，不改 |
| 38 | 1102 | `STATUS_EXIT` | 無影響 | accept | 同上 |
| 39 | 1123 | `STATUS_EXIT` | 無影響 | accept | `daily_reward` secondary 逾時 log，不改 |
| 40 | 1126 | `STATUS_EXIT` | 無影響 | accept | 同上 |
| 41 | 1139 | `STATUS_EXIT` | 無影響 | accept | `mail_receive` secondary 逾時 log，不改 |
| 42 | 1142 | `STATUS_EXIT` | 無影響 | accept | 同上 |
| 43 | 1148 | `STATUS_EXIT` | 無影響 | accept | `handle_mail_receive` 完成後設 `STATUS_EXIT`，不改 |
| 44 | 1153 | `STATUS_EXIT` | 影響 | fix | `handle_exit` 開頭三行註解區塊（1152-1154）提到「BackTitle 內部 reboot_count>3 直接設 STATUS_EXIT」，該路徑刪除後失真；依 O2(8) 收斂為 ≤1 行註解（只改註解） |
| 45 | 1288 | `STATUS_EXIT` | 無影響 | accept | `STATUS_HANDLER` 對應表，不改 |
| 46 | 80 | `reboot_count` | 無影響 | accept | account1 初始化 |
| 47 | 100 | `reboot_count` | 無影響 | accept | account2 初始化 |
| 48 | 343 | `reboot_count` | 無影響 | accept | BackTitle escalation 內 `reboot_count` 遞增，維持（重開機路徑） |
| 49 | 344 | `reboot_count` | 無影響 | accept | log `WhileForceBreak_Reboot #n`，維持（差異 (j)：force 與非 force 兩條路徑共用） |
| 50 | 345 | `reboot_count` | 影響 | fix | `if reboot_count > 3` 判斷隨 EXIT 分支刪除 |
| 51 | 346 | `reboot_count` | 影響 | fix | 同上（與 STATUS_EXIT #346 同行，計為兩筆配對） |
| 52 | 1153 | `reboot_count` | 影響 | fix | 同 #STATUS_EXIT@1153，註解區塊收斂（與其同行，計為兩筆配對） |
| 53 | 1160 | `reboot_count` | 無影響 | accept | `handle_exit` 的 `elif acc.get("reboot_count",0) > 3` 分支：本次不改邏輯；移除 BackTitle EXIT 路徑後此分支與下方 `else` 的「retry ENTER、重置 secondary_timeout」分支因 self_pvp `STATUS_EXIT` 只剩 `handle_enter` 達標與 secondary 逾時（皆發生在 win_count>=win_target 之後）而不可達（差異 (b)），死碼保留 |
| 54 | 1161 | `reboot_count` | 影響 | fix | 該分支的單行註解（「不可恢復的刻意終點」）視需要修正以免失真，只改註解（O2(8)） |
| 55 | 1162 | `reboot_count` | 無影響 | accept | 同分支內的 log 字串，不改 |
| 56 | 83 | `home_since` | 無影響 | accept | account1 初始化 |
| 57 | 103 | `home_since` | 無影響 | accept | account2 初始化 |
| 58 | 350 | `home_since` | 無影響 | accept | escalation 重開機路徑重設（F7），維持；第一階（關窗）分支也使用相同重設 |
| 59 | 971 | `home_since` | 無影響 | accept | `handle_home` 開頭 `home_since` 為 None 時設為現在，不改 |
| 60 | 972 | `home_since` | 無影響 | accept | 同上 |
| 61 | 974 | `home_since` | 影響 | fix | 逾時判斷改寫為 `timed_out = time.time() - acc["home_since"] > HOME_TIMEOUT`（與 HOME_TIMEOUT 同行，計為兩筆配對） |
| 62 | 978 | `home_since` | 影響 | fix | 舊逾時分支內 `acc["home_since"]=None`，隨分支刪除（階梯內改為重設為現在） |
| 63 | 984 | `home_since` | 無影響 | accept | `BackTitle` 回 True 的成功處理內 `home_since=None`，不改 |
| 64 | 1152 | `home_since` | 無影響 | accept | `handle_exit` 保險重置，不改（行內註解依 O2(8) 收斂） |
| 65 | 1154 | `home_since` | 無影響 | accept | 註解區塊內提到 home_since（與 #STATUS_EXIT@1153 為同一區塊） |
| 66 | 129 | `HOME_TIMEOUT` | 影響 | fix | 常數行單行註解「home 狀態超時直接 EXIT」失真，依 O2(8) 只更新註解，數值不變 |
| 67 | 350 | `HOME_TIMEOUT` | 無影響 | accept | F7 行內註解提到 HOME_TIMEOUT 額度，維持 |
| 68 | 974 | `HOME_TIMEOUT` | 影響 | fix | 同 #home_since@974，改寫為 `timed_out` |
| 69 | 121 | `BACKTITLE_TIMEOUT` | 無影響 | accept | SECONDARY_TIMEOUT 常數行註解提到，不改 |
| 70 | 123 | `BACKTITLE_TIMEOUT` | 無影響 | accept | 常數定義，數值不變 |
| 71 | 329 | `BACKTITLE_TIMEOUT` | 無影響 | accept | `timeout = BACKTITLE_TIMEOUT`，不改 |
| 72 | 81 | `secondary_timeout` | 無影響 | accept | account1 初始化 |
| 73 | 101 | `secondary_timeout` | 無影響 | accept | account2 初始化 |
| 74 | 979 | `secondary_timeout` | 影響 | fix | `handle_home` 舊逾時分支內 `secondary_timeout=True`，隨分支刪除（不再因 home 逾時而使 `daily_reward NOT locked`；差異 (a)） |
| 75 | 1104 | `secondary_timeout` | 無影響 | accept | `daily_get` 逾時設 True，不改 |
| 76 | 1128 | `secondary_timeout` | 無影響 | accept | `daily_reward` 逾時設 True，不改 |
| 77 | 1144 | `secondary_timeout` | 無影響 | accept | `mail_receive` 逾時設 True，不改 |
| 78 | 1165 | `secondary_timeout` | 無影響 | accept | `handle_exit` 內註解提到重置 secondary_timeout，不改（該分支不可達，見 #reboot_count@1160） |
| 79 | 1168 | `secondary_timeout` | 無影響 | accept | `handle_exit` 重置為 False，不改（同上） |
| 80 | 1243 | `secondary_timeout` | 無影響 | accept | `RunSelfPVP` 開頭重置為 False，不改 |
| 81 | 1250 | `secondary_timeout` | 無影響 | accept | `RunSelfPVP` 結尾彙整 `timed_out`，不改 |
| 82 | 251 | `RunningCheck(` | 無影響 | accept | `def RunningCheck` 不修改 |
| 83 | 342 | `RunningCheck(` | 無影響 | accept | BackTitle escalation 內的非 force 判斷 `if not RunningCheck():`，維持；force 時跳過此判斷 |

判定表列數：83（預期 83）。

## 行為差異清單 (a)-(j) 與 disposition

| 差異 | 內容 | disposition |
|---|---|---|
| (a) | `handle_home` 的 `HOME_TIMEOUT` 由「`STATUS_EXIT`＋`secondary_timeout=True`」改為以 `BackTitle(acc, force=timed_out)` 取代原 `BackTitle(acc)` 呼叫；不再因 home 逾時使 `daily_reward NOT locked` | fix（使用者裁示） |
| (b) | 刪除 `BackTitle()` 的 `reboot_count>3 -> STATUS_EXIT`。`handle_exit` 內 `reboot_count>3` 分支與 `else` 的「retry ENTER、重置 `secondary_timeout`」分支因此不可達（self_pvp 的 `STATUS_EXIT` 只剩 `handle_enter` 達標、secondary 逾時，皆在 win_count>=win_target 之後），死碼保留；`handle_exit` 開頭 1152-1154 三行註解區塊（提到 BackTitle 內部 `reboot_count>3` 直接設 `STATUS_EXIT`）失真→收斂為 ≤1 行；1161 行註解視需要修正 | fix（註解）／accept（死碼保留） |
| (c) | 新增 `recover_count` 欄位；`BackTitle()` 回 True 的兩個回傳點歸零 | fix |
| (d) | `ExitAPP(strict=True)`：`region` 為 None 不執行標準錨點分支（避免 `pic_click(region=None)` 退回全螢幕搜尋，`libs/common.py:278`）、最多 5 次點擊、回傳語意；`strict=False`（`handle_exit` 呼叫）與零迭代回 True 的舊行為不變 | fix |
| (e) | 非 `force` 的 `not region` 分支：`EnterGame()` 返回後 `region` 已設定才重設 `home_since`／`status_time`（僅 STATUS_HOME）；`force` 時繞過該分支，`region` 為 None 直接進階梯 | fix |
| (f) | 非 `force` 的 15 分鐘 `RunningCheck()` 失敗路徑：維持 `RebootRemote()`，只移除 `STATUS_EXIT`，並使 `recover_count` 遞增（本次不改變其「視窗數不符→整機重開」語意） | accept |
| (g) | 無 `STATUS_EXIT` 終點後的循環風險：復原一再失敗時帳號停在 `home`，重複整機重開，期間持有 `RemoteRun_lock` | accept（使用者已裁示接受） |
| (h) | `handle_exit` 的 `ExitAPP(acc)`（非 strict）在 `region` 為 None 時退回全螢幕搜尋：本次不擴範圍（`handle_exit` 的 self_pvp 分支會保留 MuMu 視窗給 RunPool 接著用，故另一帳號視窗可能仍開著）；strict=False 不改，`handle_exit` 邏輯不改 | accept |
| (i) | 兩種觸發的關係：`BackTitle()` 的 15 分鐘 `status_time` escalation（視窗數不符才動作）與 `handle_home` 的 20 分鐘 `home_since`（現改為 `force` 階梯）互相獨立；`home_since` 重設後（第一／第二階、`not region` 分支成功）才重新起算 | accept |
| (j) | `WhileForceBreak_Reboot #n` log 字樣由 `RunningCheck` 失敗與 `force` 兩條路徑共用，之後以該字樣稽核歷史事件會混在一起 | accept（階梯第一階使用不同 log：`BackTitle recover: close window`） |

## (B) `1780566611497.png`（標準視窗關閉鈕錨點，`ExitAPP` 用）對 7 張截圖的 `Finder.findAll`（預設相似度 0.7）

```
003333_BackTitle_timeo.png count=0 matches(x,y,score)=[]
173918_BackTitle_timeo.png count=2 matches(x,y,score)=[(508, 29, 0.802), (1118, 29, 0.797)]
172845_pvp_s1_ready_wa.png count=2 matches(x,y,score)=[(508, 29, 0.802), (1118, 29, 0.798)]
004450_pvp_s1_ready_wa.png count=2 matches(x,y,score)=[(511, 29, 0.813), (1119, 29, 0.749)]
010243_BackTitle_timeo.png count=2 matches(x,y,score)=[(511, 29, 0.813), (1119, 29, 0.749)]
013513_BackTitle_timeo.png count=2 matches(x,y,score)=[(511, 29, 0.813), (1119, 29, 0.749)]
154942_BackTitle_timeo.png count=0 matches(x,y,score)=[]
```
與預期（0／2／2／2／2／2／0）逐格相符。注意匹配分數僅 0.749–0.813，離預設門檻 0.7 不遠。

## (C) 歷史事件分類（17 張 `*_BackTitle_timeo.png` 逐張開檔，來源 `PokeCard_2026-10-03_Log.txt`）

17 張逐張分類：

| # | 檔案 | 時間 | 畫面內容 | 類別 | 新階梯是否涵蓋 |
|---|---|---|---|---|---|
| 1 | 154942 | 10-03 15:49 | 兩個視窗皆被放大成含 Google Play 分頁的大視窗 | Google Play 放大 | 否（defer） |
| 2 | 155542 | 10-03 15:55 | 本機桌面（CRD 不在畫面，顯示 cmd 視窗），無遊戲視窗 | 零視窗／CRD 不在 | 否（defer） |
| 3 | 160811 | 10-03 16:08 | account1 標題畫面、account2 空白視窗 | 其他：空白視窗載入中 | 否（非 home 逾時事件） |
| 4 | 164225 | 10-03 16:42 | 兩視窗對戰進行中 | 其他：對戰中（`status_time` 起算逾時） | 否 |
| 5 | 165018 | 10-03 16:50 | account1 結算「平手」、account2 對手個人卡＋「謝謝！」＋圓形 × | 其他：結算＋謝謝彈窗（個人檔案頁前兆） | 否 |
| 6 | 172357 | 10-03 17:23 | account1 結算「戰敗」、account2 空白視窗 | 其他：結算＋空白視窗 | 否 |
| 7 | 172451 | 10-03 17:24 | account1 結算「戰敗」、account2 「要送出謝謝嗎？」彈窗 | 其他：結算＋謝謝彈窗（前兆） | 否 |
| 8 | 173918 | 10-03 17:39 | account1 私人對戰房間、account2 對手個人檔案頁 | 個人檔案頁 | **是（第一階）** |
| 9 | 180926 | 10-03 18:09 | 同上 | 個人檔案頁 | **是** |
| 10 | 184001 | 10-03 18:40 | 同上 | 個人檔案頁 | **是** |
| 11 | 191006 | 10-03 19:10 | account1 載入骨架畫面、account2 個人檔案頁；本機 mstsc 錯誤對話框蓋在中央 | 個人檔案頁（另有 mstsc 對話框） | **是** |
| 12 | 194037 | 10-03 19:40 | account1 設定密碼畫面（被 mstsc 對話框遮住部分）、account2 個人檔案頁 | 個人檔案頁（另有 mstsc 對話框） | **是** |
| 13 | 201319 | 10-03 20:13 | 同上 | 個人檔案頁（另有 mstsc 對話框） | **是** |
| 14 | 204739 | 10-03 20:47 | 同上 | 個人檔案頁（另有 mstsc 對話框） | **是** |
| 15 | 003333 | 10-04 00:33 | account2 被 MuMu商店放大視窗覆蓋 | 商店蓋窗 | 否（defer） |
| 16 | 010243 | 10-04 01:02 | account1 空白視窗、account2 「要送出謝謝嗎？」彈窗 | 其他：結算＋謝謝彈窗（前兆） | 否 |
| 17 | 013513 | 10-04 01:35 | account1 「對戰」分頁（與他人對戰／私人對戰賽選單）、account2 HOME | 其他：對戰分頁卡住（已由 `plans/pokecard-enterbattle-stuck-tab-recovery` 的 BackTitle 第10條規則處理） | 否（既有規則） |

張數：7 個人檔案頁＋4 結算類（#5、#6、#7、#16）＋1 Google Play＋1 零視窗＋1 商店蓋窗＋1 標題／空白（#3）＋1 對戰中（#4）＋1 對戰分頁（#17）＝ 17，等於 `ls` 實際數 17。

`WhileForceBreak_Reboot` 3 筆（主 log 與 `Detail\PokeCard_2026-10-03_Log.txt` 各 3 筆，行號不同、時間相同）：

| 時間 | 呼叫者帳號 | 對應畫面 | 新階梯是否涵蓋 |
|---|---|---|---|
| 15:50:12（`find_games TIMEOUT: expected 2 but got -1`） | account1（前一行 15:49:42 `account1 home`） | #1 154942：兩視窗皆被 Google Play 放大 | 否（維持 `RebootRemote()`；defer） |
| 15:56:33（`got -1`） | account2（前一行 15:55:42 `account2 home`） | #2 155542：本機桌面，零視窗 | 否（維持 `RebootRemote()`；defer） |
| 00:34:01（`expected 2 but got 1`） | account2（前一行 00:33:33 `account2 home`） | #15 003333：account2 被商店視窗覆蓋 | 否（維持 `RebootRemote()`；defer——標準錨點對該畫面為 0，且該階為非 force 路徑，第一階不涉及） |

**三筆歷史 `WhileForceBreak_Reboot` 皆不涵蓋新階梯第一階。**

`home timeout` 6 筆（兩份檔案各 6 筆，皆 account2 `-> STATUS_EXIT`）：

| 時間 | 對應畫面 | 新階梯 |
|---|---|---|
| 17:44:00 | #8 173918 個人檔案頁 | 涵蓋：第一階（`force`、`recover_count==0`、`ExitAPP(strict=True)`；錨點 `1780566611497.png` 對 173918 有 2 個匹配） |
| 18:14:29 | #9 180926 個人檔案頁 | 涵蓋（若第一階後仍卡住則第二階 `RebootRemote()`） |
| 18:45:01 | #10 184001 個人檔案頁 | 同上 |
| 19:15:23 | #11 191006 個人檔案頁 | 同上 |
| 19:46:53 | #12 194037 個人檔案頁 | 同上 |
| 20:21:25 | #13 201319 個人檔案頁 | 同上 |

未涵蓋類別 defer 處置：商店蓋窗、Google Play 放大、零視窗（CRD 不在畫面）→ 維持現行 `RebootRemote()`，已記在 [todo-mumu-store-window-covers-account2-startup-reboot.md](../../../project/repeatable/game-automation/pokecard/items/todo-mumu-store-window-covers-account2-startup-reboot.md)；本機 mstsc 對話框遮蓋（#11-#14 同時出現）已記在 [todo-local-mstsc-error-dialog-covers-crd.md](../../../project/repeatable/game-automation/pokecard/items/todo-local-mstsc-error-dialog-covers-crd.md)，與本 Contract 無關。

### 清除（O1(B) 一次性腳本 `o1b_finder.py`、`jy_probe` 類暫存、QA 變異測試檔與 `qa_mut\` 資料夾等）

全部審核完成後已實際刪除（含 QA 審核者在 scratchpad 留下的檔案與 `qa_mut\` 資料夾）。清除後 `ls`（session scratchpad，2026-10-04 09:30）：

```
-rw-r--r-- 1 <HOME-MACHINE> 197121 55558 Oct  4 03:03 PokeCard_HEAD.py
-rw-r--r-- 1 <HOME-MACHINE> 197121 55423 Oct  4 09:14 PokeCard_pre-edit2_workspace.py
-rw-r--r-- 1 <HOME-MACHINE> 197121 54606 Oct  4 03:03 PokeCard_pre-edit_workspace.py
```

說明：上述三份副本不屬「一次性腳本」，因 O2(g) 的 diff 基準（`PokeCard_pre-edit2_workspace.py`，本 Contract）與前一個 Contract `plans/pokecard-entergame-detect-per-account` 的證據（`PokeCard_HEAD.py`、`PokeCard_pre-edit_workspace.py`）需要而暫留，待兩個 game-automation commit 與 `git diff -U0` 逐行比對完成後再清除。遊戲目錄 `Sikulix-new\` 與 `PokeCard.sikuli\` 內未新增任何一次性檔案。

### 最終清除（全部審核與 commit 完成後，2026-10-04）

兩個 game-automation commit（`eb38844`、`cbdda75`）與 `diff -U0` 逐行比對完成後，原先暫留的基準副本（`PokeCard_HEAD.py`、`PokeCard_pre-edit_workspace.py`、`PokeCard_pre-edit2_workspace.py`）、commit 用的 blob 與訊息檔、QA 審核者的暫存（含 `qa_fin\`）已全部刪除。清除後 `ls`（session scratchpad，`ls -la` 僅剩 `.`、`..`）：

```
drwxr-xr-x 1 <HOME-MACHINE> 197121 0 Oct  4 09:44 .
drwxr-xr-x 1 <HOME-MACHINE> 197121 0 Oct  4 09:44 ..
```

（`/tmp` 下 commit 隔離用的暫用 git index 檔 `idx_eg`、`idx_bt` 及少數 `*.new` 暫存檔，因 permission-lifecycle hook 擋下「強制刪除」而未刪，屬專案與遊戲目錄之外，已回報使用者；不影響任何 repo。）
