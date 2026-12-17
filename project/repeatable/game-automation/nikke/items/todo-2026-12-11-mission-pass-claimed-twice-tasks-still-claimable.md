# Mission Pass（聖誕款）log 顯示領了兩輪，事後任務頁仍有 6 項可領

- 狀態：todo（只記錄，未改碼、未實跑）｜建立：2026-12-11 19:35｜來源：`/game-log-review nikke`，使用者「pass 沒有領」＋截圖（檔案時間 19:32）

## 證據
- 截圖：Mission Pass「聖夜潛行」（剩 20 天、RANK 08、260/280）任務頁，6 項全部達成（模擬室 1/1、妮姬諮詢 3/3、攔截戰 3/3、贈送社交點數 5/5、普通商店 2/2、一舉殲滅 1/1）按鈕仍是「領取獎勵」，任務分頁右上紅點在。
- 主 log 12-11 晚班：19:04:56 Start → 19:05:01 open pass → 19:05:15 `claim all` → 19:05:49 `claim all` → 19:06:18 `banner cycle done, red dot remains` → 19:06:20 Done。
- 時序排除「當時還不能領」：這六項任務的前置功能都在 19:05 之前完成——普通商店 17:58、GetHeart 17:25、模擬室 18:08、攔截戰 18:12。所以 19:05 開 pass 時應已全部可領。
- 截圖（19:32）在晚班主流程結束（19:22:40 `Nikke_End`）之後；其間沒有第二次 Mission Pass。→ log 說領了、畫面卻沒領掉。

## 與既有 item 的區別
- `todo-2026-12-10-hidden-badge-pass-tasks-not-claimed.md`：Hidden Badge Pass 版型認不出、整段被略過（沒有 claim all）。本項是**聖誕 pass 有 claim all 兩次但沒領掉**，症狀不同，分開記。
- 同日 10:23 探查（Hidden Badge item 內）已看到聖誕 pass 任務分頁有紅點、進度 280/280，現在顯示 260/280；數字不一致原因未知。

## 查明（2026-12-11 /game-fix 單跑實證）
- 聖誕 pass 單獨開啟時領取正常：21:34 `open pass` → 任務頁 `claim all`（紅點 (1201,348)、按鈕 (984,902)、狀態 active）→ 獎勵頁 `claim all` → RANK UP 09 → 6 項全部已領取 → `MissionPass_Done`。分頁樣板、紅點與按鈕偏移都正確（下方「待查」第 1、2 點的猜測已排除）。
- 19:05 的兩次 `claim all` 實際是 **Hidden Badge Pass**（大廳橫幅當時是它）的任務頁與獎勵頁（截圖 `190536_MissionPassClai.png` RANK UP 09、`190618_MissionPassDotR.png` 大廳仍是 Hidden Badge）。聖誕 pass 從頭到尾沒被開過（沒有第二個 `open pass`）。
- 回轉圖示點擊本身有效：連點 6 次橫幅每次在聖誕與 Hidden Badge 間切換，1 秒內完成，4 秒內沒有自動輪播；循環只有這兩張。
- 失敗點：Hidden Badge 領完關窗後，回轉點擊沒讓橫幅換走（BackTitleNew 在 19:06:07 記 unknown stage，剛關彈窗時點擊可能被吞），下一圈橫幅仍是 Hidden Badge、命中 `seen` → 誤判整圈看完，`banner cycle done, red dot remains`。「點擊被吞」是推論，未直接拍到。

## 修法（2026-12-11，已改進 Nikke.py `MissionPassClaimNew`）
- 命中 `seen` 時，若別處（回轉圖示）還有紅點，就再點回轉圖示輪一次，最多連續 3 次都沒輪到新橫幅才判「cycle done」；輪到新橫幅就歸零。
- 驗證：改後最終版單跑 `MissionPassClaimNew`（21:44–21:49）無例外、`MissionPass_Start→Done`、ExitAPP 後放鎖；兩個 pass 當時都已領完，所以**輪替重試路徑沒被實際觸發**。
- 狀態：未確認修復。要在排程日出現「兩個 pass 都有可領」時看到 `open pass` 兩次＋`MissionPass_Done`、且無 `banner cycle done, red dot remains` 才算。

觀察檢查：起算=2026-12-12 天數=5 事件=MissionPass_Done

## 舊待查（上面已查明，留作紀錄）
- 兩次 `claim all` 各發生在哪個分頁、點擊後畫面是否真的變化：`ClaimAllNew` 只靠紅點是否消失與按鈕狀態，沒有任務數或「領取獎勵」鈕消失的確認；Detail 資料夾當日沒有 `MissionPass*` 截圖可核。
- 分頁樣板 `PassTabReward.png`／`PassTabTask.png` 是否把「任務／獎勵」認反，或領取鈕座標（`pos` 換算）對不上現在的視窗版面。需單跑探查（走 `/game-fix`），先截圖再點。
- 完成標記建議：以「任務頁無『領取獎勵』鈕／紅點消失」為完成，不以 `claim all` 行數為完成。

## 2026-12-12 /game-log-review（早班）
- 觀察第 1 天：06:44:44 `MissionPass_Start` → `open pass` ×2 → `claim all` ×3 → 06:46:14 `MissionPass_Done`，沒有 `banner cycle done, red dot remains`。
