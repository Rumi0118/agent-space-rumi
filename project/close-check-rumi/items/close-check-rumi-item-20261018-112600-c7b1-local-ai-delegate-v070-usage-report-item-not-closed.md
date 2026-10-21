# local-ai-delegate v0.7.0（用量報告）已發布，但 token-saving 的 todo 項目尚未更新／結案，且各 PC 尚未全部部署

## 現象

- 2026-10-18 實作 `agent-workspace/asset-maintain/token-saving/items/todo-delegate-usage-report.md`（依使用者指示不走 project-run）：local-ai-delegate v0.7.0 已發布到 agent-framework（`fc1c91a`，NAS 為正本）。每次委派由腳本／執行端機械產出 `delegate-usage.txt`、累積 log 一行、PASS 的 RESULT 行尾 `est-saved=~Ntok`，`batch.sh` 多一行 `USAGE`。離線自測 120 項全過，另在 Mac mini 實機跑過 PASS 與 FAIL 兩條路徑，ollama token 有取到。
- 該項目檔 `todo-delegate-usage-report.md` 仍是 `todo-`，我沒有改名也沒有寫完成紀錄（governed asset 要走 `/asset-set`＋`/execute-division`，不直接 Edit）。
- 本機 `~/.claude/delegate-usage.log` 含實機試跑與失敗路徑驗證的幾行紀錄（非真實委派用量），統計「各台 PC 實際委派量」時要排除。
- 本機 framework 已升到 v0.7.0 並重跑 setup；其他 PC（Windows 另一台、Mac mini 作為 client 的部署）尚未確認已升級；`/framework-verify` 會顯示 `SETUP_STALE`，要各台自己跑 `/framework-install`。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "ls /home/jenkins/agent-workspace/asset-maintain/token-saving/items | grep usage-report"` 仍列出 `todo-delegate-usage-report.md` 即第 2 點成立；`grep -c "" ~/.claude/delegate-usage.log` 與逐行 `task=` 欄位對照出非真實委派行即第 3 點成立。

## 為什麼 agent 不能直接處理

- 項目檔是 governed asset，改狀態／封存要走治理流程；是否算結案（估算準確度、其他 PC 是否真的開始委派）是使用者的價值裁示。
- 累積 log 中哪幾行是試跑雜訊需要人工對照（沒有欄位標記），機械刪除可能誤刪真實用量；log 是各 client 本機檔。
- 其他 PC 的部署只能在該 PC 上執行。

## 建議下一步

1. 新 session：以 `/asset-set`＋`/execute-division` 把 `todo-delegate-usage-report` 寫入完成紀錄（v0.7.0、`fc1c91a`、120 項離線自測、Mac mini PASS／FAIL 實測），再 `rename-then-archive`。
2. 之後觀察一週累積 log，用 `awk` 統計各 client 的委派次數與 `est-saved`，作為 `todo-delegate-zero-real-usage` 的證據。
3. 各 PC 開新 session 時 `/framework-verify`，非 OK 就 `/framework-install`。
4. 給 `delegate.sh` 的試跑加一個 `DELEGATE_USAGE_LOG` 指向暫存檔的說明（SKILL 已有該變數），之後試跑不要污染預設 log。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
check: nas ls /home/jenkins/agent-workspace/asset-maintain/token-saving/items
still-true-if: contains usage-report
manual: unclear condition
manual: command not allowed
```
