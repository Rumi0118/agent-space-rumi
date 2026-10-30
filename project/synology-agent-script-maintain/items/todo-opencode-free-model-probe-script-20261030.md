# 執行端 opencode 免費模型可用性探測缺固定腳本，每次由 agent 手拼 ssh 迴圈

**狀態**：待辦
**記錄日期**：2026-10-30
**來源**：`/close-check-rumi` 步驟 1 Intent 2（不需 LLM 介入的固定動作），依「Session 收尾要求」第 1 點立刻記錄；本項只記錄動作存在，動手實作需另行裁示。

## 現象

2026-10-30 的 session 為了決定 `local-ai-delegate` 的 `DELEGATE_MODELS` 預設清單，要知道執行端（`snq@10.17.54.20`，opencode 1.19.0）哪些 opencode 免費模型目前還有額度。因為額度用完的模型不報錯、而是卡住，只能逐一實測。agent 手拼了這串指令：

1. ssh 到執行端跑 `opencode models --refresh`，篩出 `-free` 與 `big-pickle`。
2. 對每個模型在背景跑 `opencode run -m opencode/<model> "Reply with exactly the word PONG"`，用 `perl -e 'alarm 90; exec @ARGV'` 包 90 秒上限，記錄 rc 與秒數。
3. 從輸出判斷誰回了 PONG（rc=0），誰被 alarm 終止（rc=142）。

這次結果：beam-free 3s、flint-40b-free 3s、nemotron-3.5-super-vl-free 4s、deepseek-v4.1-flash-free 7s、glm-5.3-flash-free 9s 回應；big-pickle、mimo-v2.6-flash-free、nemotron-3.5-lightning-free 卡住。這個迴圈跑了不只一次（ssh 中途斷線還得重跑），而且被 alarm 結束的 opencode 會在執行端留下孤兒行程。

## 為什麼 agent 不能直接處理

這是固定、可機械驗收的流程，不需要 LLM 判斷，但目前沒有腳本，所以每次都由 agent 從頭組指令。要把它變成腳本，得改 agent-framework 的 `local-ai-delegate` 治理資產（例如加 `script/probe-free-models.sh`，或給 `setup.sh` 加探測模式），這必須走 /asset-set + /execute-division 並經使用者裁示，agent 在收尾中不能自行改治理資產。

## 建議下一步

在 `local-ai-delegate` 加 `script/probe-free-models.sh`，沿用 `config/defaults.env` 的 host 與金鑰：

- 在執行端列出 opencode 免費模型，每個以固定上限（預設 90 秒）跑 PONG 測試。
- 每個模型輸出一行 `<model> OK|HUNG|ERR <secs>`，最後一行輸出可直接貼進 `DELEGATE_MODELS` 的建議清單（只含 OK、依秒數排序）。
- 逾時時連同子行程一起結束，避免在執行端留下孤兒 `opencode run`。

完成後，`/framework-install` 的 `local-ai-delegate-setup` 出現 UNREACHABLE 時，就能先跑這支腳本判斷是不是額度問題。
