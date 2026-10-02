# item 30：agent-workspace NAS 端另一 session 進行中的未提交異動，擋下 wiki-save 一次性 publish

> 遷移自 `agent-workspace/asset-maintain/close-check-rumi/items/todo-agent-workspace-concurrent-session-dirty-20261001.md`（記錄日期 2026-10-01），依 [[close-check-rumi-item-19-todo-storage-location-split]] 使用者裁示「待辦記錄只保留本專案這一個位置」搬遷至此，內容逐字保留、未摘要簡化。

## 現象

本次 `/close-check-rumi` 步驟 1 疊加規則第二層觸發的 `/wiki-save`，寫入
`00-SNQ-wiki/inbox/session-20261001-110921-close-check-rumi.md` 後嘗試 `publish`，被
`synology-git-backend.ps1` 的 noise 偵測擋下：`agent-workspace` repo 在 NAS working tree 上同時
存在另一 session 未提交的異動（`asset-maintain/agent-workspace-maintain/STATE.md`、
`asset-maintain/agent-workspace-maintain/items/todo-framework-install-missing-05-agents.md`，皆為
modified 未 commit）。改用 `-IgnoreNoise` 只提交自己的 `-Paths` 後，commit 本身成功
（`3478067`），但後續 `pull --rebase origin` 又因 working tree 仍有未提交內容而失敗；最終改走
原生 SSH 直接 `git push origin master`（事先確認本機領先 origin 僅 1 個 commit、無 diverge）完成
推送，全程未觸碰、未 commit、未 stash 那兩個 noise 檔案。這也連帶使 `/close-check-rumi` 步驟 2 對
`agent-workspace` 原本已確認的「三層一致、`git status` 全乾淨」完成條件，在 wiki-save 之後的當下
已不再成立——該兩檔的未提交異動是在本次步驟 2 檢查「之後」才出現的。

## 為什麼 agent 不能直接處理

那兩個檔案是另一個 session 正在進行中、尚未完成的工作，依既有規則（不介入他人進行中的未提交工作，
見個人 MEMORY `feedback_dont_touch_other_sessions_commit`、`feedback_dont_force_push_others_dirty_tree`）
不可自行 commit/stash/捨棄，只能繞過它完成自己該做的部分，不能判斷或裁決對方內容。

## 建議下一步

等該 session 自行完成並 commit 這兩個檔案的異動後，`agent-workspace` 即可恢復三層全乾淨；若使用者
想現在確認內容，可用 `synology-git-backend.ps1 -Action read` 或原生 `git diff` 查看那兩個檔案目前
的未提交差異，判斷是否為已知 session 的正常進行中工作。
