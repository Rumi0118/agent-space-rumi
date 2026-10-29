---
name: feedback-auto-publish-agent-workspace-only
description: 用戶要求 commit/push 時，只有 agent-workspace repo 可直接用 synology-git-backend 執行不必再問；其他 repo 照舊先確認
metadata:
  node_type: memory
  type: feedback
  originSessionId: a7f2881e-da52-4959-a152-bf637c9e97da
  modified: 2026-10-08T08:42:49.177Z
---

用戶明說要求 commit/push 時，對 `/home/jenkins/agent-workspace`（`-RemoteRoot`）直接走 synology-git-backend publish，不要再問「要不要 publish」（2026-10-08）。

**Why:** 用戶被「要不要 publish」的詢問打斷；agent-workspace README 本來就規定新內容要立即 publish。同時用戶強調「只限 agent-workspace」，授權不外溢到其他 repo。

**How to apply:**
- agent-workspace：用戶一提 commit/push 就直接做，做完跑 `verify-published`。
- 其他 repo（claude-skills 遺跡、python-synocamlib/synowebapi/synodeploy 等）：維持先確認；synocam 原始碼 repo 仍禁止 AI commit，見 [[feedback-no-ai-commit-synocam-source-repos]]。
- `-Paths` 要列到檔案層級，列目錄會被 noise-guard 擋。
- 已加 allow 規則（settings.json，限 `-RemoteRoot /home/jenkins/agent-workspace`），並於 2026-10-08 依用戶指示移除 blanket `PowerShell(*)`、`Bash(powershell *)`、`Bash(MSYS_NO_PATHCONV=1 *)`；其他 PowerShell/powershell 呼叫現在會跳提示，屬預期。呼叫 backend 要用規則吻合的格式（`-RemoteRoot` 在 `-Action` 之後的參數中、Bash 版以 `MSYS_NO_PATHCONV=1 powershell -NoProfile -File "…\synology-git-backend.ps1"` 開頭）。
