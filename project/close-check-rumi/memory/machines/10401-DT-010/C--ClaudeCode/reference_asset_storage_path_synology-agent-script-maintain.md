---
name: asset-storage-path-synology-agent-script-maintain
description: synology-agent-script-maintain 專案的目前正確存放位置（agent-space-rumi，非 agent-workspace／非 claude-skills）
metadata:
  node_type: memory
  type: reference
  originSessionId: affcc538-74e7-4fd8-af42-005f6adfb458
  modified: 2026-09-30T14:23:54.700Z
---

`synology-agent-script-maintain` 專案（追蹤本機 agent CLI 工具的待辦與踩雷紀錄）的目前正確
位置是：

```
/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
```

**背景**：2026-09-29 `/close-session-check` 第一次呼叫時使用者原本給的路徑是
`/home/jenkins/claude-skills/02-project/repeatable/asset-maintain/synology-agent-script-maintain`，
中途被使用者明確更正為 `/home/jenkins/agent-workspace/personal/Rumi/synology-agent-script-maintain`
（agent-workspace）。**2026-09-30 `/close-check-rumi` 第十一次執行時再次查證，發現該路徑也已不是
canonical 位置**——實際現行位置在 `agent-space-rumi/project/` 底下（見上方路徑），claude-skills／
agent-workspace 底下的舊目錄可能仍存在但都已非現行位置。這代表此專案的存放位置本身會隨治理結構
調整而搬遷，**每次要寫入前都應該用 `find`/`grep` 先確認當下真實位置，不能直接信任本記憶條目的
路徑字面值一定仍然正確**——本條目已示範過一次自身過期又被更正的案例。

專案內部結構延續既有 index+items 慣例：`STATE.md`（索引表）＋`items/`（待辦全文，todo- 前綴）＋
`archive/`（已完成或封存內容）＋`README.md`／`USER-PROMPT.md`／`CONTRACT-DRAFT.md`／`tests/`。
新事件優先判斷是否屬於既有 `items/*.md` 的同主題延續，若是則用「YYYY-MM-DD 補充」小節附加
記錄（不新開檔案），見 [[feedback_dont_restate_info_already_documented_elsewhere]]、
[[feedback_wrapper_must_cover_agent_needs]] 等既有 consolidation 相關記憶的同一精神。

連線方式同 [[reference_synology_git_connection]]（synology-git-backend 經 Jenkins 中介主機）。
