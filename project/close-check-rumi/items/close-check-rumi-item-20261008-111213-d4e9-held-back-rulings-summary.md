# item：尚待使用者裁示的既有項目彙整（本輪未動）

**優先權**：低

## 現象

本 session 在 synology-agent-script-maintain 專案中，只處理了「archive-move 設定缺欄位」一項。該專案 STATE.md 仍有多項 todo（36 項）未動，其中包括 `local-file-delete-capability`、B 類候選、部分完成項目，以及未執行的 `todo-out-of-scope-items-move-to-owner-projects`，都需要裁示才能前進。

## 為什麼 agent 不能直接處理

這些項目要先決定範圍或能力邊界（例如是否讓 agent 具備本地檔案刪除能力），屬使用者裁示；本 command 結束後使用者不會回覆，所以只能落檔。

## 建議下一步

下次 `/project-run synology-agent-script-maintain` 時從 `project/synology-agent-script-maintain/STATE.md` 的 todo 表挑選，遇到上述項目先用 AskUserQuestion 逐項裁示。
