# 本輪收尾：NAS agent-workspace 仍有 synocam／jenkins-maintain 他人 WIP（15:02 仍在更新），未納入同步

## 現象
- 2026-10-22 15:05 收尾步驟 2：agent-workspace NAS 與上游同為 `cda5591e`，本機無 clone；工作樹有他人未提交內容，本輪全部跳過（不 commit／stash／checkout／pull --rebase），該 repo 計「有他人 WIP，未完全同步」。
- 檔案與最後修改時間（NAS `ls`，查詢時刻 15:05）：
  - M `synocam/synocam-web-ui-autotest/agent/DECISION.md`（15:02）
  - M `synocam/synocam-web-ui-autotest/runtime/items/test_0009-2026-0916-cross-device-svs-stream-onvif-synocamapierror.md`（15:02）
  - M `synocam/synocam-web-ui-autotest/runtime/round-20261022a/rc/p2-design.md`（15:02）
  - M `.../round-20261022a/rc/p3-SynoCam_web_ui_autotest.config.xml`（15:02）
  - M `.../round-20261022a/rc/p3-diff.patch`（15:02）
  - M `test-environment-maintain/jenkins-maintain/runtime/RESUME.md`（15:02）
  - ?? `.../round-20261022a/REPORT.md`（13:45）、`.../round-20261022b/`（13:41）
- 判斷依據：六個 M 檔的修改時間距查詢只有 3 分鐘，且 `git log` 沒有對應的提交；此批與 [[close-check-rumi-item-20261022-144557-7c41-synocam-agent-triggered-jenkins-build2-and-aw-peer-wip]]、[[close-check-rumi-item-20261022-143800-9a2d-local-space-clone-dirty-29-behind-and-aw-nas-peer-wip]] 列的是同一批，內容仍持續被寫入，判不準視為可能還在寫。
- 同時，NAS 另有一個殘留暫存 worktree `/tmp/sgb-wt-31b657aa7a71`（`sync-upload-ahead -TempWorktree` 的 finally 沒清掉，或是別人發布中的暫存），本 session 未動。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
manual: 這批 WIP 是否寫完需由其 synocam session 確認；/tmp/sgb-wt-* 是否還有發布在跑需對照其 session
```

## 為什麼 agent 不能直接處理
- WIP 屬 synocam 主控／Sonnet session 與 jenkins-maintain session，內容完整性無法確認；強行 commit 會把半寫入內容發布，stash／rebase 會破壞對方工作。
- `/tmp/sgb-wt-*` 可能正被另一個 session 的 `-TempWorktree` 發布使用，刪除會讓其 push 失敗；hook 也不允許遞迴強制刪除。

## 建議下一步
1. 由 synocam 與 jenkins-maintain 各自的 session 完成後 commit／push 自己的 WIP；之後收尾時工作樹乾淨即視為已同步。
2. 確認沒有發布進行中後，用 synology-agent-script 的 `archive-move`（或使用者授權的單檔刪除）清掉 `/tmp/sgb-wt-31b657aa7a71`，並在 `git worktree prune` 之後確認 `git worktree list` 乾淨。
