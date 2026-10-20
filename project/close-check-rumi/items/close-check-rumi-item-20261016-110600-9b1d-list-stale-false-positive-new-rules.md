# permission-lifecycle list-stale 把上次每日快照之後才新增的 rule 誤報為 stale

**現象**：2026-10-16 /permissions-organize 執行 `list-stale -Since 20` 時，列出 13 條 stale 候選，但這 13 條都是同日（v1.21.0 收斂 [NO RULE] 時）才 `add-rule` 加入 user-wide 的規則；它們不存在於任何舊快照，是因為「快照早於新增」而非「長期未使用」。本輪人工判斷全部保留（未移除），v1.21.2 command 的計數規則也已明文「list-stale 命中但為快照後新增者判為 keep、不計入處理數」，但腳本本身仍會誤報，每次都要人工比對 rule-log。

重驗方式：`powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action list-stale -Since 20`，再以 `-Action rule-log-tail` 對照：若 stale 清單中仍有「新增時間晚於最新快照」的 rule，現象成立。

**為什麼 agent 不能直接處理**：修正 list-stale 判準（例如排除新增時間晚於最舊比對快照的 rule，或改以 rule-log 新增時間為基準）屬於 governed asset permission-lifecycle 的行為變更，須走 asset-set + execute-division 與版本發布，發布到 agent-space-rumi 時 baseline guard 需使用者授權強制旗標；本輪 /close-check-rumi 使用者不在線、無法授權。

**建議下一步**：開一個 permission-lifecycle 改版項目：list-stale 對「新增時間晚於比對窗口內最舊快照」的 rule 不列為 stale（或另標 `[NEW]`），補 tests/self 迴歸測試，發布 v1.21.3。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```
