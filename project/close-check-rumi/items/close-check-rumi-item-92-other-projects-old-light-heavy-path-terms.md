# close-check-rumi-item-92：其他 agent-workspace 專案仍殘留「輕量／重量路徑」舊用語

## 現象

2026-10-08 `/project-run` 完成 `todo-align-plan-qa-failure-handling-with-spec`（agent-framework commit `c02f80d`，SKILL v2.13.0）時，agent-framework 內已全面改用 Tier 1/2/3，並以 `self-test-tier-terminology-guard.ps1` 防回退（豁免僅該測試檔與 `USER-PROMPT.md`）。但該項範圍只涵蓋 agent-framework，agent-workspace 其他專案（例如 `asset-maintain/project-running-maintain` 的歷史 item／archive、其他專案的 README／item）仍可能出現「輕量路徑／重量路徑／light path／heavy path」舊用語。實際出現位置未逐專案盤點。

## 為什麼 agent 不能直接處理

- 其中一部分是歷史紀錄（archive、舊 Session Log），改寫會破壞稽核軌跡，是否該改需要使用者判斷。
- 另一部分若是現行文件，才有必要更新；但哪些專案屬於使用者要求「統一用語」的範圍，使用者沒有明說，agent 不能擅自擴大範圍（該 item 的使用者裁示只到 agent-framework）。

## 建議下一步

先在 agent-workspace 全 repo 搜尋舊用語並分成「現行文件」與「歷史紀錄」兩類清單，交給使用者裁示範圍（建議：現行文件統一為 Tier 1/2/3、歷史紀錄保留原文）。關聯：`project-running-maintain` 的 `archive/done-align-plan-qa-failure-handling-with-spec/item.md`「後續發現」第 2 點。
