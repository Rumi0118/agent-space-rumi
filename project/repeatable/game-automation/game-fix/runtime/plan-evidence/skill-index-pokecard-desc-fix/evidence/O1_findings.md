# O1 findings（2026-10-15）

| id | 內容 | 依據 | disposition |
|---|---|---|---|
| F-1 | `skills/game-sikulix-index/SKILL.md` 第 52 行 PokeCard 列含不存在的 `LimitEndDate` 守衛；應改為經 PokeCard.py 核對的描述並 bump v1.3.5 | c1：`LimitEndDate` 於 Game repo `*.py` 0 命中、git 歷史 `-S` 無 commit、`limit` 22 筆命中經讀碼全為「無關」（相關=0）；c2、c3 皆已證實；c5 版本號規則 | **fix**（進 O2，N＝1） |
| F-2 | TODO 第 123 行「navigation 已並行化（selfpvp_s1~s4）」過時：`PokeCard.py` 無 `handle_selfpvp_s*`（0 命中），`plans/pokecard-selfpvp-s2-fix.md:104` 記載 commit `1e8f64f` 已整個移除 | c4 | **accept**（不採用該句；完成註記中註明未採用） |
| F-3 | TODO 第 124 行「PURPOSE.md 先修正描述」過時：現行 asset-set 無 PURPOSE.md（為 README.md）；`game-sikulix-index/README.md` 無 limit 描述，不需改 | c5 | **accept**（不改 README） |

F-1 成立的三項條件（c1、c2、c3）皆滿足，故可為 fix。
