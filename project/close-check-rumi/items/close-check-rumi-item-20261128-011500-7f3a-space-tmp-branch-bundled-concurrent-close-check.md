# agent-space-rumi 暫存分支 tmp-local-5d64 以 bundle 關閉（併發 close-check 造成 rebase 衝突的殘留）

## 現象

2026-11-28 約 01:00～01:15 /close-check-rumi 步驟 6（電腦 10202-DT-007）：

- 本輪 commit `5d64398`（封存 d4a1、新增 b1ca item）上傳時，上游已有另一個同時在跑的 close-check 推上的 `efe0d8f`、`971b10e`（同樣封存了 d4a1，改名為 `archive/done-...d4a1...md`，並新增 9c1e item），rebase 在 `STATE.md` 衝突。
- 以 `git merge origin/master` 解決（STATE 採上游版本，再補 b1ca 索引列；捨棄本輪不帶 `done-` 前綴的 d4a1 重複封存檔，副本在 `C:\ClaudeCode\tmp\.trash\20261128\`），發布為上游 `5eef2921`。
- `git-sync-upload-ahead` 在 rebase 過程留下分支 `tmp-local-5d64`（tip `5d64398`），三層皆有。`branch-absorb.py`：`0% lines=0/2 gone-files=1`（兩行是被上游版本取代的 STATE 列，gone-file 是被捨棄的重複封存檔；b1ca item 本體已在 master）。
- 已以 `git-delete-branches -Bundle` 關閉：bundle `/home/jenkins/git-bundles/agent-space-rumi/tmp-local-5d64-5d64398c0fc7.bundle`，commit `5d64398`，未吸收行數 2；之後 `git-sync-branches` 只剩 master，missing 0／mismatch 0。
- 同一時段另一個 session 在本機 clone 直接提交了 `a335811`（封存 b1ca，理由 framework clone 已對齊；本輪已核實 framework clone 乾淨、與 ecbb3e7 一致），與 [[close-check-rumi-item-20261123-150900-c41e-concurrent-close-check-runs-branch-tug-of-war]] 同型。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-space-rumi/tmp-local-5d64-5d64398c0fc7.bundle
still-true-if: contains tmp-local-5d64
```

## 為什麼 agent 不能直接處理

bundle 只是保存紀錄；是否還需要從 bundle 取回內容、以及要不要避免同一台電腦同時跑兩個 close-check（兩者互相改 STATE、在同一個 clone 提交），屬使用者對工作安排的裁示，agent 不能自行決定刪掉 bundle 或限制其他 session。

## 建議下一步

1. 內容已由上游版本取代，確認後可刪除該 bundle（或保留作為紀錄）。
2. 避免同一台電腦同時開兩個 /close-check-rumi；若需併發，參考 c41e item 的建議。
