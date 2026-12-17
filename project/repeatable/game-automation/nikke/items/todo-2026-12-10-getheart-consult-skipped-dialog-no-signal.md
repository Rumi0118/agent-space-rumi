# 諮詢（GetHeart）十次早上整輪沒跑：指揮中心對話框「進入」按了沒反應，FailStreakBreak 跳過

- 狀態：todo（/game-fix --all 本輪處理）｜建立：2026-12-10｜來源：使用者截圖「諮詢十次也都沒有跑getheart」（諮詢次數 10/10＝今天一次都沒用）

## 證據（12-10 主 log + Detail 截圖）
- 04:21:00 `FrontlineBaseGetHeart_Start` count=0 → 04:24、04:28、05:07 三輪 `GetHeartStep`：`Failed: P(1734404826139.png) 0.9`（先找不到諮詢入口）→ `Failed: 1734404996833.png` → `PeopleCheck fail` → `Failed: 1734405466597.png` → `unknown stage`。
- 05:07:20 `FrontlineBaseGetHeartStep_FailStreakBreak` ＝放棄出口，count 仍 0，當天 10 次諮詢全沒做（規則 10、19：跳過）。
- 截圖 `042344_P(1734404826139.png`、`042406_1734404996833.p.png`：停在「指揮中心」對話框，活動區 `NO SIGNAL`，「進入」鈕可見（N 紅點）但按了沒進去——與 `todo-2026-12-10-recycleroom-template-failures-2h.md` 的同一症狀（各建築「進入」按下無效，04:24–07:30 都有）。
- 同日早上載入慢（05:15–05:27 LOADING 截圖），疑同源：早上遊戲／伺服器連線不穩（NO SIGNAL），未證實。

## 修法方向
- `FailStreakBreak` 不得放棄：改成復原（BackTitleNew／重進）後重試，直到諮詢次數用完；放棄要有「確實沒辦法完成」證據（規則 10），不能用連續失敗次數（原話 2026-12-04）。
- 先處理共因：對話框「進入」按了無效時，判斷是否 NO SIGNAL／載入中，等該狀態結束再按（state flow，規則 18）。
- 與 recycleroom item 合併查共因，但各自驗證（不綁成同一個因，見 feedback_dont_bundle_separate_issues）。

## 2026-12-10 晚間跑結果與修正方向（12-11 02:50 補）
- 晚間正式跑同樣失敗：19:45:54 count=0 → 19:46、19:51、19:52、20:05 四輪 `Failed: 1734404745632.png`／`P(1734404826139.png) 0.9`／`1734404996833.png`／`PeopleCheck fail`，20:06:31 `FailStreakBreak`；使用者 12-11 截圖諮詢次數仍 10/10。
- 12-09 04:53 還有 `GetHeartStep_CountReached`（正常），12-08 前各日 `Failed: 1734404745632`／`P(1734404826139` 都是 0 次 → **12-10 當天起才壞**，不是長期問題。
- 晚間截圖 195037／195115：停在基地地圖、指揮中心圖示反白，沒有對話框；早上 04:23 截圖：指揮中心對話框有「進入」鈕但 NO SIGNAL，樣板 0.90 比不中。兩者症狀不同，需 live 探查（樣板 1734404745632／1734404826139 是否因 12-10 活動換皮失效）。
- 這支 GetHeart 是舊式函式（`FrontlineBaseGetHeartStep`:876，有 `finish + 1` 沒存回的舊 bug＋`FailStreakBreak`）。修法：轉 state flow `FrontlineBaseGetHeartNew`，進入步驟看畫面狀態、失敗就復原後重試，不再 break；樣板若失效重抓。需等鎖空出來、單跑探查。

