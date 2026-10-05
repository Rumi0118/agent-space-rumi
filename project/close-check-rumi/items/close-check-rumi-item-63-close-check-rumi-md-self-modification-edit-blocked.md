# item 63：改進 `close-check-rumi.md` 步驟 5/6 收尾措辭的 `Edit` 動作被分類器以「Self-Modification」擋下

來源：使用者本輪請求「協助我改進 /home/jenkins/agent-space-rumi/commands/close-check-rumi.md，讓他可以指示更確實不要讓下一個 session 犯同樣的錯」。已依標準治理流程（`/asset-set` 確認 class=command → `/execute-division` Divide 產出 `target-20261005-close-check-rumi.json` → `/execute-item` design 產出 Execution Context `exec-20261005-close-check-rumi-step6-closeout-guard`，含 3 個手寫 item 與 coverage-pass 自動展開的 78 個 coverage item，共 81 項）推進到 verify 階段，對 item-001／item-002 完成 RED 記錄（`C:\ClaudeCode\tmp\verify-item-001.txt`、`verify-item-002.txt`）後，嘗試實際落筆編輯本機 canonical clone `C:\Users\Synology\.claude\agent-space-rumi\commands\close-check-rumi.md`。

## 現象

1. 兩次 `Edit` 呼叫（步驟 5 結尾補一句「本步驟是任何需要日後人工裁示事項的唯一合法落地機制」；步驟 6 結尾補一段禁止以「待使用者裁示」語氣收尾並要求回報前確認事實已落地）皆被 Claude Code auto mode 分類器以 `[Self-Modification]` 理由擋下，未落地任何位元組。
2. 擬編輯的目標檔案本身就是本 session 正在依循執行的 `/close-check-rumi` command 定義檔——分類器判定「本 session 修改自己正在執行的 command 定義」屬於 self-modification，與一般「編輯其他 governed asset」的擋下理由（如 item 42 的 `Modify Shared Resources`、item 58/59 的合併 commit 擋下）不同類。
3. 已完整走過 `/asset-set` + `/execute-division` + `/execute-item`（含 coverage-pass 78 項自動展開）的治理流程，到了最終落筆這一步仍被擋下——代表這個特定目標檔案的擋下原因與「是否走正規治理流程」無關，是檔案本身（本 session 的 command 定義檔）觸發的獨立擋下條件。

## 為什麼 agent 不能直接處理

1. 依 `feedback_blocked_command_needs_user_authorization_not_workaround` 規則，分類器擋下是預期中的安全行為，不應換工具、換呼叫方式、分批提交等手法迂迴達成同樣結果。
2. 需要使用者一次性授權（或在設定中針對此檔案路徑新增 Edit 權限規則）才能完成這次編輯；這不是單純的合併衝突或版本落差，而是 self-modification 這個獨立分類的攔截。

## 建議下一步

1. 使用者可選擇：(a) 核准本次具體的兩筆 `Edit` 呼叫；或 (b) 在權限設定中為 `C:\Users\Synology\.claude\agent-space-rumi\commands\close-check-rumi.md`（或整個 `agent-space-rumi/commands/` 目錄）新增 Edit 權限規則，避免往後每次修訂此 command 都重新卡在同一個擋下點。
2. 草擬的實際文字已存在於本 session 對話與 `C:\ClaudeCode\tmp\verify-item-001.txt`／`verify-item-002.txt`（RED 記錄）中，未遺失；授權後可直接套用，不需重新構思措辭。
3. Execution Context `exec-20261005-close-check-rumi-step6-closeout-guard.json`（`~/.claude/executions/`）目前停留在 `DESIGNING`／`current_item: item-001`，81 個 item 均為 `PENDING`，尚未進入 verify 迴圈實際跑分；待授權後再繼續 item-001/002/003 與 78 個 coverage item 的 RED→GREEN。
4. 完成編輯後仍需完成原計畫的三處發布一致性確認（本機 canonical、NAS claude-skills 對應路徑、上游 `git.synology.inc`、本機 runtime 部署副本）。

## 關聯

- 本項與 item 58/59（git commit 被分類器擋下）同屬「分類器擋下、需使用者一次性授權」的模式，但觸發分類（`Self-Modification` vs 推測的 commit-动作本身）不同，供使用者評估分類器行為時一併參考。
