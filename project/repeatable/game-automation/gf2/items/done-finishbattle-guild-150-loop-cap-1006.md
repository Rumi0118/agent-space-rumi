# todo — `FinishBattle()` 公會戰 150 次迴圈上限在 10-06 觸發（`FinishBattle_WhileForceBreak`）

狀態：觀察中（1 筆；公會戰實際耗時分佈已量到，為什麼這次較久沒有證據）
發現日期：2026-10-06（`/game-log-review gf2`）

## 標籤的意義（先回原始碼確認過）

`GF2.py:118-139` `FinishBattle(EnterPic)`：點進戰鬥 → `sleep(25)` → 找 `1753838636249.png` → `sleep(14)` → `while`：`tmp>150` 時 `savelog 'FinishBattle','WhileForceBreak'` 並跳出，否則每圈呼叫 `FinishMission()`，成功就 `savelog 'Mission complete'` 回傳 `"Win"`。`WhileForceBreak` **只在跑滿 150 圈、戰鬥還沒偵測到結束時才印**（不是正常出口），跳出後 `CapturePic("..._FinishBattle Fail")` 並回傳 `"Lose"`。

## 事實（2026-10-06 06:2x 這輪）

- 主 log：06:31:46 `Guild_Start` → 06:33:37 `FinishBattle_Wait mission complete` → **06:35:50 `FinishBattle_WhileForceBreak`**（133 秒）→ 同秒 `Guild_Complete guild daily mission`／`Guild_Guild end`／`LimitEvent_Start` → 06:36:40 `FinishMission_Mission complete`（跳出後約 50 秒）。
- 截圖 `runtime/evidence/2026-10-06-wait-click-fails/063550_FinishBattle Fa.png`：**戰鬥還在進行**——左上「02/06 回合」「擊殺所有敵方單位 8/9」，右上有 3X 加速圖示。
- 這輪後面的 3 場 PVP `FinishBattle` 都正常（37、38、41 秒）。

## 每天 `FinishBattle` 耗時（「Wait mission complete」→「Mission complete」，秒）

每天第 1 筆是公會戰、後面 3 筆是 PVP：

| 日期 | 公會戰 | 之後 3 場 PVP |
|---|---|---|
| 10-01 | 106 | 44、41、40 |
| 10-02 | 115 | 50、37、31 |
| 10-03 | 64 | 39、57（只有 2 筆） |
| 10-04 | 49 | 42、42、44 |
| 10-05 | 51 | 36、36、43 |
| **10-06** | **133（觸發上限）** | 37、38、41 |

公會戰 6 天的耗時 49~115 秒，10-06 是第一次碰到 150 圈（約 133 秒）上限；PVP 場次一律 31~57 秒。

## 不是結論的部分

- 這天公會戰為什麼比前 5 天都久（戰鬥本身較長、加速沒開起來、遠端畫面延遲……）沒有證據。
- 06:36:40 的 `FinishMission_Mission complete` 是不是同一場戰鬥結束，是從時間先後推的，沒有直接證據。
- 跳出後 `Guild()` 立刻印 `Complete guild daily mission`，戰鬥其實還沒結算——公會每日任務有沒有實際完成，沒有畫面證據。

## 下一步

先不動程式。累積幾天樣本，看 150 圈上限會不會經常被公會戰碰到；要不要調整上限屬於新規則，需使用者裁示。

## 2026-10-08 06:2x 第 2 筆（`/game-log-review gf2` 18:5x）

- 主 log：06:22:50 `Guild_Start` → 06:24:41 `FinishBattle_Wait mission complete` → **06:26:53 `FinishBattle_WhileForceBreak`**（132 秒）→ 06:26:54 `Guild_Complete guild daily mission`／`Guild end`／`LimitEvent_Start` → **06:27:44 `FinishMission_Mission complete`**（跳出後約 50 秒）。型態與 10-06 完全同型（133 秒／約 50 秒後）。
- Detail：06:26:53 `FinishMission` 的探測 `1753838850004.png` Not Found；06:27:05 起是 `BackTitle`／`OpenRemote` 的探測序列；06:27:44 `1753838850004.png` Found。呼叫者：`GF2.py:169`（`FinishMission()` 另一個呼叫點，在 `BackTitle` 內）——所以 06:27:44 那次 Found 是 BackTitle 順手點到的，不是 FinishBattle 迴圈。
- 截圖 `062653_FinishBattle Fa.png` 已開圖：**戰鬥還在進行**——左上「02/06 回合」「擊殺所有敵方單位 8/9」、右上 3X 加速圖示。與 10-06 的截圖內容讀起來相同（同一回合數與擊殺數，我沒有逐像素比對）。
- 這輪後面 3 場 PVP 的 `FinishBattle`：Wait→Complete 為 06:35:12→06:35:57（45 秒）、06:43:05→06:43:41（36 秒）、06:45:50→06:46:24（34 秒），皆正常。
- 公會戰耗時表補列：**10-07** 早 06:21:28→06:22:26＝58 秒；中午／晚上輪公會流程各約 57 秒且沒有 `Wait mission complete` 行（走 `Guild daily mission finished already` 分支）。**10-08＝超過 132 秒（觸發上限）**。
- 累計：公會戰觸發 150 圈上限 **2 筆（10-06、10-08）**，兩次都是早上輪，其餘 8 天（10-01～10-07，含 10-07 早）都在 49～115 秒內完成。為什麼這兩天較久仍沒有證據，不編因果。
- 事實層限制：跳出後 `Guild()` 照樣印 `Complete guild daily mission`，公會每日任務有沒有實際完成沒有畫面證據；50 秒後 BackTitle 點到的 `1753838850004.png` 是否為同一場戰鬥結算，是由時間先後推的，沒有直接證據。
- 下一步不變：先不動程式；要不要調整上限屬新規則，需使用者裁示。
## 2026-10-09 13:2x 第 3 個公會戰樣本（`/game-log-review gf2`，早上輪）
- 公會戰：`06:17:55 FinishBattle_Wait mission complete` → `06:19:07 FinishBattle_Mission complete`＝**72 秒**，**沒有** `WhileForceBreak`；之後 3 場 PVP：06:30:19→06:31:03（44 秒）、06:35:19→06:35:54（35 秒）、06:37:56→06:38:26（30 秒）。
- 累計：上限觸發 2 筆（10-06、10-08），其餘早上輪 10-01～10-05、10-07、10-09 皆 49～115 秒完成。事實層限制與下一步不變（不動程式；調整上限屬新規則，需使用者裁示）。

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「全部改成 done，並把舊證據封存到 OldData (Recommended)」：本 item 改名 done-、舊證據依規則 9 封存；再現則重新開案。
