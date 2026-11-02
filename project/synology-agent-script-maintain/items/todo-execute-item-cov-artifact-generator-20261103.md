# execute-item 每個 branch 都手寫 gencov 腳本，把 coverage id 包成既有測試

- 建立：2026-11-03（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-02～03 跑 agent-workspace item `todo-project-run-guide-agents-to-done-20261102` 時，b4、b5 每個 branch 進 execute-item verify 前，coverage pass 都會為被觸及資產的 README bullet 產生一批 cov id（例如 b5 有 `cov-project-run-0..15`、`cov-execute-item-0..17`、`cov-gate-0..8`、`cov-asset-set-*`）。每一段都在本機手寫一支 `gencov_bN.py`（b5 版在 `C:/tmp/gd1102/gencov_b5.py`），把每個 cov id 寫成 `~/.claude/executions/cov-artifacts/<execution_id>/<cov-id>.ps1`，內容固定是：

1. 對每個 cov id，到 `agent-framework/skills/*/tests/self/<cov-id>.ps1` 找既有同名測試（可能分散在多個 skill 的 tests/self，例如 `cov-asset-set-*` 同時在 asset-set 與 project-run 底下）。
2. 找到就產生一個 wrapper：逐一 `& powershell -NoProfile -ExecutionPolicy Bypass -File <test>`，任一非 0 則 exit 1。
3. 前一個 execution 已有的 artifact（例如 b4 的 `cov-execute-item-16/17`）原樣複製。

只有「沒有既有測試」的少數 id（b5 為 `cov-gate-8`、`cov-asset-set-38/41/42/43`）需要 LLM 寫新斷言；其餘都是機械動作，每段重寫一次耗 token。

## 建議下一步

做成 execute-item 或 synology-agent-script 的一支腳本：輸入 execution context json（`~/.claude/executions/<id>.json`）、framework clone 路徑、可選的「沿用前一個 execution id」，對 context 內每個 cov id 自動產生 wrapper artifact，並輸出「找不到既有測試」的 id 清單，交給 agent 只補這幾支。是否動手、放在哪個資產，由使用者另行裁示（本項只記錄這個固定動作存在）。
