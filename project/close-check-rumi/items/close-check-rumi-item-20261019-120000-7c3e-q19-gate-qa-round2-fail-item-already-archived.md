# project-run 階段 3（state-consistency-orphan-and-dangling-preexisting）總檢查第 2 輪 FAIL，item 卻已先移入 archive；本機 clone 仍分歧

## 現象

1. `project-running-maintain` 的 `archive/done-state-consistency-orphan-and-dangling-preexisting/item.md` 已是 `done-` 且在 archive，STATE 列在已完成索引，但 `/gate-qa` 第 2 輪 Verdict 為 FAIL（qa-15.2、qa-15.5 為 no），依 SKILL §16 不收斂停止，未宣告 DONE。item 內「最終檢查紀錄」已有第 2 輪紀錄與交接建議。
2. 本機 `~/.claude/agent-framework` 有未提交修改且落後 NAS 2 個 commit（NAS HEAD `2416857`），無法快轉；本機 `~/.claude/agent-workspace` 領先 13、落後 185 並有 SPEC 檔未提交修改，無法對齊。與既有 item `close-check-rumi-item-20261018-112100-b7c2-sync-round...` 同一情況，本輪未碰。
3. NAS `agent-workspace` 仍有 synocam `runtime/round-2026101*` 的未提交檔（他人 WIP），本輪未碰，該 repo 以「有他人 WIP，未完全同步」計。

重驗方式：`ls project-running-maintain/archive/ | grep state-consistency-orphan`、讀該 item 的「最終檢查紀錄」是否仍只有 round 1、2；`git -C ~/.claude/agent-framework status -sb`；`nas.sh agent-workspace status`。

## 為什麼 agent 不能直接處理

1. 收尾（§9）是在總檢查前先做的（qa-15.3 需要收尾後的證據），所以 FAIL 時 item 已在 archive；是否要把它搬回 `items/` 以 `todo-` 前綴接續、或留在 archive 並開新 item 重跑，屬流程取捨，SKILL §16 沒寫。
3. 本機 clone 的未提交修改與本機獨有 commit 歸屬不明，依步驟 2 規則不得強制覆蓋；他人 WIP 可能仍在寫。

## 建議下一步

1. 下一次 `/project-run` 接續該 item：以 §15.6 修訂 Contract 標準 5（只比對本 run 動過的列）、補 15.2 的處理後雜湊與路徑清單，用新的 fresh agent 重跑整個總檢查。並請決定 FAIL 時已收尾的 item 該放哪個前綴（另案提給 `project-running-maintain` 作為規則異議）。
2. 本機 clone 兩項沿用 b7c2 item 的建議處理。
3. synocam WIP 待其 session 結束後再同步。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```
