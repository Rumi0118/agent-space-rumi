# local-ai-delegate-setup 本輪 install 後仍為 SETUP_STALE：smoke 用 opencode/cat-jam-free 仍失敗（2026-10-24 12:06 本輪）

## 現象
/close-check-rumi 本輪步驟 3：agent-framework NAS 端落後上游 1 個 commit（`3c2d78a`），已在 NAS 端 `merge --ff-only`、本機 clone 也快轉後，`/framework-verify` 的同步層為 `OK`，部署層有 3 項非 OK：`local-item-command`（MISMATCH）、`claude-md-local-ai-delegate`（MISMATCH）、`local-ai-delegate-setup`（SETUP_STALE）。

跑 `/framework-install`：前兩項 `-Op create` 後 check 為 OK；`local-ai-delegate-setup` 連線 `snq@10.17.54.20` 成功，但 smoke 回 `RESULT FAIL task=setup-smoke model=opencode/cat-jam-free reason=executor exit code 1`，腳本回 `REFUSED: UNREACHABLE`，check 仍是 `SETUP_STALE`。與 [[dropped-close-check-rumi-item-20261024-114900-69b3-ai-delegate-setup-still-unreachable-opencode-smoke]] 是同一現象，數小時後重試仍失敗，表示不是暫時性故障。

```reverify
manual: 用 powershell 跑 deploy-item.ps1 -Op check -ItemId local-ai-delegate-setup（reverify 不允許 powershell），結果仍為 SETUP_STALE 即成立
```

## 為什麼 agent 不能直接處理
smoke 失敗的是外部免費模型 opencode/cat-jam-free，原因（下架、限流、opencode 版本變動）在本機與 framework 之外；要換 smoke 模型必須改 local-ai-delegate 的 SKILL／設定，屬 agent-framework 治理資產，需走 asset-set 流程並由使用者裁示。

## 建議下一步
1. 在 executor 機器手動跑 `opencode run -m opencode/cat-jam-free "hi"` 取得實際錯誤訊息。
2. 若模型已下架（兩次間隔數小時仍失敗，傾向此情況），開治理 item 把 setup smoke 改用 ollama 模型（同一 worker 的 qwen3.5-9b-16k 已正常運作）。
3. 修好後重跑 `/framework-install`，verify 轉 OK 即可同時封存本項與 69b3、c1ee。

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 在 `C:\Users\Synology` 執行 `deploy-item.ps1 -Op check -ItemId local-ai-delegate-setup` 回 `OK`，delegate setup 無法連線的現象已消失。
