---
name: feedback-use-script-steward-for-git-not-raw-backend
description: 【已失效 2026-09-12】script-steward.ps1 已退役；Synology git 操作現行後端就是 synology-git-backend.ps1 直呼，先查 DELEGATION-INDEX.md 的後端對照表
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 61bad9d8-ad59-4ecc-96b0-6e05415f11d9
  modified: 2026-09-11T22:21:58.920Z
---

**本規則的原始內容已失效。** `script-steward.ps1` 已於 2026-09 退役、本機安裝已清除
（實測 `C:\Users\Synology\.claude\tools\script-steward\script-steward.ps1` 不存在，
`CommandNotFoundException`）。`~/.claude/DELEGATION-INDEX.md` 第 8 行已明載退役，
第 19 行明載 `git-read` / `git-write` / `git-list` / `git-status` / `git-publish` /
`git-push-files` 六個 verb 的現行替代後端為 **`synology-git-backend.ps1` 直呼**。

**Why**：原規則要求「先查 script-steward 有沒有 verb，有就用」。後端退役後，這句話會讓
每次 git 操作都先浪費一次必定失敗的 describe 呼叫，再回頭做本來就正確的直呼。
2026-09-12 實際踩到一次。

**How to apply**：
- Synology git 操作（read / write / list / status / publish / push-files）**直接呼叫**
  `synology-git-backend.ps1`，補完整 identity 參數。呼叫慣例見
  [[reference-synology-git-backend-tool]]；Git Bash 呼叫必須前置 `MSYS_NO_PATHCONV=1`
  （見 [[feedback-synology-git-backend-msys-pathconv]]）。
- 派工前查 `~/.claude/DELEGATION-INDEX.md` 的後端對照表**仍然有效**——要查的是那張表，
  不是 script-steward 的 describe。
- `publish` 一律帶 `-Paths`（見 [[feedback-synology-git-backend-publish-staged-pickup]]）。
- 若 `publish` 的 `pull --rebase` 因他人未 staged 變更而失敗：**不得 stash／revert 他人變更**。
  先 `git fetch origin` + `git rev-list --left-right --count origin/master...master`
  確認落後數為 0，再直接 `git push origin master` fast-forward。

[[reference-sync-tool]] [[reference-synology-git-backend-tool]]
[[feedback-use-delegation-index]]
