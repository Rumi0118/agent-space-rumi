# 2026-10-22 14:38 收尾：本機 agent-space-rumi clone DIRTY 且落後 29 commit、NAS agent-workspace 他人 WIP 未納入

## 現象
本輪 `/close-check-rumi`（起因為 project-run 的 `check-state-items-consistency.ps1` 表外列修復，已發布 `aba3d0f`／`d935ba9`）實測：
- 本機 agent-space-rumi clone（`~/.claude/agent-space-rumi`）：0 ahead、落後 `origin/master` 29 commit，`sync-status.ps1` 回 `DIRTY`，`/space-install` 依規則拒絕。未提交／未追蹤共 6 筆，全是 09:42–12:06 的舊修改（非暫存）：`project/close-check-rumi/STATE.md`（M）、`project/synology-agent-script-maintain/STATE.md`（M）、`project/synology-agent-script-maintain/items/todo-sgb-verify-published-shquote-closure-20261021.md`（M）、未追蹤 `project/close-check-rumi/items/close-check-rumi-item-20261022-094500-d3f7-nas-space-rumi-peer-wip-state-and-shquote-item.md`（上游沒有）、未追蹤 `project/synology-agent-script-maintain/items/todo-sgb-fetch-upstream-ref-requires-identity-config-20261022.md`（上游已有）、未追蹤 `project/synology-agent-script-maintain/items/todo-state-pending-rows-outside-pending-table-20261022.md`（舊的平面檔副本，該 item 已轉資料夾並封存）。`ensure-hooks.ps1 -Check`：permission-lifecycle 的三個 hook 皆 REGISTERED。
- NAS agent-workspace（`/home/jenkins/agent-workspace`）：工作樹有他人 WIP，最後修改 13:43（本輪 14:35 檢查，距今約 52 分鐘，`runtime/round-20261022b/` 為新建目錄，判定可能還在寫）。檔案：`synocam/synocam-web-ui-autotest/agent/DECISION.md`、`.../runtime/items/test_0009-2026-0916-cross-device-svs-stream-onvif-synocamapierror.md`、`.../runtime/round-20261022a/rc/p2-design.md`、`.../rc/p3-SynoCam_web_ui_autotest.config.xml`、`.../rc/p3-diff.patch`、`test-environment-maintain/jenkins-maintain/runtime/RESUME.md`（以上 M）、未追蹤 `.../round-20261022a/REPORT.md`、`.../round-20261022b/`。本輪未 pull、未 commit，該 repo 計為「有他人 WIP，未完全同步」。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-space-rumi status --short
still-true-if: nonempty
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
本機 clone 是唯讀鏡像但有未提交內容，規則禁止強制清除或覆蓋，也不能自行 install；其中 d3f7 item 與舊平面檔副本是否仍有價值需要使用者確認（d3f7 item 的重驗條件已不成立，疑已解決，但不是由本輪產生，歸屬仍需確認）。NAS agent-workspace 的 WIP 屬 synocam 測試 session，歸屬可由 `git log` 對應但內容是否完整無法確認，判不準視為可能還在寫，不碰。

## 建議下一步
- 相關既有項目：[[merged-close-check-rumi-item-20261021-173500-e4a7-space-local-clone-dirty-install-refused-and-nas-peer-wip]]、[[merged-close-check-rumi-item-20261020-235000-8c3d-local-space-clone-dirty-blocks-sync]]、[[dropped-close-check-rumi-item-20261022-134921-a1b2-aw-synocam-wip-skipped-and-token-saving-ts-fail]]。
- 使用者決定本機 6 筆舊修改的去留後（確認上游已含或無價值：用 `archive-move` 封存本機檔再還原乾淨），重跑 `/close-check-rumi`，本機 clone `merge --ff-only` 追平 29 commit 並補跑 `/space-install` 與部署層檢查。
- synocam 測試 session 結束後由其自行 commit／push；下一輪收尾 NAS agent-workspace 工作樹乾淨時，`pull --ff-only` 追平上游。
