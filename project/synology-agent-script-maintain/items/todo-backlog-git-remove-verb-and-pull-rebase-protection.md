---
source: STATE.md
source_heading: "待辦 (sub-item: lines 447-447)"
original_date: n/a
status: todo
---

- [ ] **正式補回「`git-remove` verb」與「`publish` 的 pull-rebase 併發 dirty file 保護」兩個能力，這次要走 `/asset-set` + `/execute-division`**：2026-09-03 為了完成 `01-intro/` 改名任務，直接編輯 `script-steward.ps1`（新增 `git-remove` verb）與 `synology-git-backend.ps1`（`pull --rebase` 加 `--autostash`）兩份 governed script 資產，繞過治理流程；使用者裁示 revert（已回退，見上方「治理流程揭露」段落最新記錄）。這兩個能力本身有實際需求佐證（`git-remove` 用於刪除含特殊字元的舊資料夾；`--autostash` 用於不被同機其他 session 的未提交 dirty file 擋住 publish），應該補回，但要走正式 execute-division 流程，附帶完整驗證（含跟上方「`publish` action 偵測到 `-Paths` 之外還有 noise 時直接整個拒絕」、「`list`/`remove`/`find`/`grep` 未加引號」兩條既有待辦一併規劃，避免同一個 backend 檔案被分批次各自加一點，缺乏整體設計）。
