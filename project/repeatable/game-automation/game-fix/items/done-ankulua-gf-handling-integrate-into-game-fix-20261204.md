# game-fix：納入 Ankulua（少女前線舊版 Lua）的處理方式

## 使用者要求（2026-12-04 原話）
- 「先建立一個item給game-fix 用來記錄ankulua處理的方式並整合進game-fix，再幫我估量怎麼安排比較不會搞混，我希望以後我還是都會用 /game-log-review 和 /game-fix 處理ankulua」

## 來源
ankulua-gf `items/todo-adb-test-channel-for-game-fix.md`（含使用者原話：用甲、定時跳出接回主流程、沿用既有 `Test` 開關）。

## Ankulua 與現行 game-fix 流程（SikuliX 寫法）的差異
| game-fix | 現行寫法 | Ankulua 對應 | 狀態 |
|---|---|---|---|
| 規則 3 共用檔 | `common.py` | `GeneralFunction.lua`（各 Ankulua 腳本共用） | 待整合 |
| 規則 4 動手前載入 | `game-sikulix-index` | ankulua-gf `agent/AGENT.md` | 待整合 |
| 規則 6 `XxxNew` | 新函式、舊的保留 | 同；沒有許可不改 Lua | 照舊 |
| 規則 18 state flow | `common.run_flow`（Python） | 新檔案寫 Lua 版 `run_flow`，第一次動到多步驟函式時做 | 已裁示（12-04），未實作 |
| 抓圖／手動查流程 | SikuliX 操作螢幕 | Nox `nox_adb`（screencap、點擊、裁圖當樣板） | 已實測（12-04） |
| 步驟 4 單跑 | sop-run-validate 情境 C | `Auto1.lua` 切換點＋`TestRun.lua`＋時限保護，結束接回主流程；用法見 ankulua-gf `agent/AGENT.md`「Nox 觀察管道」 | 已實作並實跑（12-04） |
| 步驟 6A 重複檢查 | `dup-check.ps1 -Path X.py` | 同一支可直接跑 `.lua`；函式名抓不到（`-Function` 不能用）、`--` 註解不會略過 | 已實跑（12-04，GirlsFrontline.lua） |
| 步驟 7／規則 8(c) | `ExitAPP()` 後放鎖 | `GFExitGame()` 後放鎖；開跑前取鎖（規則 8(c)、SPEC-game-fix.md §4） | 收尾關遊戲已實跑；取鎖：手動建的鎖會被 game-scheduler 清掉（12-04 21:43:36），改用持鎖工具，12-05 實測通過 |

## 要做
1. ankulua-gf 先完成可行性實測（adb 點擊、停啟腳本、排程不介入、掛鉤與時限保護）。
2. 實測通過的部分寫成 `skills/game-fix/references/` 的 Ankulua SOP；SKILL.md 指向它（只寫實測到的內容，依規則 1）。
3. 指令對照：`gf`、`ankulua` → `ankulua-gf`；`gf2` → GF2。`/game-fix` 與 `/game-log-review` 同一套。
4. `--all` 與 SPEC-game-fix.md 的專案清單核對 `ankulua-gf`。

## 分工（避免混淆）
- 跨專案的流程與規則：game-fix（本 item、SKILL、references）。
- GF 的事實（路徑、裝置、腳本結構、限制）：ankulua-gf `agent/AGENT.md`。
- GF 的症狀與修改：ankulua-gf `items/`。

## 2026-12-04 裁示
問：Ankulua 用不到 `common.run_flow`，之後 `/game-fix` 修 Ankulua 怎麼處理 state flow？使用者選「寫 Lua 版 (建議)」：在新檔案寫小型 `run_flow`，第一次修到多步驟函式時才做；規則 18 與其他遊戲一致。

## 安排與估量（2026-12-04）
- 指令不變：`/game-log-review gf`、`/game-fix ankulua-gf <症狀>`。
- `commands/game-fix.md` 第 3 行的說明只列 Nikke／GF2／PokeCard，整合時一併補 ankulua-gf（要做 3 的指令對照寫在同一處）。
- 順序：① 可行性實測（M，Ankulua-gf 對話）→ ② 寫 Ankulua SOP＋指令對照（S，Game fix 對話）→ ③ 日常使用；Lua `run_flow`（S）第一次修多步驟函式時做。

## 2026-12-04 simply-check
`simply-1 | no`（獨立唯讀 agent）。沒出處或可取代的 5 項：①「adb 操作不經螢幕鎖」②佔位腳本 ③「等使用者說開始實測／需同意開始」④「SKILL.md 只加一行」⑤「沒實測的不寫進 skill」（與規則 1 重複）。
2026-12-04 已修（要做 1～4 的完成紀錄見下節）：①③④刪除，②併回既有的 `RemoteRun_lock.txt`，⑤併回規則 1。改 Lua／建檔的許可照 ankulua-gf `agent/AGENT.md` 規則 11。

## 2026-12-05 整合完成（使用者：「都做」）
- 要做 1～4 已做：`skills/game-fix/references/sop-ankulua.md`、SKILL.md 指向、`gf`／`ankulua`／`gf2` 指令對照、`--all` 與 SPEC-game-fix 專案清單含 `ankulua-gf`。
- 取鎖：`work-script/sikulix-lock-holder/hold-lock.ps1`。實測 08:57:53 取鎖、09:04:01 放鎖，經過 08:58、09:03 兩次 tick 鎖仍在，09:03 的 Ankulua 排程照常排隊等鎖。
- simply-check：第一次 `no`（三處重複，當天修掉），複驗 `simply-1 | yes`。
- 還沒做到：Lua `run_flow`（第一次修多步驟函式時做）；還沒有實際用 `/game-fix ankulua-gf` 跑過一輪。

## 2026-12-11 結案（`/game-fix --all game-fix`，/initiative 自檢後）
- game-fix 這一側已完成：要做 1～4（sop-ankulua.md、SKILL 指向、指令對照、`--all`／SPEC 專案清單）12-05 完成，simply-check 複驗 `simply-1 | yes`。
- 唯一剩下的 Lua `run_flow` 是使用者 12-04 裁示「第一次修多步驟函式時才做」，屬 ankulua-gf 專案的程式工作，已搬到 `ankulua-gf/items/todo-lua-run-flow-first-multistep-fix-20261211.md`（game-fix 規則 2）。
- 「還沒實際用 `/game-fix ankulua-gf` 跑過一輪」不是本 item 的缺口：那一輪由使用者下 `/game-fix ankulua-gf` 時自然進行，沒有對應的待辦。
