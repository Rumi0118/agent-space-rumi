# Android「「系統 UI」沒有回應」對話框蓋住遊戲畫面，GFTitle 無法關閉（10-15 04:25~07:47）

**狀態**：待辦（open）——**現象已被截圖證實；對話框出現原因未證實；目前腳本沒有處理它的程式碼**
**發現日期**：2026-10-15（/game-log-review）

## 事實

- 畫面：「認知裂變 I－戰鬥E」成果結算畫面上疊 Android 對話框「「系統 UI」沒有回應」，選項 [關閉應用程式] [等候]（截圖 `GFTitleGFExitGame_0451.png`）。
- Log 時序（`0AutoLog\GirlsFrontline_Oct_15.txt`）：
  - 04:25:07 Mission white 的 RemainCheck 結束（Use Time 85min24sec，tmp 286）；之後沒有新的任務 log。
  - 04:51:17 起 `GFTitleGFExitGame_HHMM` ×15（04:51→07:46，約每 13 分鐘）夾 `ExitGameFail` ×14（04:54→07:35）。
  - 07:46:47 最後一次 `GFTitleGFExitGame` → 07:47:25 `ExitGame end`；07:46 截圖對話框已不在。
  - 07:51:44 `BackToTitle, Use Time: 206min 37sec`，主流程繼續。
- 停滯約 3 小時 22 分（04:25→07:47）；07:47 恢復的原因無證據（有無人為操作未知）。
- `GFTitle()` 的 `PicList` 沒有此對話框的樣板圖（只有 `Apphang.png`→`ApphangCheck.png` 這組，是否與此同一種對話框**未比對**）。

## 不做的推論

- 與 Mission white `RemainCheck` 單次長達 85～131 分（見 `done-mission-white-long-run-and-teamclickfail-0919.md` 10-15 段）、與 Nox 白屏／ExitGameFail（見 `todo-nox-white-screen-exitgamefail-since-1003-1855.md`）是否同因：**無證據，分開記錄**。
- 與 11 隊隊長彈窗（`done-team11-leader-missing-stuck-1009-1052.md`）無關，不同畫面、不同機制。

## 待查（不動手，待使用者裁示）

1. `Apphang.png` 是否就是此對話框（比對樣板圖）；若是，為何 GFTitle 沒點到——是畫面上有對話框時 `ExistclickPicAll` 沒匹配，還是樣板圖不同語系／解析度。
2. 其他日期（10-03 起的白屏 ExitGameFail 日）是否也出現過同一個對話框（翻 `ExitGameFail` 截圖）。

證據：`runtime/evidence/2026-10-15-system-ui-not-responding-0425-0747/`


## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
