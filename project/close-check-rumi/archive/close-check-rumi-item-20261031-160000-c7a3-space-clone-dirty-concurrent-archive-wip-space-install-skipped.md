# agent-space-rumi 本機 clone 有他 session 未提交的 item 封存異動，space-verify 判 DIRTY、space-install 本輪未執行

## 現象

2026-10-31 /close-check-rumi 步驟 3、5：本機 `C:\Users\User\.claude\agent-space-rumi` 在 `git merge --ff-only origin/master` 快轉到 832cf15 之後，工作區仍有未提交異動，`space-verify` 的 `sync-status.ps1`（帶 `-IgnorePatterns`）回 `DIRTY`，`ensure-hooks.ps1 -Check` 三個 hook 全為 `REGISTERED`（無 STALE）。

- 修改：`project/close-check-rumi/STATE.md`。
- 刪除（tracked）：`items/close-check-rumi-item-20261025-090000-d3f1-...`、`items/close-check-rumi-item-20261030-013000-a1b2-...`、`items/close-check-rumi-item-20261030-114600-b2c4-...` 三檔。
- 未追蹤：`archive/dropped-` 開頭的同名三檔、`evidence/fw-local-queue-dirty-20261031.patch`、`items/...151500-b4e1-fw-local-clone-local-queue-v084-...md`。
- 這些異動不是本 session 產生的：形態是另一個併發 /close-check-rumi session 在本機 clone 內直接做重驗封存（`items/` → `archive/dropped-`），尚未經 NAS 端 commit／push。依步驟 3「他人併發未提交內容一律不碰」，本輪未 stash、checkout、還原，也未對該 clone 跑 `/space-install`（install 會對 DIRTY 拒絕，或需 restore 而覆蓋對方異動）。

```reverify
check: git -C C:/Users/User/.claude/agent-space-rumi status --porcelain
still-true-if: contains project/close-check-rumi
```

## 為什麼 agent 不能直接處理

- 本機 clone 是唯讀鏡像，無法直接 push；封存應在 NAS 端 `git mv`＋commit。
- 作者 session 是否已結束、異動是否完整無法判定，強制還原會丟掉對方的封存工作。

## 建議下一步

1. 對方 session 結束後，確認三個 `dropped-` 檔與 `STATE.md` 內容完整，經 NAS 端 `sync-upload-ahead`（TempWorktree）發布封存與 STATE 變更（刪除舊路徑＋新增新路徑同一次 `-Paths`／file map 送出）。
2. 發布後本機 `git checkout -- project/close-check-rumi` 清掉殘留未追蹤重複檔（先確認與 origin 內容一致），`fetch` + `merge --ff-only`。
3. 重跑 `/space-verify`；為 `OK` 才算結案，不為 `OK` 再跑 `/space-install`。
