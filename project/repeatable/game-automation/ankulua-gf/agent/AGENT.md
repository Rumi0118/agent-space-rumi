# AGENT — 新 session 進入點

> 接手 ankulua-gf（舊版少女前線 Ankulua Lua 腳本）時，**這份第一個讀**。

## 1. 讀取順序

1. 本頁（硬性規則）
2. `../STATE.md` — 現況與待辦索引; 流程運作細節（凍結判斷、單跑方法、近期接線的函式）讀 `../runtime/OPERATION-DETAILS.md`
3. 動手改碼前讀 `PROJECT.md`（CODE INDEX、載入鏈、主流程）
4. 遊戲自動化全系統背景：`Skill("game-sikulix-index")`（本專案只在其中一行帶過）

## 2. 動手前必檢

| # | 檢查 | 不通過怎麼辦 |
|---|---|---|
| P1 | 腳本是否正在跑：看 `D:\...\Game\Ankulua\0AutoLog\GirlsFrontline_<Mon>_<DD>.txt` 最前面的時間戳是否仍在更新（新紀錄在最前） | 正在跑就**不要改 Lua**（Dropbox 活資料夾，存檔即生效）；等本輪 `ExitGame end` |
| P2 | `git status`（repo 在 `D:\Dropbox\ImageShare\Dropbox\Game`）有無別人的未 commit 變更 | 只 add 自己動到的檔 |
| P3 | 查 log 用 `work-script/game-log-query`（`-Project GirlsFrontline`） | 不要自己重新摸 log 格式 |

## 3. 硬性規則

1. **禁止 `git add -A` / `git add .`**——work-tree 是活的遊戲資料夾，混有其他遊戲的圖與 `utility$py.class`。
2. **這裡是 Ankulua（Lua），不是 SikuliX（Python）**：`pic_click`、`.skl` 打包、`common.py`、semaphore 的 SikuliX 規則**不適用**；點擊入口是 `GeneralFunction.lua` 的 `ExistClickRandom`／`WaitClickRandom`／`WhileClickRandom`。不要把 GF2／Nikke 的 AGENT 規則直接套過來。
3. **`debugtest()` 內大量註解、`GirlsFrontline()` 內註解掉的舊呼叫、`--[[ ]]` 保留的舊版函式**——先看 `PROJECT.md §6`，別當死碼刪除。
4. **宣稱「修復」「驗證通過」前要有遊戲畫面證據**（截圖／狀態文字），不能只憑 log 有跑到某行（跨全部遊戲腳本適用，見 `commands/game-shared-change-guard.md` §C）。
5. 與排程相關的問題（誰先搶鎖、5 分鐘觸發、Hidden 視窗）→ `../game-scheduler/`，不在本專案處理。
6. **改動要 commit / push 前先問使用者。**
7. wiki 與 live 衝突時以 live 為準（目前已知：wiki 寫「不再更新」，但 log 仍在跑，見 `../items/todo-wiki-ankulua-section-stale.md`）。
8. **改 Lua 的時機**：使用者下 `/game-fix` 就是授權改碼，其他情況只讀碼、查 log、記錄、提規劃（2026-12-09 使用者：「之後的game-fix都可以改」「之後不改程式我會用/game-log-review ，用/game-fix 就是可以改」；通則見 game-fix 規則 6）。
9. 看編隊截圖前先讀 `PROJECT.md §7`：**梯隊 2、10 預期只有隊長一人**，「只剩 Zas M21、其餘空格」是正常，不是失敗證據（我曾因此誤讀兩次）。
10. **2026-10-23 起沒有 git**（使用者已刪除 git 程式；`git` 指令不存在）。P2、規則 1、6 與「commit」相關的步驟暫時失效：不要找 git 替代品、不要重裝；改動文件後在回報註明「無 commit 備份」。`workflow-backup\.git` 資料夾尚在，使用者未說要刪，不要動它。最後一次 commit 是 8f66ef0（10-22 review）。
11. **沒有使用者允許，不准改使用者的程式碼（Lua）**（2026-10-23）。允許的方式見規則 8；要試的東西在原函式以外另建新函式。

## 4. 收工前

- 有進度 → 更新 `../STATE.md`；新 finding → `../items/todo-*.md`
- 本 session 做了什麼 → append `../runtime/PROCESS_LOG.md`
- 新雷 → 寫進 `PROJECT.md §6`
- 使用者新需求 → verbatim append `../USER-PROMPT.md`

