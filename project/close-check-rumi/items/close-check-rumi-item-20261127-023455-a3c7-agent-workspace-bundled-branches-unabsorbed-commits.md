# agent-workspace 四個以 bundle 關閉的分支含未吸收提交

## 現象
2026-11-27 `/git-fix` Part A 對 agent-workspace 做 `git-delete-branches -Bundle`，下列四個分支未被 master 100% 吸收，已三層關閉，tip 存成 bundle（皆驗證可還原），分支數 12 -> 1：

- `pre-merge-tmp`（tip 32b3dcf6c97f，吸收率 99%，715/716 行已在 master；缺的一行在 dddefc67「item: convert framework-verify upstream item to folder」）→ `/home/jenkins/git-bundles/agent-workspace/pre-merge-tmp-32b3dcf6c97f.bundle`
- `backup/pre-sync-20261126-065108-clone`（tip bce91741f6ba，0/1 行，c14f0d0a「item: convert deploy-state-model-environment-anomalies to folder」）→ `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261126-065108-clone-bce91741f6ba.bundle`
- `backup/pre-sync-20261125-081942-clone`（tip 0edb00648de5，吸收率與缺行數本輪未留存輸出）→ `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261125-081942-clone-0edb00648de5.bundle`
- `backup-tmp-local3`（tip 6e024077f13f，同上，未留存輸出）→ `/home/jenkins/git-bundles/agent-workspace/backup-tmp-local3-6e024077f13f.bundle`

```reverify
check: nas ls /home/jenkins/git-bundles/agent-workspace
still-true-if: contains pre-merge-tmp-32b3dcf6c97f.bundle
```

## 為什麼 agent 不能直接處理
缺的行與 master 後續對同一 item 的編輯衝突，手動併入可能回退較新工作；是否仍需要要由原 session 或使用者判斷。後兩個分支的缺行內容在關閉時未記錄，需還原 bundle 才能量測。

## 建議下一步
1. 還原 bundle：`git fetch <bundle> <branch>:refs/heads/restore/<name>`（於暫存 repo）。
2. 對每個還原分支跑 `python script/branch-absorb.py <clone>`，缺行是已被取代的 item 轉資料夾版本則直接丟棄；仍需要者 `git cherry-pick` 到 master 並發布。
3. 處理完後 bundle 可封存到 `/home/jenkins/agent-space-rumi/archived`。
