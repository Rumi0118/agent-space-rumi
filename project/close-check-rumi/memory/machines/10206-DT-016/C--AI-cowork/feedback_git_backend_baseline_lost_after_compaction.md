---
name: feedback-git-backend-baseline-lost-after-compaction
description: synology-git-backend 的 write baseline 快取不跨 session/compaction；重來時先用遠端 git log 驗明出處再 -Force，不要盲目 -Force
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1d0b8d7a-bded-4583-b5d6-65bd1fdab03e
  modified: 2026-09-12T06:53:45.599Z
---

`synology-git-backend.ps1` 的 overwrite guard 靠一份本機 baseline 快取。session 重啟或 context compaction 之後快取不在，即使遠端檔案就是自己上一個 commit 推的，`push-files` 仍會擋下並報 `no baseline recorded`。

**Why**：guard 保護的是「遠端被別人改過」的情況。快取遺失時它無法分辨「遠端動過」與「我只是忘了」，只能一律擋。盲目 `-Force` 會在真的有他人變更時直接覆蓋掉。

**How to apply**：被擋下時先上遠端驗明出處，兩條都要對：

```bash
ssh ... "cd <repo> && git --no-optional-locks log --oneline -1 -- <remote path> && git --no-optional-locks status --porcelain -- <remote path>"
```

- `log -1` 是自己上一個 commit → 遠端沒被別人推進新版本
- `status --porcelain` 輸出為空 → 遠端 working tree 沒有他人未提交的改動

兩條都成立才加 `-Force`。任何一條不成立 → 先 `-Action read` 拉下來，把自己的修改重新套上去，不要 `-Force`。

相關：[[feedback-synology-git-backend-first-upload-no-guard]]、[[feedback-synology-git-backend-publish-staged-pickup]]、[[feedback-use-script-steward-for-git-not-raw-backend]]