## Nox 觀察管道（2026-12-04 實測）
- 抓 GF 畫面可用 `D:\Program Files\Nox\bin\nox_adb.exe -s 127.0.0.1:62001`（screencap，唯讀、不動滑鼠，1280x720 與腳本座標 1:1）。詳見 `items/done-adb-test-channel-for-game-fix.md`。
- 點擊：`adb shell input tap x y` 對 Ankulua 介面、桌面、遊戲內都有效；adb 截圖裁出的圖可直接當 Ankulua 樣板（相似度 0.968）。
- 停腳本：`am force-stop com.appautomatic.ankulua.pro2`（音量下鍵停不掉）；啟動：`am start -n com.appautomatic.ankulua.pro2/com.appautomatic.ankulua.MainActivity`，自動跑 `Auto1.lua`（偶爾停在空白畫面，再停啟一次）。
- 單跑測試（獨立入口，2026-12-08 起，`Auto1.lua` 不含測試掛勾）：Ankulua 資料夾放 `TestRun.lua`（`return { timeout=秒, run=function() ... end }`，`run` 第一步呼叫 `GFInitial()`）；停腳本後把 `/data/data/com.appautomatic.ankulua.pro2/shared_prefs/AnkuLua.xml` 的 `exeFileName` 值由 `Auto1.lua` 改成 `TestMain.lua` 再啟動；log 看 `TestRun Start`／`TestRun End:`／`TestRun Finished`（此時遊戲已關）；跑完**切回 `Auto1.lua`**、移除 `TestRun.lua`、`TestRun_taken.lua`（本機與 `R:\CloudData\ImageShare\Dropbox\Game\Ankulua\` 兩份都要，否則 NAS 同步會拉回；先封存到 OldData 核對後刪）。該 xml 含明文帳密：只 grep `exeFileName`，不印內容；改檔用「sed 到暫存檔再 `cat` 回原檔」保留擁有者。
- Lua 雷：Ankulua 的 `type()` 是「輸入文字」指令，判斷型別要用 `typeOf()`。
- 鎖：手動建的 `RemoteRun_lock.txt` 擋不住排程，game-scheduler 沒看到 `java -r` 就當孤兒鎖清掉。
- GF log 是最新在檔頭（讀開頭，不是 tail）。

## 缺隊長彈窗（2026-12-05 使用者裁示）
「第 N 梯隊沒有分配隊長」彈窗：「要把它改回原本的隊伍內容／我不要用自動編成替代／編出來不是我要的東西」。腳本不得點「自動編成」。

## 單跑注意（2026-12-06）
- 單跑測試檔 TestRun.lua 的 `run` 必須先呼叫 GFInitial()，否則全域變數未初始化。

## 裝備強化：高等級耗材不自動消耗（2026-12-06 使用者裁示）
使用者原話：「裝備強化的提醒可能是提醒耗材等級太高\n高等級的我沒有要自動消耗」。
- 強化確認時跳出的提醒（樣板 `EquipPowerupOver.png`：「當前提供的開發值已遠遠超出最大等級所需開發值，即使如此也要強化嗎？」、`EquipPowerupHigh.png`：「高星級」）＝耗材等級太高。腳本**不得點確認硬強化**，只能取消／換較低等級耗材；現行 `GirlsFrontlineFactory.lua:482-487` 遇到就 break 且不確認，符合此裁示，新版 `GFEquipPowerupNew` 必須保留。
- 這兩個提醒在 12-03～12-06 的 log 沒出現過（`Powerup Source high break`／`over break` 0 筆），12-06 慢的原因另有（詳情彈窗擋住、掉到妖精強化頁），見 item `todo-wait-snapshots-retire-equippowerup-getshared.md`。
- 使用者 2026-12-06：「裝備強化跟妖精強化是不一樣的\n裝備是裝備\n妖精是妖精」。兩者是不同功能，裝備強化流程不得混入妖精強化的操作；停在妖精強化頁只算走錯頁，要回到左側「裝備強化」。

## 跳過／暫緩裁決只算一輪（2026-12-08 使用者）
「任何跳過先不改的裁決／效力都只有一輪喔」。開新一輪時，上一輪「先不改」的項目一律視為待處理。

## 進關卡（2026-12-09）
- `GFCombatEnter*` 是共通函式；改動前先盤點全部呼叫端（使用者 2026-12-08：「進關卡我記得是共通函式／你蒐集完內容再重新給建議」）。
- 使用者「改使用中的四路 (建議)」：`GFCombatEnterNew` 接上普通任務／模擬作戰／後勤支援／白色活動。

