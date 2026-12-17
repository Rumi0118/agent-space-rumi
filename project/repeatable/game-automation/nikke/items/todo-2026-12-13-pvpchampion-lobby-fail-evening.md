# 冠軍競技場：晚班進不了冠軍爭霸賽頁籤，重試 10 次約 16 分鐘（2026-12-12 晚）

- 狀態：todo｜建立：2026-12-13 `/game-fix --all nikke`
## 事實
- 12-12 19:02:26 `PVP_Champion` → `enter retry 1..5`、19:10:39 與 19:18:55 兩次 `PVPchampionCheckNew_flow failed 5 tries`（晉級賽、冠軍爭霸賽各一次）。
- Detail log：19:04:20 比中 `1754626062761.png`（ARENA）→ 19:04:35 `Lobby fail`（14 秒內沒看到 `1755568851442.png`）。
- 同日早班 04:5x～05:01 同一步正常。失敗當下沒有截圖。
## 下一步
- 下次出現 `enter retry` 時取得當下畫面（在 `lobby()` 失敗分支補截圖），再判斷樣板或等待哪一個不對。

## 2026-12-13 /game-fix --all
- 早班也發生：05:17～05:32 晉級賽、冠軍爭霸賽各 5 次 `enter retry`，Detail log 10 次 `Lobby fail`。不是只有晚班。
- 已在 `PVPchampionCheckNew` 的 `lobby()` 失敗分支補截圖 `*_PVPchampionLobbyFail`（編譯 OK），下一次排程輪次取得畫面後再決定怎麼改。尚未修。

## 2026-12-14 /game-log-review：根因有畫面證據
- `Detail\070053_PVPchampionLobb.png`：CHAMPION ARENA 卡顯示 **[LOCKED]**。`lobby()` 找不到可進入的卡就回 False，`skip locked` 的判斷寫在後面的 `reward()`，永遠走不到。
- 代價：今早 07:00→07:14 約 14 分（`flow failed 5 tries` ×2）；12-13 重試 20 次。
- 構想（未改碼）：在 `lobby()` 認出 LOCKED 卡就記 `skip locked` 結束（「確實沒辦法完成」的畫面證據，規則 10）。

## 2026-12-14 /game-fix --all：已改、已接主流程
- `PVPchampionCheckNew` 的 `lobby()` 認出上鎖卡（`PVPchampion_arena_locked.png`）即記 `skip locked` 結束。單跑與之後排程輪次（12:42～12:43、13:35～13:36）都是兩場各記一次 `skip locked`，沒有 `enter retry`。
- 未驗證：賽期開放（未上鎖）時照常進場；下次開賽看 log。
