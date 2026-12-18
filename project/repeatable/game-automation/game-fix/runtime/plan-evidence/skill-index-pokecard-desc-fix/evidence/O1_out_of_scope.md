# O1 範圍外發現（disposition 一律 defer，本案不處理）

- OOS-1：`plans/pokecard-selfpvp-optimization.md:66`（`- [ ] game-sikulix-index SKILL 裡 PokeCard 那行有「LimitEndDate 守衛」的錯誤描述…`）是歷史計畫檔內的未勾選待辦 bullet，與本案修正對象同一件事。本案不改該計畫檔；defer。
- OOS-2：Game repo 的 `PokeCard.py` 為 modified（`git -C <Game> status --short -- …/PokeCard.sikuli/` 見 `O1_baseline.txt`，另有 `PokeCard.py.tmp.1092.1e32ba79a4a7`、`PokeCard_probe.py` 等他人暫存／探測檔）。本案對該檔唯讀；他人並行修改若改變 `RunPool`／`RunSelfPVP`，需於 O2 (g)(iii) 以 sha256 對照處理。defer。
- OOS-3：`TODO.md` 其他項目、`game-sikulix-index` 其他列（例如表中他列描述是否過時）本案未逐列核對，不處理。defer。
