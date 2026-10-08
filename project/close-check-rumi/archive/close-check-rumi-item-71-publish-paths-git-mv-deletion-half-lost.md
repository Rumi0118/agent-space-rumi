# item 71：`synology-git-backend publish -Paths` 對「被 git mv 走的舊路徑」會 pathspec 失敗，且省略舊路徑時刪除半邊不進 commit

來源：`/close-check-rumi` 2026-10-06 步驟 1／5，本 session 結案 `asset-maintenance` item 時實際踩到。實際處理待辦已另記到 `synology-agent-script-maintain`（見該專案同日 todo `todo-publish-moved-path-deletion-half-20261006.md`）；本項記錄「為何 agent 不能自行修」。

## 現象

結案時先在 NAS 對 item 資料夾 `git mv items/<d> archive/<d>`，再用 `publish -Paths STATE.md,archive/<d>,items/<d>`：

1. 帶舊路徑 `items/<d>` → `git add (scoped)` 報 `fatal: pathspec ... did not match any files`，整個 publish 失敗。
2. 省略舊路徑 → publish 成功，但 commit 只含新路徑與 STATE.md，已 staged 的刪除半邊留在工作樹成為「D 未提交」，上游同時存在 `items/<d>` 與 `archive/<d>` 兩份。

事後以 `git commit -m ... -- <old path>` + `git push` 補提交才收斂（`eff1f7e`）。

## 為什麼 agent 不能直接處理

這是 `synology-git-backend` 的 publish 邏輯缺陷（共用工具，修改需使用者裁示且屬 script-maintain 範疇）；agent 目前只能用「發布後核對 `git status` 與 `git ls-tree`、必要時手動補提交」繞過。

## 建議下一步

1. 在 `synology-agent-script-maintain` 實作：`-Paths` 中不存在於工作樹、但存在於 index／HEAD 的路徑改用 `git add -A -- <path>`（或 `git rm --cached`）處理；發布後回報任何剩餘 staged 項目。
2. 在修好之前，搬移類操作的收尾 SOP：publish 後必跑 `git status --short` 與 `git ls-tree -r HEAD --name-only | grep <slug>`。
