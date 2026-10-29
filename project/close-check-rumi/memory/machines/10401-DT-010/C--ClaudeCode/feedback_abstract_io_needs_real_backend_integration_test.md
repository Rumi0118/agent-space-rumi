---
name: feedback-abstract-io-needs-real-backend-integration-test
description: SKILL 含 backend abstraction 時只 mock 一個 backend 過關會漏 latent bug；必須跑真實 backend 端到端 init→push→cycle 才算驗證通過
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e55701e3-242b-4bac-8e25-bde451c00c83
  modified: 2026-08-03T09:39:55.656Z
---

**規則**：任何 SKILL 若架 backend I/O abstraction（例：`Read-BackendFile` / `Write-BackendFile` 契約支援 local-folder / synology-git / smb / …），Step 13 驗證**必須跑至少一種真實 remote backend 的完整 init→push→cycle**，不能只用 local-folder mock。

**Why**：2026-08-03 session — permission-cross-machine-sync v1.0.0 / v1.1.0 / v1.1.1 都用 local-folder backend 驗過就 promote + push origin。實際 v1.1.2 首次註冊 slug 指向 synology-git 跑 init 才連撞 5 個 latent bug：

1. `-RemotePath` 傳絕對路徑造成 double-prefix（`/root/repo/root/repo/...`）
2. Nested caller 設 `$ErrorActionPreference='Stop'` + backend `& ssh` stderr warning → NativeCommandError terminating throw
3. `Read-LastSync` stdout 被 backend 診斷訊息污染、caller assign 拿到 array
4. push 沒 skip-if-unchanged → 空 commit → `git commit exit 1`
5. merge-legacy 同型問題

5 個 bug 都是 local-folder mock 完全掃不到的路徑差異。real-backend integration test 若在 v1.0.0/v1.1.0 就做，可能少 2-3 個 patch iteration。

**How to apply**：
- 抽象 I/O SKILL Step 13 evidence 明列「已在 X 種 backend 各跑過 Y action」，`X >= 1 real remote backend`
- 未跑 real-backend 情境 → Step 13 subagent verdict fail、回 Step 10 補
- 可接受 exception：純 local-only 資產（例：script gateway 只操作本機檔）不強制；但敘述明說「本 SKILL 只支援 local backend」，避免留擴充暗示

**適用範圍**：任何 SKILL 有 `read`／`write`／`list`／`publish` 抽象契約。跨 SKILL 通用型 workflow 觀察，2026-08-03 追加到 [[07-plans/workflow-observations-collector.md]] 作為觀察 G。
