# 2026-10-08 收尾遺留：其他 PC 部署與數項已知未結事項

## 現象

- 本機 PC 已完成 `/framework-install` 與 `/space-install`；其他 3 台 PC 尚未 pull 並執行這兩個 install，因此缺少本輪新增的部署項（含 `/contract-check`）與步驟 5「重驗既有待辦」規則。
- `project/synology-agent-script-maintain/items/todo-permission-lifecycle-audit-merged-source-20260925.md:47` 仍有過時引用。
- ~~`check-remote-sync.tests.ps1` 已知失敗~~（2026-10-08 已解決：synology-agent-script-maintain 的 Tier 1 項目，origin `fc9a20a`；本項不再追蹤）；framework-lifecycle hermetic profile 下有 11 個既有測試失敗。
- f2a6 變更於 e5966fb 修補自相矛盾後沒有再跑 QA subagent；其 execute-target baseline 因 DirectoryNotFoundException 未備份。
- 可能需縮窄 PreToolUse matcher。

重驗方式：各台 PC 執行 `/framework-verify`、`/space-verify` 看是否 OK；對該 todo 檔 `grep -n` 第 47 行引用是否仍指向已不存在路徑；本機跑 `check-remote-sync.tests.ps1` 看 exit code；`git log -- commands/close-check-rumi.md` 看 e5966fb 後是否有 QA 記錄。

## 為什麼 agent 不能直接處理

其他 PC 不在本機，agent 無法操作；其餘各項屬於獨立專案的治理檔或測試修復，需使用者另行裁示範圍與優先序，且本輪使用者已關閉視窗無法回覆。

## 建議下一步

1. 在其他 3 台 PC 執行 `git pull` 後 `/framework-install`、`/space-install`。
2. 把過時引用與兩組失敗測試各開 item 走 `/project-run`。
3. 日後若再修改 `commands/close-check-rumi.md`，順手以 `qa-coverage-verifier` 重跑一次 QA。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: unclear condition
manual: command not allowed
```

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261008-172000-b7e3-leftover-followups.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-b7e3 | delegate/ccr-cls-b7e3/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-b7e3` 已上本地佇列，回收前不要自行製作。
