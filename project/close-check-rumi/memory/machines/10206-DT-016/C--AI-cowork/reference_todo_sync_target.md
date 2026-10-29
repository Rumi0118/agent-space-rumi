---
name: reference-todo-sync-target
description: "【2026-10-02 改寫】已無全域 TODO.md 可同步——claude-skills 退役後新四庫架構沒有對應的根目錄 TODO.md；todo-management 的全域清單模型已被 per-project STATE.md 取代"
metadata: 
  node_type: memory
  type: reference
  modified: 2026-10-02T04:25:00.812Z
  originSessionId: 22dbb27e-2379-47ab-9eb2-39cd5544827f
---

## 2026-10-02 現況：沒有全域 TODO.md 了

claude-skills repo（原本根目錄 `TODO.md` 的所在地）已退役、清空至只剩 `.git`/`.gitignore`。改用的新
四庫架構（`agent-framework` / `agent-knowledge` / `agent-workspace` / `agent-space-rumi`）**掃過一輪
都沒有找到對應的全域根目錄 TODO.md**——唯二找到的是兩個分散的 per-project `runtime/TODO.md`
（`agent-workspace/srm/vpn-plus-server-upgrade-test/runtime/TODO.md`、
`agent-workspace/synocam/synocam-web-ui-autotest/runtime/TODO.md`），性質上是舊慣例殘留，不是新架構
刻意延續的全域同步標的。

**新模型**：沒有「一份全域 TODO.md 給所有專案共用」這個概念了。`agent-workspace` 的 `asset-set`
project-kind 慣例要求每個專案最低限度有 `README.md` + `USER-PROMPT.md` + `STATE.md`，progress/todo/
blockers 記在**各專案自己的 `STATE.md`**裡，不是集中在一份根目錄檔案。`todo-management` SKILL
如果還在用，其適用範圍需要重新界定——現在比較像「per-project 的輕量待辦」而非「全域單一清單」，
是否仍有獨立存在的價值待後續評估，本記憶不預判。

**本檔案下方「同步 SOP」仍然有效**，只是不再有「TODO.md」這個具體同步標的——Read/Write baseline-guard
流程本身是同步任何單一遠端檔案（不論是某專案的 STATE.md 還是其他）都適用的通用模式，換個
`-RemotePath` 就能套用，不用整套棄用。

---

## （歷史）舊版：claude-skills 根目錄 TODO.md

下方內容是 claude-skills 時代的具體同步標的紀錄，現已失效，保留僅供對照：

## Type

remote-git

## 存放位置

- 遠端 repo：GitLab claude-skills（已退役，連線 SSH 指令見 [[feedback-gitlab-via-jenkins]]）
- 遠端相對路徑：`TODO.md`（repo 根目錄）

## 同步 SOP（抽象步驟）

具體工具、命令模板見 [[reference-sync-tool]]。本節只描述**每個階段做什麼、驗什麼**，換工具時 SOP 不變。

### Read

1. 用同步工具的 read 動作把 TODO.md 抓到本機 staging 檔
2. 工具會**同時產生 baseline sidecar**（例：`<staging>.basehash` 存 sha256），供之後 write 驗證

### Write

1. Claude 用 Edit/Write 修改 staging 檔
2. 用同步工具的 write 動作把 staging 推回遠端
3. 工具驗 sidecar vs 遠端當前 sha256：
   - 不符 → 工具**拒絕**（他機在你 read 之後推了新內容）
   - 符 → 工具 scp 上傳並更新 sidecar
4. **禁止用 `-Force` 硬闖**：不符就重跑 Read 拿最新版、把改動 merge 上去、再 write。`-Force` 只在你手動確認自己版本正確覆寫遠端才用。

### Commit

- 用同步工具的 commit-push 動作，帶 commit message
- 工具會在遠端跑 `git add -A` → `git commit` → `git pull --rebase origin` → `git push origin`

## 為什麼分離「SOP」與「工具」

工具會隨機器/時期變（現行是 [[reference-sync-tool]]，2026-07-27 之前是 `claude-skills-git.ps1`），
但 SOP 本身穩定：READ 建 baseline、WRITE 驗 baseline、Commit 統一走 pull-rebase-push。
換工具**只改 [[reference-sync-tool]]**，本檔不動。
