# TODO — account2 `home` 狀態停滯 20 分鐘後 `home timeout -> recover`，畫面為載入轉圈（2026-10-12 發現）

## 現況（純事實，成因未查證）

2026-10-12 第二個 run（14:56:55–17:06:08，詳細 log `Detail\PokeCard_2026-10-12_Log.txt`，md5 `44f8d48deb55fb0cbe9bb824a2d58279`）：

- account2 狀態序列：`enter`（至 15:42:15 仍有 `Enter_battle fail`／`unknown stage`／`BackTitle ad found` 輪替）→ **15:43:06 起 `home`** → 16:03:10 `account2 home timeout -> recover`（`HOME_TIMEOUT` 20 分鐘）→ `ExitAPP start`／`ExitAPP closeMUMU`／`ExitAPP finish` → `BackTitle recover: close window` → 16:03:46 `EnterGame launching account2` → `RunCMD MuMuNxMain.exe -p jp.pokemon.pokemontcgp -v 1` → 16:06:17 `EnterGame OPEN 151s` → 16:10:38 `enter` → 16:15:30 `battle`。account2 約 27 分鐘沒有進行任何對戰（15:43:06–16:10:38）。account1 同時為 `battle self ready`（等待對手）。
- 截圖 `Detail\155807_BackTitle_timeo.png`（15:58:07，已開檔）：右窗（account2）整個視窗為淺色空白，中央為載入轉圈；左窗（account1）在私人對戰房（密碼已設、「對戰！」亮）。`Detail\160317_P(1785172034659.png`（16:03:17，已開檔）：recover 後 account2 視窗已不存在（桌面可見），為 `ExitAPP closeMUMU` 之後的畫面；該張檔名樣板 `1785172034659.png`（商店 ✕ 標籤）`[wait]` Failed 1 次，為 recover 後的一次探測。
- 這是 `plans/pokecard-backtitle-home-recover-unify` 「`home timeout -> recover` → `close window` → `EnterGame launching` → `EnterGame OPEN`」整條鏈的一次真實完整觀察（`done-backtitle-home-recover-unify.md` 「O3 真實驗證待觀察」所列順序）；第二階 `RebootRemote` 未觸發。

## 與既有 item 的區別（分開記錄，不併案）

- [todo-account2-stuck-on-profile-page-home-loop.md](todo-account2-stuck-on-profile-page-home-loop.md)：停在對手個人檔案頁。本次畫面為載入轉圈。
- [todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md](todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md)：配對錯誤彈窗。本次截圖沒有彈窗。
- [done-dailyget-blank-screen-app-reload.md](done-dailyget-blank-screen-app-reload.md)：`daily_get` 階段視窗空白。本次發生在 `home` 階段，是否同因沒有證據。

## 未查證

15:43:06–15:57 account2 視窗的畫面（只有 15:58 一張截圖）；轉圈出現的起點與原因；`enter` 階段 15:41–15:43 的 `Enter_battle fail` 與之後進入 `home` 的關係。無逐輪截圖，不推論。

## 2026-10-13 另一筆畫面（純記錄，不併成同因）

- 10-13 run 的 `160306_RebootRemote.png`（16:03:06，account1 `home timeout -> recover` 同刻）：account2 視窗全白、無轉圈圖示，account1 在標題畫面。與 10-12 15:58 轉圈截圖是否同型、account2 白畫面持續多久，沒有證據（只有這一張）。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- `home timeout -> recover` 在 11-26～12-14 的每一筆，前 60 行內都有 `recover and retry`（程式刻意重開重試），不是停滯；本項症狀最後發生日 10-12（11-05～11-25 另有 15 筆前面沒有 `recover and retry`，沒逐筆看畫面）。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
