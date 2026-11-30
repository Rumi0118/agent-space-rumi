# agent-workspace：release/VPN_plus_1-4-13 他人未發布修改存於 backup/pre-sync-20261130-095715

## 現象

2026-11-30 /close-check-rumi 步驟 3（電腦 10202-DT-007，/git-fix Part A）處理 agent-workspace 時，NAS 主 working tree 出現他人（併發 session）尚未 commit 的修改，共 3 個檔案，皆在 `release/VPN_plus_1-4-13/`：`README.md`、`STATE.md`、`USER-PROMPT.md`（皆為 M）。依 git-fix 步驟 2 用 `snapshot-backup -Align` 備份後對齊，內容未遺失：

- 備份分支：`backup/pre-sync-20261130-095715`（sha `6d373aee381fb7e36e0fc5b588c59364301d7013`，NAS 與上游皆有）。
- NAS 原始檔 tar：`/tmp/git-fix-20261130/agent-workspace-20261130-095715.tar`。
- 作者 session 無法從 commit／STATE 追到，歸屬不明；該專案的 item 與 STATE 沒有對應的收尾紀錄。

```reverify
check: nas git -C /home/jenkins/agent-workspace branch --list backup/pre-sync-20261130-095715
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 內容是他人可能仍在進行中的未完成工作，是否已完成、哪個版本才對，只有原作者知道；git-fix 規定這類內容只備份、不代為合併。
- 三個檔案是 README／STATE／USER-PROMPT 的修改，與 master 後續編輯可能同段衝突，手動合併有蓋掉較新內容的風險。

## 建議下一步

1. 原 session 或 `release/VPN_plus_1-4-13` 負責人比對：`git diff master...backup/pre-sync-20261130-095715 -- release/VPN_plus_1-4-13/`，把仍有價值的修改套回 master。
2. 併完後用 `git-delete-branches -Bundle -Branches backup/pre-sync-20261130-095715` 關閉備份分支。
3. 同 session 之後寫入前先 `git pull`／確認 NAS tree 乾淨，避免再次被對齊。
