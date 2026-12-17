# ankulua-gf：Lua 版 `run_flow`（第一次修多步驟函式時做）

## 來源
- 使用者 2026-12-04 答 AskUserQuestion「寫 Lua 版 (建議)」：在新檔案寫小型 `run_flow`，第一次修到多步驟函式時才做；規則 18 與其他遊戲一致。
- 從 game-fix `items/todo-ankulua-gf-handling-integrate-into-game-fix-20261204.md` 搬來（2026-12-11，game-fix 規則 2：歸屬其他專案的部分搬到負責專案）。

## 完成條件
- `/game-fix ankulua-gf <症狀>` 第一次要改多步驟 Lua 函式時，先在新檔案寫 Lua `run_flow`（FLOW＝`{name, check, action}` 加 recover），再用它寫 `XxxNew`。
