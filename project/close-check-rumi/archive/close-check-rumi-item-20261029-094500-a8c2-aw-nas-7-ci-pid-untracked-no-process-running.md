# agent-workspace 有 7 個 synocam runtime `ci.pid` 未追蹤檔，CI 程序已不在跑，本輪步驟 2 仍跳過未清

## 現象
- 2026-10-29 09:43 `/close-check-rumi` 步驟 2：NAS `agent-workspace` 的 HEAD 與上游一致、無未推送 commit，`git status` 只剩 7 個未追蹤檔，全是 `synocam/synocam-web-ui-autotest/runtime/round-<日期>/ci.pid`：`round-20261027a`、`round-20261028a`、`b`、`c`、`d`、`e`、`g`。
- 最後修改時間 10-27 20:14 到 10-28 18:24，距今都超過 15 小時。NAS 上 `pgrep -af "synoci|watchdog"` 沒有任何 synoci 或 watchdog 程序，只看到查詢自己的 shell。
- 每個檔都只有 5 到 6 位元組（一個 pid 數字）。歸屬依據是目錄名與舊 item [[close-check-rumi-item-20261028-104611-6704-synocam-p3-ci-run52-live-wip]] 所記的 phase3 CI 流程。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: contains ci.pid
```

## 為什麼 agent 不能直接處理
- 步驟 2 規定他人併發未提交內容一律不碰，歸屬只能由目錄名推定。這幾輪是跑 phase3 CI 的 session 留下的，本 session 無法確認它已完全結束。
- 沒有程序在跑，但這只是現況觀察，不是該 session 的收尾確認。

## 建議下一步
1. 負責 `todo-phase3-fix-failing` 的 session 收尾時，把 7 個 `ci.pid` 刪除（零價值暫存），並在 CI 腳本結束時自行清除 pid 檔，避免每輪都留一個。
2. 刪除並發布後，下一次 `/close-check-rumi` 的 reverify 會回報 RESOLVED，屆時一併封存本 item 與 [[close-check-rumi-item-20261028-104611-6704-synocam-p3-ci-run52-live-wip]]。

## 2026-10-29 12:17 追加（/close-check-rumi 步驟 3）

- 未追蹤檔增加：除原 7 個 `ci.pid` 外，又多 `round-20261029a/ci.pid`、`round-20261029b/ci.pid`，以及整個 `round-20261029c/`（內含 `ci.pid`、`rc/`、`synoci_run61.log`、`watchdog.log`）。
- `round-20261029c/` 有 run61 的 log，可能是正在跑的 CI；本輪無法確認已結束，照「他人併發未提交內容一律不碰」跳過，不 commit、不刪。
- NAS 主樹本輪已 `merge-ff` 到上游 `a1cebb7`，除上述未追蹤檔外與上游一致。

## 2026-10-29 22:40 追加（10401-DT-010 /close-check-rumi 步驟 3）

- 未追蹤檔再增加：`round-20261027a`～`round-20261029b` 共 9 個 `ci.pid`，加上整個 `round-20261029c/` 與新出現的整個 `round-20261029d/`。`round-20261029d/` 是本輪新出現的，可能仍在跑，照「他人併發未提交內容一律不碰」跳過。
- NAS 主樹本輪已 `merge-ff` 到上游 `231ac359`，untracked 檔未受影響；除上述檔案外與上游一致。
