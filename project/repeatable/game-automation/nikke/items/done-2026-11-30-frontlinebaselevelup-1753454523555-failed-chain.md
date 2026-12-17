# FrontlineBaseLevelUp 入口 1753454523555.png Failed，後接 4 個 Failed（2026-11-30 review 發現）

## 症狀（log 事實）
- 11-30 早場 06:00:52 `Failed: 1753454523555.png`（Nikke.py:933 `FrontlineBaseLevelUp` 內 wait 14s），接著 06:01:08 `1777959787193`、06:01:24 `P(1777959815126) S:0.7`、06:01:39 `1777960092026`、06:01:54 `1777960070810`，之後 06:03:35 InfinitePass 才開始。
- 11-29 晚場 20:51～20:52 也有同樣四個 Failed（`1777959787193`／`1777959815126`／`1777960092026`／`1777960070810`）；11-29 全日 log `1753454523555` 0 次，所以入口圖 Failed 是 11-30 才出現，後四個是兩天都有。

## 不知道的
- 四個後續 Failed 是否是入口失敗的連鎖，還是各自獨立（11-29 沒有入口 Failed 卻有四個）；沒有 Failed 當下的畫面證據可看（需檢查 Detail 內對應 .p.png）。

## 截圖證據（2026-11-30 review 已看）
- `060052_1753454523555.p.png`、`060108_1777959787193.p.png`、`060139_1777960092026.p.png` 三張畫面相同：已在「前哨基地」主畫面（左上標題前哨基地、下方建築列：戰術學院／同步器／指揮中心／循環室／基礎核心／電梯／派遣公告欄，左下返回＋首頁），無彈窗、無遮擋。
- 結論：Failed 當下畫面不是被擋住，而是**停在前哨基地主畫面**，入口圖與後續四圖都沒配到；指揮中心有紅點。後續四圖是否屬指揮中心內畫面尚未對照（`060124`、`060154` 未看）。
- 仍不知道：`1753454523555.png` 預期的畫面是什麼（需對照 Nikke.py:933 前後與圖檔）。

## 構想（review 階段，不改碼；走 /game-fix）
1. 先看 06:00:52～06:01:54 各 Failed 的 .p.png 截圖，確認畫面停在哪。（來源：初始化通則：卡關先補資訊）

## 處理結果（/game-fix --all，2026-11-30）
- 原因（單變數實驗支持，彈窗消失機制未證實）：同步器圖示點完後 `delay=14`，之後「進入」彈窗已不在。改 `FrontlineBaseLevelUpNew`（同步器 delay=2）單跑 11:44～11:48 五步全過、無 Failed。
- 已接進主流程（Nikke.py 呼叫處改為 `FrontlineBaseLevelUpNew()`），舊函式保留；測試碼（#TMP）、探針與測試截圖已清除。
- 細節已寫入 `runtime/OPERATION-DETAILS.md`「前哨基地同步器升級」。
- 觀察期：11-30 起連續 5 個排程日 5 圖全中才算驗證完成（規則 11）。11-30 晚場為第 1 天待看。

## 2026-12-04 /game-log-review：觀察期未通過
- 05:50:27 `1777956425943` Found 後，05:50:42～05:51:45 五圖全 Failed（`1753454523555`、`1777959787193`、`1777959815126`、`1777960092026`、`1777960070810`）。
- 截圖 `055042_*`、`055145_*`：停在前哨基地主畫面、無彈窗（`evidence-2026-12-04-nikke-review/`）。
- 同組樣板每日 Failed 數：11-30=15、12-01=4、12-02=0、12-03=2、12-04=5。規則 11 的「連續 5 排程日」未成立，不能晉升。
- 不能說：原因未確定（11-30 的 delay=2 修法之後仍發生）。
- 構想（走 /game-fix）：比對成功日與失敗日在 `1777956425943` 之後的畫面，先確認「進入」彈窗這次有沒有出現過。

## 2026-12-04 /game-fix 只讀查證
- `1777956425943` 在 `055042`、`205416` 失敗畫面上相似度 0.933、左上角 (853,818)，位置就是下方建築列的「同步器」鈕；樣板沒有配錯位置。
- `click_away` 點的 (100,100) 在遊戲視窗外（視窗左上約 (200,57)）。
- 下一步：單跑探針，點同步器後不做 click_away，於 1/2/3/5/8/14 秒各截一張，看「進入」有沒有出現。

