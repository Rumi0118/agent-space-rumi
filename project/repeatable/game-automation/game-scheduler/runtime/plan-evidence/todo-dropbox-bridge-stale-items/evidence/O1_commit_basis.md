# O1(4) 完成依據 commit 集合（2026-10-14）

## README.md

`git log --format='%h %ad %s' --date=short -- work-script/dropbox-game-bridge/README.md`：
```
756e092 2026-10-14 evidence: dropbox-game-bridge-readme-align (…README 對齊 R:\CloudData 路徑、10 分鐘頻率與五個程式碼區塊…)
2db121a 2026-08-23 session 2026-08-21: NAS log 路徑修正、TODO 新增、memory 清理
077bce7 2026-07-27 dropbox-game-bridge v1.1.0: merge desktop shortcuts into one combined sync trigger
c6237d6 2026-07-27 Add dropbox-game-bridge tool: bidirectional log/script bridge for game automation
```
`git log --reverse --format=%H` 之 7 碼順序：`c6237d6 077bce7 2db121a 756e092`。

- **756e092＝完成依據**。`git show 756e092 -- README.md` 的 diff 內含解決各主張的新增文字：
  - 主張 249（功能段）：`+在「腳本運作資料夾」(…) 與「NAS Cloud Sync 同步資料夾」(`<NAS-DROPBOX-ROOT>\Game\`) 之間…`、`+- **推送（out）**：…→ `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog` 鏡像…`、`+- **拉回（in）**：`<NAS-DROPBOX-ROOT>\Game`（排除…）`（取代 `-…DropboxRealSync…` 三行）。
  - 主張 250（pull-scripts 區塊）：`-$src = "<DROPBOX-REAL-ROOT>\Game"` → `+$src = "<NAS-DROPBOX-ROOT>\Game"`；`-  /XD "D:\DropboxRealSync\…"` → `+  /XD "R:\CloudData\…"`。
  - 主張 251A（每 2 分鐘）：`-- **自動**：`GameLogBridge_Push` 每 2 分鐘、`GameLogBridge_Pull` 每 10 分鐘…` → `+- **自動**：…皆每 10 分鐘…`。
  - 主張 251B（使用限制）：`-- `Keep` 子資料夾…推送到 DropboxRealSync…` → `+- `Keep` 子資料夾…會被 `/MIR` 鏡像到 `R:\CloudData\…``。
- **2db121a＝動過 README，但不列為完成依據**。其 diff（`git show 2db121a -- README.md`）改的是 push-log 程式碼區塊（加入 NAS 封存段）與 register-tasks 區塊的 `-IntervalMinutes 2`→`10` 與一行「v1.3.0 起已移除原有的 DropboxRealSync 鏡像段」；上列 251A（使用方法「每 2 分鐘」）、249、250、251B 四處過時文字均**未**被它改掉（它們是在 `756e092` 才被改）。
- `0f69b82`、`90897fa` 只動計畫檔，沒動 README，不列入。

**README 完成依據集合＝`756e092`**

## CHANGELOG.md

`git log --format='%h %ad %s' --date=short -- work-script/dropbox-game-bridge/CHANGELOG.md`：
```
15618ed 2026-10-14 dropbox-game-bridge: CHANGELOG 補 v1.3.1 (R:\CloudData 路徑、$logFile 位置) + evidence
2db121a 2026-08-23 session 2026-08-21: NAS log 路徑修正、TODO 新增、memory 清理
690e8c4 2026-08-13 restructure: work-script/ folded into workflow-backup as a Windows junction
077bce7 2026-07-27 dropbox-game-bridge v1.1.0: merge desktop shortcuts into one combined sync trigger
c6237d6 2026-07-27 Add dropbox-game-bridge tool: bidirectional log/script bridge for game automation
```
`git log --reverse --format=%H` 之 7 碼順序：`c6237d6 077bce7 690e8c4 2db121a 15618ed`。

- **2db121a＝完成依據**。`git show --stat 2db121a -- CHANGELOG.md`：`7 insertions(+)`；diff 新增 `## v1.3.0 — 2026-08-20` 整個條目，含 `+移除 push-log.ps1 的 DropboxRealSync 鏡像段落…並將 `GameLogBridge_Push` 排程頻率從每 **2 分鐘**降至每 **10 分鐘**。`——解決主張 257A（降頻）、257C（DropboxRealSync 廢棄）與 258（最新條目不再是 v1.2.0）。
- **15618ed＝完成依據**。`git show --stat 15618ed -- CHANGELOG.md`：`7 insertions(+)`；新增 `## v1.3.1 — 2026-08-21` 條目，其中 `+…`push-log.ps1` 的 `$dst` 由 `D:\DropboxRealSync\…` 改為 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`…`——解決主張 257B（`$dst` 改 R:\CloudData）。
- `690e8c4`（目錄搬遷）、`077bce7`、`c6237d6` 與本案各主張無關，不列。`0f69b82`、`90897fa` 只動計畫檔，不列。

**CHANGELOG 完成依據集合（依 reverse 順序）＝`2db121a、15618ed`**

## 存在性驗證

```
git cat-file -t 2db121a → commit
git cat-file -t 756e092 → commit
git cat-file -t 15618ed → commit
git cat-file -t 0f69b82 → commit（計畫，不列入集合）
git cat-file -t 90897fa → commit（計畫，不列入集合）
```
`git show --stat` 證明 756e092 動過 README.md（34 insertions／14 deletions）、2db121a 動過 CHANGELOG.md（7 insertions）與 README.md（13／5）、15618ed 動過 CHANGELOG.md（7 insertions），見上。
