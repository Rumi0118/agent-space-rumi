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

## 2026-11-03 追加
- __pycache__ DIRTY 已清除（移至 C:/ClaudeCode/tmp/.trash/20261102）。
- SETUP_STALE 重跑兩次皆失敗：連線 OK，但 setup-smoke 用 opencode/big-pickle 逾時 180s（182s、185s）。原因在執行端模型回應過慢，非本機設定；建議下一步：換 smoke 模型或調高逾時後重跑 deploy-item.ps1 -Op create -ItemId local-ai-delegate-setup。

## 2026-11-03 追加（/framework-install 重跑）

- deploy-item.ps1 -Op create -ItemId local-ai-delegate-setup 再跑：連線 ok，smoke 仍 timeout 180s，輸出 REFUSED: UNREACHABLE，維持 SETUP_STALE。其餘 manifest 項目皆 OK。
- agent-framework clone 出現 3 個已修改檔 skills/project-run/tests/self/cov-{askuser-hook,run-mark,stop-hook}.ps1（restore-published 判 UNPUBLISHED），mtime 不到 1 分鐘，判定為其他 session 進行中 WIP，未還原、未開側分支，故 sync=DIRTY；該 session 提交後自會消失。
