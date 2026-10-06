---
source: STATE.md
source_heading: "待辦 (sub-item: lines 447-447)"
original_date: n/a
status: todo
---

- [ ] **正式補回「`git-remove` verb」與「`publish` 的 pull-rebase 併發 dirty file 保護」兩個能力，這次要走 `/asset-set` + `/execute-division`**：2026-09-03 為了完成 `01-intro/` 改名任務，直接編輯 `script-steward.ps1`（新增 `git-remove` verb）與 `synology-git-backend.ps1`（`pull --rebase` 加 `--autostash`）兩份 governed script 資產，繞過治理流程；使用者裁示 revert（已回退，見上方「治理流程揭露」段落最新記錄）。這兩個能力本身有實際需求佐證（`git-remove` 用於刪除含特殊字元的舊資料夾；`--autostash` 用於不被同機其他 session 的未提交 dirty file 擋住 publish），應該補回，但要走正式 execute-division 流程，附帶完整驗證（含跟上方「`publish` action 偵測到 `-Paths` 之外還有 noise 時直接整個拒絕」、「`list`/`remove`/`find`/`grep` 未加引號」兩條既有待辦一併規劃，避免同一個 backend 檔案被分批次各自加一點，缺乏整體設計）。

## 2026-10-06 補充（以現行核心文件拆兩半核對，分別觸發不同處置）

本待辦其實包含兩個獨立訴求，現況核對後命運不同，不應整批判定同一種結果：

1. **`git-remove` verb**（原訴求：補回 `script-steward.ps1` 的刪除能力）——核對現行
   `synology-git-backend` SKILL.md，23 個 contract actions 已含 `remove`／`remove-commit`，且
   `TARGET.md` 明定「任何需要 git/ssh 才能完成的遠端變更」一律由 `synology-git-backend` 負責，
   `script-steward.ps1` 已非現行架構的一環。此訴求要的能力**已在現行核心資產存在**，判定 moot。
2. **`publish` 的 pull-rebase 併發 dirty file 保護（`--autostash`）**——核對現行
   `synology-git-backend` SKILL.md 與既有待辦，**這個能力現在仍未落地**：
   `items/todo-publish-ignorenoise-rebase-fail-20260914.md` 記載同一症狀直到 2026-10-05 仍在
   復發（`close-check-rumi` 對 `agent-workspace` publish），且修法仍是「直接原生 ssh push」人工
   繞過，非腳本內建保護。此訴求**尚未解決**，與該檔案重複，不應視為 moot，改以該檔案為本問題的
   現行追蹤點，本檔案不再獨立追蹤同一件事。

**本待辦處置**：兩半訴求皆已有歸宿（一半 moot、一半併入既有追蹤檔），本檔案本身歸檔存查，不再視為
獨立待辦；`--autostash` 這個真正尚待解決的能力缺口，後續請追蹤
[[todo-publish-ignorenoise-rebase-fail-20260914]]，不要誤以為本檔案歸檔代表這個能力缺口也一併解決。
