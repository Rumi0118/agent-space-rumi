# F9 — 09-07 `LimitEvent` 期間連續 pic_click Failed + `No reward`

**狀態**：已完成（accept）
**發現日期**：2026-09-07（2026-09-08 結案，2026-09-08 session 4 措辭修正）

## 內容（原 `RESUME.md` F9 逐字保留，含結案推導與措辭修正說明）

GF2 log 2026-09-07 08:10~08:17：`LimitEvent_Start`（08:12:20）前後出現 5 次 `[pic_click][wait] Failed`（3 次在 08:10:44~08:11:43，其實在 Guild 階段、`LimitEvent_Start` 之前；2 次在 08:16:57~08:17:19，`LimitEvent` 內），中間夾一次 `EnterPage_WhileForceBreak`（08:16:46），最終 `LimitEvent_No reward`（08:17:41）。使用者原話：「還有一些找不到圖的部分，需要檢查這個部分會不會影響到運作」。

**09-08 補查結案**：用 `game-log-query.ps1` 對照同一天晚上那輪（21:37 LimitEvent_Start → 21:39 `Frontline pushing deployment`，無 `No reward` 分支）與隔天 09-08 那輪（06:33 LimitEvent_Start → 06:36 `Get frontline pushing reward`），兩輪的 `pic_click` 皆零 Failed、`GF2_End` 正常結束。**這裡能確認的只到「log 顯示流程走到 `No reward`/其他分支，且沒有 pic_click Failed 卡住」**——`Get reward`/`Frontline pushing deployment` 這幾行本身也是 log 文字，不是遊戲畫面上道具數量／活動進度真的增加的證據，沒有等效截圖佐證，依 `agent/AGENT.md` §硬性規則7 不能寫成「確認拿到獎勵」。可確認的結論縮小為：08:10~08:17 那批 pic_click Failed **只出現一次、同一天稍晚與隔天同一分支都不再重現**，加上 `WhileForceBreak` 緊跟在後、`GF2_End` 仍正常收尾 → 判定是**單次自癒的暫時性卡頓**，不是圖片過期或改版（過期會每輪必重現，如 [[todo-f3-special-event-dates]] 那樣），與 F3 無關。運作影響僅止於「log 顯示」該次 LimitEvent 走了 No reward 分支，是否真的少拿到獎勵、要不要在意，仍未經畫面驗證。

**disposition**：accept——單次暫時性事件、非缺陷的判斷成立；但「有無實際少拿獎勵」未經畫面驗證，僅是次要且低風險的殘留問號，不影響本次 disposition。若之後 LimitEvent 重複出現同一組 Failed 圖或 No reward，才需重開 finding 查是否轉為 F3 型過期問題。

## 方法論副產品

- 09-08 查 F9 時發現 `game-log-query.ps1` 的 `$NOT_FOUND_NOISE_PATTERN` regex 少算了 `wait` 方法的 `[pic_click][wait][HH:MM:SS] Failed:` 格式（方法名後多一組時間戳記中括號），導致 `summary`/`errors` 的「找不到雜訊」計數會少算（09-07 手動 `search` 到 6 筆 `pic_click` Failed，但 `summary` 回報該日 noise 為 0）。**不影響「真正 error」計數**。這支 script 不屬於 gf2 專案（跨 Nikke/PokeCard/GF2 共用），已用 `spawn_task` 開一張獨立卡片交給背景 session 處理，本專案不動手改。
