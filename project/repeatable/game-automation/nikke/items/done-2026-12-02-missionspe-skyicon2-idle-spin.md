# todo — MissionSpe 在 `MissionSpeSkyIcon2.png` 空轉 2.5 小時以上（2026-12-02）

## 使用者重點（2026-12-02）
「重點是空轉，不是被誰結束」「用 /initiative 方向處理」。問題是**腳本卡在同一個動作重複失敗、什麼都沒改變**，不是哪個行程被誰結束。

## 事實（log＋截圖）
- `Nikke_2026-12-02_Log.txt`：13:30:26 啟動的排程實跑（scheduler PID 7376）；15:09:17 `MissionSpe_Start mission` 後，15:09:47 起每約 1 分鐘一行 `Failed: P(MissionSpeSkyIcon2.png) S: 0.9`，到 17:39:27 已超過 160 行，沒有恢復動作、沒有 End。期間持有 `RemoteRun_lock.txt`，Ankulua（PID 4744，13:34 起）一直在等鎖。
- 截圖 `evidence-20261202-missionspe-skyicon2-idle.png`（17:40，關閉前擷取）：遠端畫面是**正常大廳**；右下「作戰出擊」旁有 Sky On the Rock 活動圖示，上面有倒數 `10:19:27`（約 12-03 04:00 結束）。→ 活動**還沒結束**，大廳也沒被擋住；是樣板 `MissionSpeSkyIcon2.png`（100x62，similar 0.90）與現在畫面對不上。
- 與 12-01 比：昨天 MissionSpe 排程日是否走過未驗證；`MissionSpeEndDate = 2026-12-03` 是 11-21 依慣例推的（未確認），與畫面倒數吻合，故「活動已結束」不是這次原因。

## 成因（2026-12-02 /initiative 查證，目視比對；未跑實測）
- 樣板 `MissionSpeSkyIcon2.png`（100x62）內容＝「Sky On the Rock」彩色 logo，11-21 17:3x 抓的，當時橫幅上沒有任何覆蓋物。
- 12-02 17:40 截圖放大橫幅（`evidence-...idle.png` 區域 x1170–1430、y740–900）：logo 左上方多了一個**沙漏圖示＋倒數 `10:19:27` 的黑底徽章**，蓋住「Sky」字樣的上半部；「On the Rock」下半部沒被蓋。樣板的 Sky 部分被遮，相似度掉到 0.90 以下的可能性很高。
- 為什麼今天才出現：徽章是活動剩餘時間徽章，活動只剩不到一天才會顯示（活動 12-03 04:00 結束，倒數 10:19 對得上；剩餘不到 24 小時的起點是 12-02 04:00 之後，12-02 早上那輪沒走到 MissionSpe，所以今天 15:09 是第一次遇到）。「不到 24 小時才顯示」是推論，沒有看過 12-01 的橫幅。
- 還沒做的驗證：沒有用 SikuliX 實際比對相似度（PokeCard 要用遠端，不在這時碰畫面）。確認事件＝取樣板下半部（或換一張不會被徽章蓋住的區域）重抓後單跑，MissionSpeEnter 在有徽章的畫面 Found。
- 影響：不只這個活動。每個限時活動的最後一天，橫幅樣板只要含徽章可能覆蓋的區域，都會同樣失效；重抓圖 SOP（`runtime/limited-event-recapture-SOP.md`）應寫進「樣板避開橫幅左上的倒數徽章區」。使用者 2026-12-02 裁示「要加到sop」，已寫入 SOP 步驟 3A（`runtime/limited-event-recapture-SOP.md`）。
## 空轉本身的問題（同一類在 12-02 出現兩次，各自獨立成因，分開記）
- 這個 item：MissionSpeEnter 迴圈 `Failed` 後只重試同一個比對。11-13 使用者裁示「先維持不設上限」（見 `todo-missionspe-enddate-f6.md`），當時理由是外部閘門 `game_day < MissionSpeEndDate`；但外部閘門在活動未結束時擋不住，實際就空轉了 2.5 小時並擋住 Ankulua。
- 早上 04:14–08:34 的 CRD 離線空轉見 `todo-2026-12-02-enter-game-crd-offline-retry-button-idle-loop.md`。

