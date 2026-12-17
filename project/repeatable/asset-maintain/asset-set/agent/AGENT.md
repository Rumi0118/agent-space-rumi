# AGENT — 新 session 進入點

> 接手本專案的第一份文件。**照順序做完再動手。**

---

## 0. 開場檢查（每個新 session）

1. 讀本頁。
2. 讀 `../runtime/RESUME.md` —— 現在做到哪、下一步是什麼。
3. 讀 `../agent/PROJECT.md` —— 治理規則本體，動手前必讀。
4. 非瑣碎工作 → 依 root `CONTRACT.md` 開 `plans/<name>/`，先寫 Contract 再動 targets。

## 1. 真相優先序

```
R:\claude-skills\02-project\repeatable\asset-maintain\asset-set 的即時內容（唯讀，可能變動）
  > agent/PROJECT.md（本地治理規則，已依 workflow-backup 現況調整）
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 2. 紅線

- **`R:\claude-skills` 是唯讀參考來源，不是要修改的對象**。本專案只讀取它的治理規則並移植/調整到 workflow-backup，不對 `R:\claude-skills` 做任何寫入。
- **不是要把 workflow-backup 改成跟 R 一模一樣**。R 是多人團隊倉庫（Synology SNQ），有自己的 `03-skills/` 巢狀 bucket 分類（`behaviors`/`tools`/`synocam`/`srm`/...）；workflow-backup 的 `skills/` 是**扁平命名**（`<category>-<name>/SKILL.md`，見 `TAXONOMY.md`），沒有巢狀 bucket。凡是 `agent/PROJECT.md` 裡提到「bucket」的規則，指的都是扁平命名前綴，不是 R 的巢狀資料夾。
- **`skills/{asset-set,execute-division,execute-item}` 三個 skill 本體目前版本落後 R**（`v0.7.5`/`v0.4.0`/`v0.7.0` vs R 現行 `v0.10.0`/`v0.5.0`/`v0.8.0`）——動手引用這三個 skill 的具體規則前，先確認引用的是「現況」還是「升版後才會有」的規則，不要混淆（差異清單見 `runtime/RESUME.md`）。
- **非瑣碎執行一律開 `plans/<name>/` 寫 Contract**（root `CONTRACT.md` 規則），不得只憑本專案文件描述就動手改檔案、宣稱完成。
- **`project/repeatable/asset-maintain/` 底下可能有其他 session 同時在動**（2026-09-08 觀測到姐妹專案 `claude-fail-count` 由另一個 session 並行匯入）——動 `TAXONOMY.md`/`TAXONOMY.rules.json` 前，先 `git status` 確認乾淨，避免打包進不是自己做的改動。
- git 不准 `add -A` / `add .` —— 一律只 `git add` 當次真正改到的檔案。
