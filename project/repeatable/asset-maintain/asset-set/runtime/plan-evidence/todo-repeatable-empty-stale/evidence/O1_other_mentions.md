# O1 全檔掃描（verification (6)）

命令：`grep -n -i -E 'repeatable|longterm|onetime|三分類|三分法' TODO.md`，全部命中行共 13 行（含本項目區塊內 3 行：677、679、681；其中 679 一行有多處命中，`grep -o` 共 14 處命中）。

| 行號 | 命中字 | 歸屬 | 標記 | 說明 |
|---|---|---|---|---|
| 134 | project/repeatable/game-automation/nikke/it… | 其他 | 佐證 | 引用 nikke 專案路徑，現況存在（70 檔） |
| 299 | project/repeatable/game-automation/pokecard/items/… | 其他 | 佐證 | pokecard 現況存在（102 檔） |
| 313 | project/repeatable/game-automation/pokecard/runtime/RESUME.md | 其他 | 佐證 | 同上 |
| 342 | project/repeatable/game-automation/pokecard 的 agent/AGENT.md | 其他 | 佐證 | 同上 |
| 361 | project/repeatable/game-automation/pokecard/runtime/RESUME.md | 其他 | 佐證 | 同上 |
| 407 | project/repeatable/game-automation/pokecard/runtime/RESUME.md | 其他 | 佐證 | 同上 |
| 427 | project/repeatable/game-automation/pokecard/runtime/RESUME.md | 其他 | 佐證 | 同上 |
| 447 | project/repeatable/game-automation/sikulix-maintain-method/ | 其他 | 佐證 | 現況存在（10 檔） |
| 677 | repeatable | 本項目區塊（第 677–681 行） | — | 標題 |
| 679 | longterm、onetime、repeatable、三分類 | 本項目區塊 | — | Notes，見 O1_claims_audit |
| 681 | 三分法 | 本項目區塊 | — | Notes |
| 760 | project/repeatable/home-assistant/audio-system/agent/PROJECT.md | 其他 | 佐證 | audio-system 現況存在（11 檔） |
| 801 | project\repeatable\entertainment\spotify\runtime\RESUME.md | 其他 | 佐證 | spotify 現況存在（6 檔） |

「其他」全部為對現存 `project/repeatable/...` 主題的路徑引用，沒有任何一行引用 `longterm`／`onetime` 舊路徑，也沒有任何一行假設 repeatable 是空的；全部標為「佐證」，無須建立 finding。這些行本案不動。
