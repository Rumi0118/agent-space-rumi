# 步驟 4 再次確認：framework 本機 clone DIRTY，/framework-install 拒絕

## 現象

2026-10-30 /close-check-rumi 步驟 4：`sync-status.ps1` 回 `DIRTY`；本機 `agent-framework` clone 已 ff 到 c675e56（與 NAS／上游一致），但仍有 6 個 `skills/local-ai-delegate/*` 修改（README、SKILL、USER-PROMPT、config/defaults.env、script/setup.sh、tests/lib/setup-offline.sh，30+/9-，mtime 今日 11:02），與上游無對應 commit。`clean-runtime.ps1` 清除 0 檔。/framework-install 依規則拒絕，未動任何部署目標。步驟 5 space 側 sync=OK、12 項部署 OK、3 個 hook REGISTERED。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework status --short
still-true-if: contains local-ai-delegate
```

## 為什麼 agent 不能直接處理

本地 clone 是唯讀鏡像，這些修改是他 session 的 local-ai-delegate 內容（見 [[close-check-rumi-item-20261030-112928-0514-local-ai-delegate-v0100-unpublished-framework-clone-dirty]]），不是本 session 寫的；還原或 commit 都會毀掉或越權發布他人成果。

## 建議下一步

由 local-ai-delegate 的修改者經 NAS 端發布這 6 檔（或確認 NAS 已有等價內容後還原本地），再 `fetch`+`merge --ff-only`，重跑 /framework-install。
