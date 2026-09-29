---
source: STATE.md
source_heading: "2026-09-07 — `/close` 檢討：本 session 全程用原始 ssh/scp/git 繞過 script-steward wrapper（來源：`07-plans/20260907-todo-003-finding-migration` 執行 session 收尾檢討）"
original_date: 2026-09-07
status: todo
---

## 2026-09-07 — `/close` 檢討：本 session 全程用原始 ssh/scp/git 繞過 script-steward wrapper（來源：`07-plans/20260907-todo-003-finding-migration` 執行 session 收尾檢討）

- [ ] **本 session 對遠端 git 操作（append/insert/sed/commit/push）全程用原始 `ssh`/`scp`/`git` 指令，未透過 `script-steward.ps1` 或至少 `synology-git-backend.ps1` wrapper**（2026-09-07 發現，與既有 MEMORY `feedback-use-script-steward-for-git-not-raw-backend` 裁示相牴觸）
  現象：任務需要「在既有檔案特定行號插入/追加」（`sed -i 'Nr file'`、`awk` 補空行），超出 `script-steward.ps1` 現有 git-* verb（read/write/publish 皆為整檔覆寫語意）能力範圍，中途繞過尚有正當理由；但最後的 commit/push 步驟其實可收斂回 `script-steward.ps1 -Action git-write`（整檔寫回）取代手動 `git add`/`git commit`/`git push`，這段沒有正當理由繞過。
  **收尾時嘗試改用 wrapper 卻發現額外的基礎設施缺口**：`script-steward.ps1 -Action git-read/git-write` 需要 `-Slug` 指定 git identity（或從 `script-steward-script` MEMORY 的 `## Domain Defaults` 區段讀取 domain default），但實測 `-Action describe` 回傳 `"domain_defaults":{}`（空），且 `~/.claude/projects/*/memory/script-steward-script.md` 這個 MEMORY 檔案**整個不存在**——代表目前 git domain 完全沒有可用的 default slug，且沒有任何 slug 專屬 MEMORY 檔可供 `-Slug` 參數指向。這解釋了本 session（及可能過去多個 session）為何反覆繞過 wrapper 直接用原始 ssh/git：**wrapper 對這個 repo 的 git-read/git-write 目前實質上是不可用的**，除非先建立對應的 slug MEMORY 檔（含 identity 五要素：RemoteHost/Port/SshUser/SshKey/RemoteRoot）並在 `## Domain Defaults` 補上 `git: <slug-name>`。
  方向：Option A：建立 `script-steward-script` MEMORY 檔，`## Domain Defaults` 補 `git: claude-skills-repo`（或其他命名），並建立對應 slug 的 identity MEMORY 檔（RemoteHost=rumi725p.synology.me、Port=23231、SshUser=root、SshKey=~/.ssh/id_ed25519、RemoteRoot=/home/jenkins/claude-skills）。Option B：`script-steward.ps1` 補一個「精確行號插入」的新 verb（例如 `git-insert-at-line -RemotePath X -LineNumber N -ContentFile Y`），讓中途步驟也能收斂進 wrapper，不需要先落地本機檔案再 sed。
  成本：本 session 全程原始 ssh 操作（約 15+ 次 ssh/scp 呼叫）+ 收尾時額外花費 ~10 個 tool call 才查清 wrapper 為何形同虛設（`describe` 空 domain_defaults → 搜尋 slug MEMORY 檔 → 確認檔案不存在）。

