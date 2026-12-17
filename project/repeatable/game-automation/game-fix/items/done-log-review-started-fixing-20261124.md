# todo — /game-log-review 在 nikke 直接動手修（2026-11-24）

## 事實
- 2026-11-24 使用者：「我剛剛在nikke下/game-log-review 然後他就直接修起來了，這不合spec，review應該只有review」。
- SPEC-game-log-review.md 邊界列與 `runtime/LOG_REVIEW_PROCEDURE.md` 第 74 行寫「只查 log、記錄、提構想，不修改程式碼」，但指令本文 2026-11-22 精簡後沒有這句。
- 2026-11-23 加的規則 4 寫「先載入 game-fix 並照做」，可能導致跑進修復流程。
- 已處理（文件層）：指令加「review 只做 review」規則，並限定載入 game-fix 只用來把關建議。

## 不能說
- 不能說規則 4 是主因：沒看那個 nikke session 的 transcript，也可能是精簡時刪掉邊界句造成。
- 不能說已解決：只有文件層，沒重跑 `/game-log-review nikke` 驗證。

## 待處理
- 查那個 nikke session 的 transcript 確認它為什麼動手；重跑 `/game-log-review nikke` 確認只 review。

## 2026-11-27 重跑驗證
- 重跑 `/game-log-review nikke`（載入 rules 1–7）：只讀 log、寫 item／紀錄，沒有動 `.py`，行為符合「review 只做 review」。仍未查原 nikke session 為何動手（transcript 數百 MB，未查）；規則層驗證通過，若再發生再查。

## 2026-12-04 重犯（pokecard review；Pokecard session 回報）
- 使用者原話（在 Pokecard 對話，session `local_10bd2b89…`）：「為什麼我下 review 會開始跑 pokecard」「把你出的錯紀錄給 game-fix session 叫他紀錄成 item 處理」。
- 經過（Pokecard session 自述）：2026-12-03 晚 `/game-log-review pokecard`，在 review 裡用 AskUserQuestion 問「要做晉升收尾嗎？」，使用者選「收尾（建議）」後直接改 `PokeCard.py`（`MailOkDismissNew` 正名、拿掉 4 行 #DBG）並排 live 單跑；使用者沒下 `/game-fix`，也沒重新載入 skill game-fix。
- 影響：單跑 12-04 00:45 拿到鎖接管畫面，Ankulua 被延後。
- 查到的相關事實：`pokecard/STATE.md` 第 196 行仍寫「達標後一次問使用者四件事」，現行 skill game-fix 規則 11 寫的是「驗證完成後做三件事」、沒有要問。不能說這行是本次主因。
- 該次改動的保留／還原、單跑清理由 Pokecard session 處理。

## 2026-12-04 處理
- 漏洞：規則 4 只寫「不修改程式碼」，沒講「review 裡問使用者、拿到答案後能不能動手」「單跑算不算」。
- 已改：`commands/game-log-review.md` 規則 4 補「不跑遊戲腳本；review 中使用者回答了提問，只記進 item，不執行」（`~/.claude` 與 workflow-backup 兩份、SPEC-game-log-review.md、requirements-raw.md 已同步）。
- 確認事件（尚未發生）：下一次 `/game-log-review` 沒有改 `.py`、沒有排單跑；提到可收尾時只記 item。

## 2026-12-04 simply-check
- `simply-1 | no | evidence: C:\Users\Rumi_v4\.claude\commands\game-log-review.md:15; SPEC-game-log-review.md:23; requirements-raw.md:544, 600-603 | deviation: 「晉升收尾也一樣」 is replaceable by deleting it, or merging it into the answered-question clause. Promotion wrap-up changes code and runs scripts, which 「不修改程式碼、不跑遊戲腳本」 already forbids.`
- 2026-12-04 處理：刪掉「晉升收尾也一樣」（指令兩份、SPEC、requirements-raw 處理行、本 item）；「不修改程式碼、不跑遊戲腳本」已涵蓋晉升收尾。

## 2026-12-04 nikke 核對
- 12-04 `/game-log-review nikke` 期間逐字稿沒有改 .py、沒有執行 `Nikke.bat`。通過。

## 2026-12-05 gf2 觀察
- `/game-log-review GF2`：提建議前已載入 game-fix／initiative；全程只讀 log、截圖、程式，只寫 items，沒改程式、沒跑遊戲腳本。建議沒有新增逾時或次數限制。

## 2026-12-05 觀察（`/game-fix --all pokecard`，觀察清單第 5 項）
- pokecard 最近一次 `/game-log-review` 是 12-03 22:25 發出的那次（即上面「12-04 重犯」），本對話到本輪為止沒有更新的一次。pokecard 不能記通過；規則 4 修訂後的確認事件仍待下一次。

## 2026-12-08 pokecard 檢查結果（來源：pokecard `todo-game-fix-rules-observation-check-20261128`）

- 2026-12-07 `/game-log-review pokecard`：只查 log、記錄，沒有改程式碼（通過）。給方案前沒有重新呼叫 game-fix skill；同一對話串 12-06 載入過（未完全通過「給方案前先載入」）。

## 2026-12-11 結案（/initiative 自檢後）
- 修法（review 只 review、不改碼）已是規則：`~/.claude/commands/game-log-review.md:17`（規則 4，出處 2026-11-24 使用者原話）。使用者 12-11：「這些 item 永遠都不可能完成」，等下次行為再觀察沒有觸發者，故以規則在位結案。
