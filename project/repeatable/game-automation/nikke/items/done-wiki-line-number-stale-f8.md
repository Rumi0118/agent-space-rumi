# F8 — llm-wiki 引用的 Nikke.py 行號偏移

**狀態**：wiki 內現況式行號與不成立主張已於工作區更正（未 commit）；歷史紀錄行刻意不改；F7 未處理
**發現日期**：2026-08-29

## 內容（原 `RESUME.md` F8 逐字保留）

`llm-wiki/wiki/game-automation-system.md`：引用的 Nikke.py 行號全部偏移（`InfinitePass` 寫 240 與 262、實際 241；`ExitAPP` 寫 1253、實際 1252；`RecycleRoomUpdateEnter` 寫 519、實際 503）；且「本地重複定義 `ExistClickRandom`」寫成現況，實際是 **2026-07-20 已解決的歷史**。

**disposition**：fix（已由 `agent/PROJECT.md` §3 CODE INDEX 取代；**wiki 本身尚未更正**）（2026-10-14 已於工作區更正，見下方追加段）

## 待使用者決定

- `game-sikulix-index` SKILL 與 wiki 的錯誤要不要一併更正？（跟 [[todo-game-sikulix-index-skill-stale-f7]] 一起評估）

## 2026-10-14 更正記錄（`/project-run`，Contract：`plans/nikke-wiki-line-number-stale-f8/`）

稽核 `game-automation-system.md` 內共 13 筆行號類／現況式引用（6 個 `Nikke.py:N`＋2 條「本地重複定義」主張＋5 筆非 Nikke 行號），逐筆對 live 核對。判定與處置：

**已更正（工作區，未 commit；各只改單行）**
- wiki 行 421：`InfinitePass()` 的 `Nikke.py:240` → `244`（live `^def InfinitePass` 輸出；`InfinitePassGetCheck` live 仍只有呼叫行 249、無 `def`，「呼叫未定義函式」主張仍成立，F2 的 defer 裁示未動）。
- wiki 行 443：`ExitAPP()` 的 `Nikke.py:1253` → `1262`（只換指標與加漂移註記，其後 2026-08-14 的歷史敘述原樣保留）。
- wiki 行 409：「本地重複定義 `ExistClickRandom`…」加註歷史狀態；live 在 `Nikke.sikuli`、`libs`（排除 `_archived`）搜 `ClickRandom` 輸出 0。原句中的 23／226 統計保留。
- wiki 行 412：加註對照規則僅供舊程式碼，live 無本地定義；`delay=2, click_away=True`／`delay=3` 對照保留。僅以空搜尋為證，未對該段行為描述作額外推論。
- frontmatter `updated:` 改為 2026-10-14。

**刻意不改（歷史紀錄，accept）**
- wiki 行 578、580、589（2026-07-27／28 加速計畫敘事：`Nikke.py:519-541`、`569-583`、`519`、`262`）——當時是真的，J3 規定不改。
- 非 Nikke 行號 5 筆（行 261、378、484、492、691）：不在 `Nikke.py` 範圍。

**未處理**：F7（`game-sikulix-index` SKILL）仍待使用者；本次沒有動 `Nikke.py`、`libs/common.py`、SKILL、`agent/PROJECT.md`。修改前全檔副本與 diff 在 `plans/nikke-wiki-line-number-stale-f8/evidence/`。QA 執行後審核結果見該 plan 的 Evidence 段與 PROCESS_LOG。

## 裁示結果（2026-11-06，/game-fix 檢查可收尾 item）
- 使用者原話：「修好他」。
- 事實：10-14 更正的行號又漂移（wiki 寫 InfinitePass 244、ExitAPP 1262；live `grep ^def` 為 247、1556）。
- 已改 `game-automation-system.md` 行 421 → `Nikke.py:247`、行 443 → `Nikke.py:1556`（標 2026-11-06 實測，仍保留「以 grep 為準」提示）。`InfinitePassGetCheck` 仍只有呼叫（:252）無 def，主張成立。
- 歷史敘事行（578、580、589 等）依 J3 不改。待裁示：已裁示。

## 2026-12-04 收尾（/game-fix --all nikke）
11-06 裁示「修好他」已執行，無待辦。結案。