## 2026-12-04 探針結果
- 12-04 05:50 早班：點「同步器」後 `進入`、`增強` 等 5 步全部 Failed。
- 10:07 探針（delay 0.1、click_away=False）：點之前遊戲視窗標題列是灰色（失焦），點之後轉為作用中，14 秒內沒有開任何畫面。截圖 `\192.168.14.14\OldData\00 Old Game Log\Record\Detail\20261204_PRB_lvl_*.png`。
- 推定：失焦時的第一下只讓視窗取回焦點（`click_away=True` 點的 (100,100) 在遊戲視窗外）。屬推定，由新版實跑驗證。
- 修法：`FrontlineBaseLevelUpFlowNew`（state flow，每步確認下一個畫面出現，沒出現就重試）。

## 2026-12-04 FrontlineBaseLevelUpFlowNew 單跑
- 10:14–10:18 單跑（`click_away=False` 版）：第 1 次 `SyncPopup fail`（10:16:23 `101623_LvUpFail.png`：仍在前哨基地、彈窗沒開，標題列在點擊後才變黑），第 2 次整條走完 `finish`。
- 判定：點擊前遊戲視窗失焦（前一步 `FrontlineBaseEnterBase` 的 `click_away=True`），第一下只取回焦點。
- 改法：`openPopup` 先點標題列文字（`NikkeTitleBar.png`）取回焦點再點同步器；同時接進主流程取代 `FrontlineBaseLevelUpNew()`。最後版單跑結果見下。

## 2026-12-04 最終交付版單跑（10:22–10:28）
- `FrontlineBaseLevelUpFlowNew_start` 10:25:08 → `unknown stage`（起點不在基地，走 recover）→ `NikkeTitleBar.png` Found 10:26:21 → `1777956425943` 10:26:22 → `1753454523555` 10:26:26 → `1777959787193` 10:26:33 → `1777959815126` 10:26:49 → `finish` 10:28:44；本輪無 `_LvUpFail`；ExitAPP 後鎖 10:28:52 刪除；單跑行已拔，與單跑前副本相同。
- 確認依據是 log 與樣板命中；流程成功後沒有另存畫面。
- 前一版失敗截圖：`\192.168.14.14\OldData\00 Old Game Log\Record\Detail\20261204_101623_LvUpFail.png`。
- 下一步：規則 11 晉升觀察（排程日 log 看 `FrontlineBaseLevelUpFlowNew_finish`）。

## 2026-12-04 晚班
- `FrontlineBaseLevelUpFlowNew_start` 21:10:35 → `_finish` 21:15:16（中間一次 `unknown stage`）。觀察期 1/5。

## 2026-12-05 早晚班
- 早班 07:10:30→07:15:11、晚班 20:13:45→20:18:23，皆 `finish`、無重試（各有一次起始 `unknown stage` 走 recover）。確認依據是 log。
- 觀察期以排程日計：12-04、12-05 共 2/5。
- 同圖 `1753454523555.png` 04:39:38 的一次 Failed 屬循環室，不是本函式，另記 `todo-2026-12-05-recycleroom-elysion-panel-not-open.md`。

## 2026-12-06 /game-log-review
- 早班 06:39:10 start → 06:41:28 `SyncPopup fail`（`064129_FrontlineBaseLe.png`：仍在基地畫面，同步器面板沒開）→ `retry` → 06:41:39～06:41:55 四步跑完 → 06:43:51 `finish`。重試自己救回；升級結果沒有畫面可確認。

## 2026-12-11 /initiative 掃 log（12-05～12-10，NAS＋本機 Nikke log）
- `FrontlineBaseLevelUpFlowNew_start`／`_finish` 每天 2/2；start～finish 區間內 `Failed` 12-05～12-10 每天 0。12-10 早班有 2 次 `_retry`（狀態機重試後 `_finish`）。
- 觀察期計數：12-04（1）、12-05（2）、12-06（3）、12-07（4）、12-08（5）→ 規則 11 的 5 個排程日已滿。
- 區間外的 `Failed: 1753454523555.png`（12-05 1 次、12-08 2 次、12-10 9 次）出現在 `FrontlineBaseRecycleRoom*` 區段（同一張圖被回收室共用），不是本 item 的 LevelUp，另立症狀，不併入本 item。
- 晉升三件事（舊版移除、正名、拿掉測試內容）要動 Nikke.py，尚未做。

觀察檢查：起算=2026-12-04 天數=5 事件=FrontlineBaseLevelUpFlowNew_finish

## 2026-12-11 晉升收尾（/game-fix --all）
觀察期 5/5 已滿，已晉升：舊版移除（前線基地舊版兩支）、New 正名（函式名與 log 標籤去掉 New／FlowNew，事件改為去掉 New 後的名稱）、測試備註拿掉。最終版單跑 23:10–23:29（PVPSpecial battle 1/2、FrontlineBaseLevelUp finish、RemotePrep done、BalalinkLogin avatar not found、ExitAPP、鎖已放）。
