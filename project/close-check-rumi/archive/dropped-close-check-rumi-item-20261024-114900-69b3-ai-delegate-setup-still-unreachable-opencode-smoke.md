# local-ai-delegate-setup 仍為 SETUP_STALE：/framework-install 的 smoke 測試失敗，結果為 REFUSED UNREACHABLE（2026-10-24 本輪）

## 現象
/close-check-rumi 步驟 3 /framework-verify：sync 為 `OK`，40 個 manifest 項目都是 OK，只有 `local-ai-delegate-setup` 回報 `SETUP_STALE`。原因是 local-ai-delegate 本 session 升到 v0.9.0（agent-framework `40473a2`），驗證紀錄因此過期。

接著跑 /framework-install（`deploy-item.ps1 -Op create -ItemId local-ai-delegate-setup`），連線和金鑰檢查都通過，但 smoke 用 `opencode/cat-jam-free` 執行時 executor exit 1，腳本回 `REFUSED: UNREACHABLE`。重跑 verify 仍是 `SETUP_STALE`。

同一時間，mac-mini 上的 local-queue worker 用 ollama 模型（qwen3.5-9b-16k）跑 token-saving 的 task，可以正常運作，所以故障只在 opencode 免費模型這條路徑。上一輪 [[merged-close-check-rumi-item-20261024-110759-c1ee-local-aw-clone-diverged-behind697-dirty-and-ai-delegate-setup-unreachable]] 已記過同一個現象，但它的 reverify block 寫的是另一台機器的路徑，在這台機器上跑 reverify 只得到 ERROR，無法重驗；setup 狀態只能用 powershell 查，本項只能人工重驗。

```reverify
manual: setup 狀態要用 powershell 跑 deploy-item.ps1 -Op check -ItemId local-ai-delegate-setup 才看得到（reverify 不允許 powershell）；結果仍為 SETUP_STALE 即成立
```

## 為什麼 agent 不能直接處理
smoke 失敗的是外部免費模型 `opencode/cat-jam-free`。可能是該模型下架、限流，或 opencode 版本有變動，原因在本機與 framework 以外。要換 smoke 模型，就得改 local-ai-delegate 的設定或 SKILL；它是 agent-framework 的治理資產，必須走 /asset-set 加 /execute-division，而且選哪個模型需要使用者裁示。

## 建議下一步
1. 在 executor 機器上手動跑 `opencode run -m opencode/cat-jam-free "hi"`，確認錯誤訊息（模型不存在、限流或驗證失敗）。
2. 如果只是暫時性故障，等一段時間後重跑 /framework-install。成功後 verify 會轉為 OK，本項與 c1ee 即可封存。
3. 如果模型已下架，開 item 把 setup smoke 改用 ollama 模型或其他可用的免費模型，走治理流程修改。

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 在 `C:\Users\Synology` 執行 `deploy-item.ps1 -Op check -ItemId local-ai-delegate-setup` 回 `OK`，delegate setup 無法連線的現象已消失。
