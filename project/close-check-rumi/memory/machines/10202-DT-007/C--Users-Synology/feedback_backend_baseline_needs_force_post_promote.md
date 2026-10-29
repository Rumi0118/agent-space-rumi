---
name: feedback-backend-baseline-needs-force-post-promote
description: 走完 staging→target promote 之後 local 檔沒 .basehash sidecar，synology-git-backend write 會被 baseline-guard 攔；此情境需 -Force 才能寫到 remote
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6f9dfb5b-360d-4016-b770-f620ff26e274
  modified: 2026-08-03T13:47:26.434Z
---

synology-git-backend `-Action write` 有 baseline-guard：若 local 檔沒對應 `.basehash` sidecar，backend 拒絕覆蓋 remote（防 stale-write race）。走完 asset-governance / permission-cross-machine-sync 這類 staging→target atomic promote 之後，local 檔是全新內容、沒對應 baseline sidecar → 想 push 上 remote 必用 `-Force`。

**Why**：baseline-guard 設計目標是防「本機拿到舊版 → 慢慢改 → 寫回 remote 時已被別人更新過 → 蓋掉別人變更」的 race。但 staging promote 後的 local 檔本來就是「新版蓋舊版」的預期行為、正是 -Force 存在的正確使用場景。這個交互是 backend 與 staging 促銷 pattern 的**已知合法交互**，不是 bug、也不是 race。

**How to apply**：
1. Step 19 git-sync-optional（或任何 SKILL 走完 staging promote 想 push 到 remote 的階段）：backend `-Action write` 直接帶 `-Force` 對每個要 push 的檔
2. 不需先 `-Action read` 建 baseline（那樣會把新版覆蓋回舊版，錯得離譜）
3. 對 canonical git 而言、backend `-Action publish` 在 remote 端跑 `git add -A + commit + push`，local 端只是把檔案 scp 過去、無 baseline check 疑慮

**判準：什麼時候用 -Force 是對的**：
- Local 內容是「新的權威版」（剛過完 CP3、寫入正式 target） → -Force 對
- Local 內容不清楚是新是舊 → 先 `-Action read` 建 baseline、再考慮 -Force
- 有他機在同 path 平行改動 → 不 -Force，走 read → merge → write 流程

**實例**：asset-governance v2.2.0 本 session Step 19 publish 前——promote 後 local 4 md + script + step-*.md 全新內容、無 .basehash。先跑 write 沒帶 -Force 撞到 `Refusing to overwrite ... no baseline recorded`；加 -Force 後 14 個檔全 write 成功、backend publish 產出 commit b282899。

參考：[[feedback-synology-git-backend-publish-stages-all]]、[[feedback-staging-promote-needs-full-target-copy]]
