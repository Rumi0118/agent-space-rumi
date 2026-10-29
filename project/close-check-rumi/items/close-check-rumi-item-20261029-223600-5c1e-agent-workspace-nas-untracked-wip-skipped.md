# agent-workspace NAS 工作樹有 12 個未追蹤項目（`home/` 與 11 個 `ci.pid`），本輪因歸屬不明未處理

## 現象

2026-10-29 22:26 +0800 `/close-check-rumi` 步驟 3：`agent-workspace` 的 NAS 端 HEAD 與上游一致（`4f32806`），但 NAS 工作樹有 12 個未追蹤項目，沒有任何已修改的追蹤檔：

- `home/`（修改時間 2026-10-29 21:23）。內容是 `home/jenkins/agent-workspace/asset-maintain/project-running-maintain/…` 這種把絕對路徑 `/home/jenkins/agent-workspace/...` 當成相對路徑寫進工作樹根目錄的結果，疑似某個 session 的寫入路徑錯誤。
- `synocam/synocam-web-ui-autotest/runtime/round-20261027a` 到 `round-20261029d` 共 11 個 `ci.pid`（內容為舊的 PID，例如 `round-20261029d` 是 `18654`；逐一檢查 `/proc/<pid>`，沒有任何一個還在執行）。這個路徑下的 `ENV.md`、`ISSUES_20260914.md`、`PROCESS_LOG.md` 等已被追蹤，`ci.pid` 沒有被 `.gitignore` 涵蓋。

同一時間 `agent-workspace` 的上游仍在被其他 session 更新（22:24 前後有 `project-running-maintain: record-command CJK item …` 等 commit，剛過 2 分鐘），所以現在有 peer session 在寫這個 repo。

其他三個 repo（`agent-framework`、`agent-knowledge`、`agent-space-rumi`）本機／NAS／上游三層 HEAD 一致、工作樹乾淨。`agent-workspace` 沒有本機 clone，所以只有 NAS↔上游兩層，兩層 HEAD 一致。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 步驟 3 規定他人併發未提交內容一律不碰：有 peer session 正在寫這個 repo，`home/` 的歸屬無法由 `git log` 或 STATE 對應出來，視為可能還在寫；不 commit、不刪、不 stash。
- `ci.pid` 雖然 PID 都已不存在，但它們是 synocam 測試專案的執行期檔案，要決定是加進 `.gitignore`、改由 runner 在結束時刪除，還是清掉，屬該專案維護者的決定，不是收尾流程該動手的。

## 建議下一步

1. 確認 `home/` 是哪個 session 寫的（時間約 2026-10-29 21:23，路徑片段含 `project-running-maintain`）；找到寫入點後修成正確的目標路徑，再刪掉 `home/`。
2. 對 `synocam/synocam-web-ui-autotest/runtime/round-*/ci.pid` 決定處理方式：優先在 `.gitignore` 加 `runtime/round-*/ci.pid`，並讓 CI runner 在結束時清掉 PID 檔，再刪掉現有 11 個。
3. 處理完後確認 `nas git -C /home/jenkins/agent-workspace status --short` 為空，下一輪 `/close-check-rumi` 步驟 3 即不再有「他人 WIP 未完全同步」的註記。
