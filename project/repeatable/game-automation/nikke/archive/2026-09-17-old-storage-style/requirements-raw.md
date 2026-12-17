# requirements-raw — 使用者原始需求（verbatim）

> 逐字保留，不改寫、不摘要。新需求往下 append，標日期。

---

## 2026-08-28 — 專案建立

> 建立一個 long term 的 project
> 叫做 NIKKE 是協助我修改維護遊戲點擊的
> 你先把你知道的資訊跟我校對有沒有問題
> 先讀 WIKI

（Claude 讀完 wiki + `game-sikulix-index` SKILL，並實地掃描 `Nikke.py` 源碼後，提出 A 區源碼實測事實、B 區待確認事實、C 區 3 個源碼發現、D 區 5 處文件互相打架）

## 2026-08-29 — 校對裁決

> D 區以 wiki 為準，先建檔，兩個 bug 記進 RESUME

**解讀**：
- D-1~D-5 全部以 `llm-wiki/wiki/game-automation-system.md` 為準，`game-sikulix-index` SKILL 的架構數字標為過期。
- 「兩個 bug」= C-1（`MissionSpe` 開關被 `def` 覆蓋）與 C-2（`InfinitePassGetCheck` 未定義），**這輪不修**，記入 `runtime/RESUME.md` 待辦。
- C-3（`.skl` 是死檔）使用者未回覆 → 保留為 open finding，不影響建檔。

**結構沿用**：與 `../gf2/` 完全相同的六檔骨架（使用者 2026-08-28 建 GF2 專案時指定）。