## 2026-12-11 03:50 更正與新證據（讀 Nikke.py 與 12-10 失敗截圖）
- **更正**：上一段說「這支是舊式函式、要轉 state flow」不對。現役主流程已是 `FrontlineBaseGetHeartNew*`（Nikke.py:955–1108，`FrontlineBaseGetHeartStepNew` 已用 `common.run_flow`）。問題在兩處：
  1. `FrontlineBaseGetHeartEnterList()`（:955）四次 `pic_click(..., method="wait")` 的結果全部忽略、一律 `return True`。入口樣板失敗時 flow 不會進 recover，直接接下一步，結果每圈都是 `Failed: 1734404745632／826139／996833` 連環 fail，再 `PeopleCheck fail`。
  2. 外層 `FrontlineBaseGetHeartNew3` 把「進不去名單」和「名單裡該位妮姬已諮詢過（灰鈕）」都當 fail_streak，`finish+3` 就 `FailStreakBreak` 收手（規則 10／19：出口沒有「確實沒辦法完成」證據）。
- 失敗截圖：
  - 04:23:44（`042344_P(1734404826139.png`）：指揮中心彈窗開著，有「進入」鈕（右上紅 N 徽章），活動區 `NO SIGNAL`；`1734404745632` 沒 fail（已點過進入），14 秒後彈窗仍在 → 進入沒反應。
  - 19:50:52（`195052_P(1734404826139.png`）：基地地圖，沒有彈窗 → 點了 `1734404723933`（指揮中心圖示）後彈窗沒出現或被 click_away 關掉。
- 彈窗現在多了「活動」區（5/5、NO SIGNAL）與「進入」鈕上的 N 徽章，推測 12-10 活動更新改了彈窗；需 live 看彈窗全貌與進入後的畫面才能確認。
- 修法（規則 10／18）：①`EnterList` 改成每步檢查結果，用「看得到諮詢名單（996833）」當到達證據，沒到就回基地重進，不回傳 True；②入口失敗不進 fail_streak，只有「名單裡逐位都灰」這種確實完成不了的證據才算收手依據；③樣板失效就重抓。未動程式，待遠端機鎖空窗單跑探查。

## 2026-12-11 10:15 白天單跑探查（probe14）
- 單跑：BackTitleNew → 基地 → 逐步檢查四個入口樣板（1734404723933／745632／826139(0.90)／1778765419601）。四個白天全部 `exists=True`，進到諮詢名單（996833 看得到），畫面顯示「諮詢次數 10/10」（今天一次都沒諮詢過）。
- 結論：樣板沒失效，白天入口正常；12-10 04:23 的 NO SIGNAL／19:50 沒出現彈窗只在早晚特殊狀態發生，白天重現不了。修法重點維持在程式端：`EnterList` 四步結果被忽略、`FailStreakBreak` 以次數收手（見上一段「更正與新證據」），不是重抓樣板。
- 清理：探查截圖已刪、SINGLERUN 計數 0、鎖已放、無 java。

## 2026-12-14 /game-fix --all
- 04:25～04:46 連續 3 次 `PeopleCheck fail`（count=0）→ 04:46:45 `FailStreakBreak`；同日 10:19 `CountReached`（10/10），當天沒有漏做。
- 放棄出口仍是次數判定（規則 10、19），本輪未改：今天額度已用完，成功路徑與放棄路徑都無法實跑驗證。下一步：挑 count<10 的時段改 `FrontlineBaseGetHeartNew3` 的下一版並單跑。

## 2026-12-15 /game-log-review（早班，只記錄）
- 腳本計數停在 9（`Nikke_FrontlineBaseGetHeartCount`，04:27:57），但遊戲畫面「諮詢次數 0/10」（截圖 043302、044604）＝今天 10 次已用完，腳本少計 1 次（哪一次未查出）。
- 之後 04:28:01 `GetHeartAutoFail`＋連續 `PeopleCheck fail`，湊滿 12 次（finish+3）於 04:30:45 `FailStreakBreak`。
- 預期：晚班計數檔 9<10、`FrontlineBaseGetHeart` 未 lock，會再進名單、再空轉一輪後 `FailStreakBreak`（未觀察，下次 review 核對）。
- 構想（未改碼）：以畫面「諮詢次數 0/10」當「確實沒得做」的證據，看到就 lock 當日並收工，取代靠失敗次數收手。出處：game-fix 規則 10（使用者 2026-12-04「要跳出可以／但是要有 "確實沒辦法完成" 的證據」）。規則 7 兩邊驗：0/10 會略過、n/10（n>0）不會略過。