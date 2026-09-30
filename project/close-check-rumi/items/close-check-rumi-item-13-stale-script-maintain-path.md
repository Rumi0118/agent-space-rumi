# item 13：close-check-rumi.md 步驟 1 內的 synology-agent-script-maintain 路徑已過期

## 現象

2026-09-30 第八次執行 `/close-check-rumi` 時，依步驟 1「Session 收尾要求」規則 1 要把 Intent 2
發現的固定動作記錄到 `commands/close-check-rumi.md` 文字上寫的
`/home/jenkins/agent-workspace/personal/Rumi/synology-agent-script-maintain`，實際 `cd` 到這個
路徑失敗（`No such file or directory`）。用 `find -iname '*synology-agent-script-maintain*'`
跨 `agent-workspace`／`agent-space-rumi` 兩個 repo 全域搜尋後，確認這個專案實際現存位置是
`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/`，不是命令文字裡寫的
`agent-workspace/personal/Rumi/` 底下。該專案的 `STATE.md` 歷史記載過 2026-09-04、2026-09-21
兩次改名/搬遷（`synology-git-tools-maintain` -> `synology-agent-workspace-maintain` ->
`synology-agent-script-maintain`，並搬到 `agent-space-rumi` 底下），研判是搬遷後
`close-check-rumi.md` 這份治理文件的路徑文字沒有同步更新造成的落差。

## 為什麼 agent 不能直接處理

`commands/close-check-rumi.md` 是治理資產（command class），依既有規則（governed asset 改動
要走 `/asset-set` + `/execute-division`，不能直接 Edit 完 push；見 memory
`feedback_governed_asset_edit_via_asset_set_execute_division`），內容的結構性修正（路徑更正
屬於文件內容本身的正確性修正，不是單純同步）不應在 `/close-check-rumi` 執行過程中直接動手改，
需要走正式治理流程並經使用者確認新路徑寫法。本輪已依實際現存位置操作（避免因盲從過期文字而
執行失敗），但命令文字本身尚未訂正。

## 建議下一步

比照本專案過往（如 item 11）的做法，用 `/asset-set` + `/execute-division` 流程，把
`commands/close-check-rumi.md` 步驟 1 引用的路徑從
`/home/jenkins/agent-workspace/personal/Rumi/synology-agent-script-maintain` 訂正為
`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，並在同一輪順便確認
是否還有其他治理文件（如其他 command/skill）引用了同一個已過期的舊路徑。
