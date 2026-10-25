# 背景 subagent 派出 reviewer 後常「結束回合等通知」而停擺，需 SendMessage 喚回（project-running-maintain 未記載）

## 現象
- 2026-10-25 執行 project-run 的 tests/self 兩個 item 時，由協調者回報的觀察：背景 subagent 在派出 reviewer（局外審查 agent）後，常直接結束回合、等待完成通知，之後沒有任何動作而停擺，必須由協調者以 `SendMessage` 喚回才會續行。本 session 內 agent 無法重現（agent 未見該停擺實例的原始 transcript），此段屬轉述。
- 本輪查證：`agent-workspace/asset-maintain/project-running-maintain` 的 `STATE.md` 與 `items/` 以 `SendMessage`、`喚回`、`結束回合` 搜尋，只有 SendMessage 替代審核機制與 429 resume 兩類已封存項，沒有「派出 reviewer 後結束回合停擺」這一類；故新開本 item，擁有者專案是 `project-running-maintain`。
- 同日已落地的相關項（不重複記）：`todo-baseline-red-execute-division-selftests-outside-repo-and-content-20261025`（已 BLOCKED）與 `todo-delegation-selftests-targets-not-in-repo-20261025` 皆存在於 `project-running-maintain/items/`。

```reverify
manual: observation about subagent behavior; no mechanical check exists
```

## 為什麼 agent 不能直接處理
- 停擺是 subagent 的回合行為（派出下游 agent 後把「等通知」當成可結束回合的理由），要修需改 project-run／execute-item 的 subagent 提示規則（例如：派出 reviewer 後必須在同一回合內等待結果，不可結束回合），屬於 SKILL 規則修改與取捨，需 `project-running-maintain` 專案走 /project-run 與 gate；本收尾流程無權直接改 SKILL，也沒有該停擺的原始證據可供判斷頻率。

## 建議下一步
- 在 `project-running-maintain` 以 `todo-` item 收納：蒐集 1-2 個停擺實例的 transcript（subagent id、派出 reviewer 的那一步），確認是否普遍；再決定在 subagent 提示加「派出 reviewer 後同回合等待、不得結束回合」的條文，並加測試鎖字串。
- 在該 item 落地後，把本 item 封存並附 `[[...]]` 連結。
- 附帶事實：本機 `~/.claude/agent-workspace` 因 d3f1 所述原因仍無法對齊，本輪另建了一個多餘備份分支 `backup/pre-sync-20261025-233710`（與既有 `backup/pre-sync-20261023-close` 同指向待確認），其去留併入 `close-check-rumi-item-20261025-090000-d3f1-local-aw-clone-ahead13-behind729-spec-dirty-unalignable` 一併裁示（刪分支被 hook 擋下，agent 未動）。
