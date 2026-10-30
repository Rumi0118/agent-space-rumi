# 執行端（Mac mini）殘留卡住的 opencode run 孤兒行程，未經同意未清除

## 現象

2026-10-30 調查 `local-ai-delegate-setup` 回 `UNREACHABLE` 的根因時，在執行端 `snq@10.17.54.20`（opencode 1.19.0）看到幾組卡住的 `opencode run` 行程，例如 pid 54670/54671、56193/56194。它們使用 `opencode/big-pickle`，啟動時間大約是 20 小時前。big-pickle 的免費額度用完後，opencode 不會報錯，而是一直卡住，所以這些行程從未結束。

同一天另外跑過幾輪 PONG 實測，用 `perl -e 'alarm 90; exec @ARGV'` 限時，也可能留下逾時沒收乾淨的子行程。

```reverify
manual: needs ssh — ssh snq@10.17.54.20 'ps -axo pid,etime,command | grep "[o]pencode run"'，看 pid 54670/54671/56193/56194 或其他 etime 超過數小時的 opencode run 是否仍在
```

## 為什麼 agent 不能直接處理

這些行程在共用的執行端上。對其他機器上的行程送 kill 屬於不可逆動作，而且無法百分之百確認它們不是其他 client 正在跑的委派工作，所以 session 中已明確保留，必須等使用者同意才清除。收尾時沒有人能確認。

## 建議下一步

1. 使用者同意後，在執行端用 `ps -axo pid,etime,command | grep "[o]pencode run"` 列出 etime 超過 1 小時的 `opencode run`。
2. 核對它們都不是目前 ollama 鎖持有者或 batch 中的工作，再 `kill`；不行就 `kill -9`。
3. 長期修法見 `project/synology-agent-script-maintain/items/todo-opencode-free-model-probe-script-20261030.md`：探測腳本逾時時要連同子行程一起結束。
