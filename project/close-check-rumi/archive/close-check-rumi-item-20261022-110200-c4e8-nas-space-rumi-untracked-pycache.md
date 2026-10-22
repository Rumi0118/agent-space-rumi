# NAS 端 agent-space-rumi 有未追蹤的 skill/close-check-rumi-scan/script/__pycache__/

## 現象
- 2026-10-22 收尾時，`/home/jenkins/agent-space-rumi` 的 `git status` 顯示 `?? skill/close-check-rumi-scan/script/__pycache__/`（reverify.py／check_block.py 執行後產生的位元組碼快取），多次收尾都會重現，使收尾的「git status 全乾淨」判定長期有噪音。

```reverify
check: nas git -C /home/jenkins/agent-space-rumi status --short
still-true-if: contains __pycache__
```

## 為什麼 agent 不能直接處理
- 修法是新增 `.gitignore` 或在腳本設 `PYTHONDONTWRITEBYTECODE`，屬 agent-space-rumi 內容變更；本次收尾範圍僅同步與記錄，且不確定是否有其他 session 正在跑腳本，因此未動。

## 建議下一步
- 在 agent-space-rumi 根目錄加 `.gitignore`（`__pycache__/`、`*.pyc`），或在呼叫 reverify.py／check_block.py 的步驟加 `PYTHONDONTWRITEBYTECODE=1`；之後刪除該未追蹤目錄。
