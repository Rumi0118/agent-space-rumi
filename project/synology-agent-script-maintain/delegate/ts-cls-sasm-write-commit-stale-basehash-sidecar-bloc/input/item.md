# 2026-10-25 write-commit：本機檔旁殘留舊 `.basehash` sidecar 時，寫入遠端新路徑被拒

## 現象
- `synology-git-backend.ps1 write-commit` 把本機檔 `item.md` 寫到遠端「不存在的新路徑」時，若本機檔旁留有先前讀同名檔產生的 `item.md.basehash`，會以 `sidecar exists but remote file is gone` 拒絕。刪掉 sidecar 後同一指令成功。
- 另：`verify-published` 在 detached HEAD 的 clone 上失敗（`cannot determine the branch`），需額外帶 `-BranchName master`；錯誤訊息沒提示這是 detached HEAD 造成。
- 本輪（`/project-run` rc56 結案）兩者都踩到，靠手動刪 sidecar、補參數繞過。

```reverify
manual: needs ssh — 需實際對遠端執行 write-commit 才能重現
```

## 為什麼 agent 不能直接處理
修的是共用 backend（`synology-git-backend` 腳本）的行為：是「新路徑時忽略舊 sidecar」還是「維持 fail-closed 但訊息教人刪 sidecar」，是設計取捨，需要維護者裁示；本輪不在 Contract 範圍。

## 建議下一步
- 在 `write-commit` 對「遠端檔不存在」的情況，改成警告並忽略 sidecar（新檔本來就不需基底），或把錯誤訊息改成明列「刪除 `<file>.basehash` 後重試」。
- `verify-published` 無法取得分支名時，訊息加上「detached HEAD，請帶 -BranchName」。
- 補 `tests/self` 案例各一。
