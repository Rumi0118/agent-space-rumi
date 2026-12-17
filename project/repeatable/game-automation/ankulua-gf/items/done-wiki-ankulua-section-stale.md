# wiki「Ankulua 系統」段與 live 不符

**狀態**：待辦（open）
**發現日期**：2026-10-01

## 內容

`llm-wiki/wiki/game-automation-system.md:58-62` 寫：GirlsFrontline「狀態：穩定、不再更新，優先權排最後」，Code 路徑只有一行。

live 證據（2026-10-01 校對）：
- `0AutoLog\GirlsFrontline_Oct_01.txt` 最新紀錄 19:02:07，約每 7~8 分鐘一輪 `ExitGame Start/end`（18:46→18:53→19:01）；`GirlsFrontline_Sep_30.txt` 49KB，持續有跑
- Lua 最後修改：`GirlsFrontlineInfoRoom.lua` 05-21、`GirlsFrontlineMoni.lua` 05-29、`Auto1.lua` 05-29（「不再更新」大致屬實，但「不在跑」不成立）

另：`skills/game-sikulix-index/SKILL.md:77` 把 GF Ankulua 標為「Not expanded in this index」，現在有本專案可指過去。

**disposition**：open。

## 待使用者決定

- 要不要更新 wiki 該段（改成「持續執行、程式碼穩定少改」並指向本專案）與 `game-sikulix-index` SKILL 的指標？（走 `wiki-save`／skill 維護流程，不在本專案直接改）

## 2026-12-06 game-fix --all 收尾
- 已修正 `llm-wiki/wiki/game-automation-system.md` 的「Ankulua 系統」段：狀態改為持續維護中、補外層 `Ankulua.py` 5 分鐘復原與專案 STATE.md 指向。狀態：done。
