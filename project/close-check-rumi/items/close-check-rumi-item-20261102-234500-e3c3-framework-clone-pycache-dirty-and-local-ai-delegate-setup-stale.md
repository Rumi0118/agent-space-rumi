# agent-framework 本機 clone 因 __pycache__ 判 DIRTY、/framework-install 拒絕；local-ai-delegate-setup 為 SETUP_STALE

## 現象

2026-11-02 /close-check-rumi 步驟 4：`/framework-verify` 回 `sync=DIRTY`，原因是 clone 內未追蹤的 `__pycache__`；`/framework-install` 的 `restore-published.ps1` 因此拒絕。部署層 46 項中僅 `local-ai-delegate-setup` 為 `SETUP_STALE`（SKILL 升版後驗證紀錄過期，需執行該 SKILL 自帶設定腳本）。

```reverify
check: git -C C:/Users/User/.claude/agent-framework status --porcelain
still-true-if: contains __pycache__
```

## 為什麼 agent 不能直接處理

`__pycache__` 是否可直接清除、或應由 `.gitignore` 排除，屬 agent-framework 治理資產決策；clean-runtime 只清 hook 日誌。SETUP_STALE 的設定腳本可能涉及金鑰／連線，收尾流程無人可處理 NEEDS_AUTH。

## 建議下一步

以 `/asset-set` 流程在 agent-framework 加 `.gitignore` 排除 `__pycache__`（經 NAS 端發布）；之後跑 `/framework-install`，並處理 `local-ai-delegate-setup`。
