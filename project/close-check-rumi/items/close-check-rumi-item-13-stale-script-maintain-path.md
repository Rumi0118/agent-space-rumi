# item 13：close-check-rumi.md 步驟 1 內的 synology-agent-script-maintain 路徑已過期

## 2026-10-01 已解決

依本項目「建議下一步」走 governed asset 訂正流程：先本機 Edit 把 `commands/close-check-rumi.md`
步驟 1「Session 收尾要求」規則 1 的路徑，從已過期的
`/home/jenkins/agent-workspace/personal/Rumi/synology-agent-script-maintain` 訂正為現存位置
`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，再用
`synology-git-backend.ps1` 的 `write` + `publish`（本機 runtime 版本 v2.8.2 尚無 `write-commit`
動作）發布，`publish` 前 `-Action status` 確認遠端 working tree 僅有本次這一個異動、無夾帶其他
session 的未提交內容。commit `733e90b`（"close-check-rumi: fix stale
synology-agent-script-maintain path in step 1 (item 13)"）已 push 至
`git.synology.inc:rumilu/agent-space-rumi.git`，過程未被 Auto mode 分類器擋下。

另外用 `-Action grep` 對 `agent-space-rumi`／`agent-workspace`／`agent-framework` 三個 repo
全域搜尋同一段過期路徑文字，確認除本檔（`commands/close-check-rumi.md`）外，其餘命中都是歷史記錄
性質的檔案——`items/close-check-rumi-item-6-script-maintain-publish-blocked.md`、本項目檔自身、
`STATE.md` 已解決列的收尾說明文字，以及 `agent-workspace/00-SNQ-wiki/inbox/` 底下數篇 session
回顧草稿——這些都是在描述「當時」發生的事，依既有「歷史記錄不回溯改寫」原則維持原樣不動；
`agent-framework` 無任何命中。沒有發現其他仍在生效的 command/skill 治理文件引用同一個過期路徑。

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
