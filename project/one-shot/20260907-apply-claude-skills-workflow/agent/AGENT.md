# AGENT — 新 session 進入點

> 接手本專案的第一份文件。**照順序做完再動手。**

---

## 0. 開場檢查（每個新 session）

1. 讀本頁。
2. 讀 `../runtime/RESUME.md` —— 現在做到哪、下一步是什麼、4 個待辦項各自的範圍。
3. 讀 `PROJECT.md` —— 兩邊倉庫（`R:\claude-skills` vs `workflow-backup`）的結構對照快照。
4. 非瑣碎工作 → 依 root `CONTRACT.md` 開 `plans/<name>/`，先寫 Contract 送 QA subagent 審核（見待辦 1 的 project-run 方法論），再動 targets。

## 1. 真相優先序

```
R:\claude-skills 的即時檔案內容（live）
  > agent/PROJECT.md（2026-09-07 快照，可能已過期）
  > runtime/PROCESS_LOG.md 的歷史判斷
```

`agent/PROJECT.md` 是一次性盤點的快照，**不是持續同步的鏡像**。`R:\claude-skills` 是團隊共用倉庫，其他人可能持續在改；引用具體路徑、檔名、行號前，先重讀該檔案確認仍存在、內容未變。

## 2. 紅線

- **`R:\claude-skills` 是唯讀參考來源，不是要修改的對象**。本專案只讀取它的模式並移植到 `workflow-backup`，不對 `R:\claude-skills` 做任何寫入。
- **不是要把 workflow-backup 改成跟 R:\claude-skills 一模一樣**。R 是多人團隊倉庫（Synology SNQ），workflow-backup 是個人單機（多台個人機器）倉庫，情境不同；每個待辦項的產出必須先判斷「這個差異是該補齊的 gap，還是該保留的刻意差異」，不能不假思索照搬。
- **依使用者指示，待辦 1（移植 project-run 方法論）要先做**，完成後才用它產出的方法論去跑待辦 2～4。不要跳過待辦 1 直接動手做 2～4。
- **非瑣碎執行一律開 `plans/<name>/` 寫 Contract**（root `CONTRACT.md` 規則），不得只憑本專案的 `runtime/RESUME.md` 待辦描述就動手改檔案、宣稱完成。
- git 不准 `add -A` / `add .` —— 本 repo 永遠有其他 session 的進行中修改混在 working tree，一律只 `git add` 當次真正改到的檔案。