## 處理方向（待 /game-fix，依規則 10、15、18 與 /initiative）
1. 先判定樣板為何對不上（比對今天截圖與樣板），重抓或改樣板（SOP：`runtime/limited-event-recapture-SOP.md`）。
2. 迴圈每次失敗要有「改變狀態的復原動作」再試（規則 10：復原後重試，不跳過），不是同一個比對重複；復原動作用 state flow（規則 18）。
3. 不加次數／時間上限，除非使用者原話或 SPEC 有出處（規則 15）；使用者 11-13 的「不設上限」若要改，要在 `--all` 結尾用 AskUserQuestion 問。

## 不能說
- 不能說成因是樣板：只有「畫面正常、樣板找不到」兩個事實。
- 不能說已修復：需要排程實跑看到 MissionSpe 進得去。

## 處置紀錄
- 2026-12-02 17:4x 使用者要先跑 PokeCard，要求先整理資訊再關掉：資訊存本 item 與證據截圖後，關閉本次 Nikke（java＋鎖，見下方）。



## 2026-12-02 18:2x 離線驗證與處理（/game-fix --all nikke）
- Finder 離線：舊樣板 `MissionSpeSkyIcon2.png` 對 12-02 有徽章大廳截圖 score 0.606（門檻 0.90）→ 解釋空轉；樣板下半部各種裁法在同一張圖 0.958–0.971。
- 選 crop B（原樣板 y30–62，100x32）＝新檔 `Nikke.sikuli\MissionSpeSkyIcon3.png`：對 12-02 17:30–17:41 共 13 張有徽章大廳失敗截圖全部命中 0.943–0.994；對其餘 49 張非大廳截圖 n=0（無誤中）。它是舊樣板（無徽章）的子圖，無徽章時應同樣命中。
- 修改：`Nikke.py` 第 39 行 `MissionSpeIcon` 改指 `MissionSpeSkyIcon3.png`，`.similar(0.90)` 不變（沒有新增限制）。`MissionSpeEnter` 迴圈本來就每圈 BackTitle 復原再重試（規則 10），沒有再加機制。
- 快照：`D:\GameKnownGood\Nikke\2026-12-02_1822`。
- 尚未 live 確認（規則 7）：排程器 18:19 已把 Nikke 排進鎖後面（舊程式已載入、尚未動作）；需讓新版跑到 MissionSpe 看到 Found。舊樣板檔暫留，待確認後依規則 8(b) 封存。

## 2026-12-02 22:00 live 確認（最後交付版）
- 20:42:50 排程 Nikke 拿到鎖（新版，18:24 啟動，載入 SkyIcon3）。21:45:53 `MissionSpe_Start mission` → 21:48:59 `MissionSpe_challenge` → 21:51:51 `MissionSpe_dailyget` → 後續 FrontlineBase／OpenBox 照常；MissionSpe 全段約 6 分鐘，21:45 之後 log 中 `SkyIcon` 相關 Failed 行 = 0（前一輪 15:09–17:41 有 160+ 行）。
- 只在有倒數徽章的畫面確認；無徽章情況（活動 12-03 04:00 結束，之後不再出現）不另測，因新樣板是舊樣板子圖。
- 舊樣板 `MissionSpeSkyIcon2.png` 已複製到 `\192.168.14.14\OldData\00 Old Game Image\Nikke\MissionSpeSkyIcon2_20261202.png`，hash 核對相同後刪本機；Nikke*.py 無其他引用。
- 本次沒有測試碼、測試截圖要清（只用離線 Finder，探針在 scratchpad）。

## 2026-12-04 收尾（/game-fix --all nikke）
12-02 22:00 的 live 確認（見上節）已足夠，舊樣板已封存。結案。
