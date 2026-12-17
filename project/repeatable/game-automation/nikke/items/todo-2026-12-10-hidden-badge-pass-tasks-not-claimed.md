# Pass 通行證（Hidden Badge Pass）任務獎勵沒領

- 狀態：todo｜建立：2026-12-10｜來源：使用者截圖「Pass通行證也沒有領」

## 證據
- 使用者截圖：Hidden Badge Pass（剩 20 天）任務頁有 2 項「領取獎勵」可按（STORY II 通關 1/1、獲得 100 個聖誕節禮物 100/100），還有「全部領取」鈕；RANK 07、120/140。
- 12-10 log：09:26:36 `MissionPass_Start` → 09:26:40 `open pass` → 09:26:51 `claim all` → 09:27:09 `MissionPass_Done`；有跑但沒領乾淨（使用者截圖時仍有可領）。
- 相關：`todo-2026-12-08-multiple-mission-pass-claim.md`（多 pass 逐一領；`MissionPassClaimNew` 已有，Nikke.py ~2078）。

## 待查
- 該 pass 在 09:26 當下任務是否已達成（可能之後才達成，例如聖誕節禮物 100 是後面活動才湊滿）；對照 09:26 的 Detail 截圖，區分「沒領到」與「當時還不能領」。
- 若是領取時序（任務→獎勵順序、全部領取只點一次），修 `MissionPassVisitNew` 的領取步驟為重試到畫面無可領。

## 2026-12-11 02:50 補：晚間跑同樣只領一半，原因初判
- 22:48:09 Start → 22:48:13 開 Mission Pass（Christmas 款，RANK UP 08）領了兩輪 `claim all`；22:49:14 第二次 `open pass`（Hidden Badge Pass）**沒有任何 `claim all`**，22:49:42 `banner cycle done, red dot remains`。使用者 12-11 截圖：Hidden Badge Pass 任務頁 4 項「領取獎勵」未領、獎勵進度 120/140。
- 原因（程式面）：`MissionPassVisitNew` 用 `PassTabReward.png`／`PassTabTask.png`（12-08 12:54 從 Mission Pass 切的小字樣板）認分頁；Hidden Badge Pass 的分頁是深色圓角框（截圖：獎勵灰底、任務黑底），版型不同，`origin()` 認不出來，`pos` 沒設，整段 Task／Reward 被略過，卻沒有 `pass popup not recognized` 紀錄、也沒有 MissionPassUnknown 截圖——行為仍待 live 驗證。
- 修法方向：認分頁改用不依賴主題色的定位（兩種 pass 都有的「全部領取」鈕與右上 X），或為 Hidden Badge Pass 另外切一套樣板；領取後以「任務頁紅點消失」為完成，不以輪播圈數收尾。需單跑探查。

## 2026-12-11 10:23 白天單跑探查（probe15）
- 逐次點橫幅（6 次，每次回轉一格）：六次打開的都是同一個聖誕 Mission Pass（RANK 08、剩 20 天、280/280；「任務」分頁右上角有紅點）。**沒有輪到 Hidden Badge Pass**：橫幅輪播間隔與我「點一次→等→回轉一格」的節奏對不上，不能用固定次數去撞。
- 結論：要探 Hidden Badge Pass 版型，得先讓橫幅停在那一張（辨識橫幅圖、或用大廳右上較穩定的入口），單純重複點不是可靠做法；這一項本輪未完成探查。
- 附帶：聖誕 pass 的「任務」分頁有紅點＝仍有可領任務，現行 `MissionPassVisitNew` 是否有領到要看正式跑 log。

## 2026-12-11 19:35 /game-log-review：晚班同樣沒輪到 Hidden Badge Pass
- 19:06:18 `banner cycle done, red dot remains`，整輪沒有 Hidden Badge 的 `claim all`；原判不變。聖誕 pass 另有「領了兩輪仍可領」的問題，見 `todo-2026-12-11-mission-pass-claimed-twice-tasks-still-claimable.md`。

## 2026-12-11 /game-fix 結論
- 本項 19:05 事件與 `todo-2026-12-11-mission-pass-claimed-twice-tasks-still-claimable.md` 同一成因：Hidden Badge 領完後回轉點擊沒換走橫幅、同張命中 `seen` 被誤判看完，聖誕 pass 沒被開。單跑實證兩個 pass 都能正常領；修法與驗證狀態見該 item。
