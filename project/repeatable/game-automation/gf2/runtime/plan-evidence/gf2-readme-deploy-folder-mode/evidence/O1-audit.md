# O1 盤點結果（2026-10-15，改動前）

指令與逐字原始輸出見同資料夾 `O1-raw.txt`（Git Bash 產生；每個命令前已賦值 `GF2DIR=project/repeatable/game-automation/gf2`，指令逐字照 Contract O1 scope，以 `"$GF2DIR"` 雙引號展開）。本檔是逐項枚舉、分類與判定。

## 結論

- (c1)–(c4) 原始輸出支持「資料夾模式、`.skl` 不在執行路徑」：5 支 `.bat` 第 2 行都是 `runsikulix.cmd" -r ..\<Name>.sikuli`；`game-scheduler.ps1` 內 `.skl` 計數 0（`GF2 = Join-Path $SKLDir "GF2.bat"`，:68）；`SKL\*.bat` 與 `game-scheduler\*.ps1` 沒有任何檔含 `GF2.skl`（0 檔）；`SKL\GF2.skl` 停在 1451801 bytes、2026-07-21 01:17。→ 不阻擋 O2。
- `checked` = (a)1 + (b)35 + (c)5 + (d)3 + (e)4 = **48**。所有計數與 Contract 預期一致，無計數差異。唯一插曲見 (c1) 註記（Contract 已預告，非差異）。
- (b) 實際列數 35（`[列數=35]`），分布與 Contract 預期逐項相符：AGENT.md 2、PROJECT.md 2、archive/** 4、items 的 done-f4／done-f5／todo-f11／todo-f3 各 1 共 4、`done-project-md-deploy-folder-mode.md` 13、README.md 1、PROCESS_LOG.md 7、STATE.md 2。

## (a) `grep -n '\.skl' "$GF2DIR/README.md"`（預期 1 列）→ 實際 1 列，相符

| # | 命中 | 分類 |
|---|---|---|
| a1 | `README.md:9`（「協助修改與維護 `GF2.sikuli/GF2.py` …邏輯、圖片資源、`.skl` 打包部署、GF2 自身的 log 健康度」） | fix（O2） |

## (b) 35 列逐列分類（fix 1、defer 2、accept 32）

| # | 命中 | 分類 | 理由 |
|---|---|---|---|
| b1 | `agent/AGENT.md:20`（P1：正在跑就不要改 `GF2.py`、不要重打包 `.skl`） | defer（F-2） | 硬性規則檔；「不要重打包」在資料夾模式下仍無害（更保守），不在本 Contract 範圍 |
| b2 | `agent/AGENT.md:21`（P2：空白 IDE 會造成打包衝突＋點擊失準） | defer（F-2） | 同上；「打包衝突」字面屬 IDE 風險描述，另案精確改寫 |
| b3 | `agent/PROJECT.md:101`（不需重打包：`SKL\GF2.bat` 直接跑資料夾…） | accept | 前一個 Contract 已改好的否定語境，與活實況一致 |
| b4 | `agent/PROJECT.md:102`（確認改動：`git diff`…舊的「解壓驗證 `.skl`」已取消） | accept | 同上，否定語境 |
| b5 | `archive/2026-09-17-old-storage-style/INDEX.md:20`（「`.skl` 打包部署」） | accept（F-6） | 封存的歷史副本，描述封存當時文字（與 README:9 同文，但這份不是現行說明） |
| b6 | `archive/2026-09-17-old-storage-style/RESUME.md:41`（F4：不可改碼／重打包） | accept（F-6） | 歷史記錄 |
| b7 | `archive/2026-09-17-old-storage-style/RESUME.md:54`（打包衝突／點擊失準） | accept（F-6） | 歷史記錄；規則是「先檢查再動手」，字面無害 |
| b8 | `archive/2026-09-20-item-split/todo-market-weekfree-not-found-mon-thu.md:92` | accept（F-6） | 歷史記錄，且內文已寫「folder mode 直接生效，不用打包 `.skl`」，與活實況一致 |
| b9 | `items/done-f4-execution-environment-check.md:8` | accept | 已完成項目的歷史記錄（當時 GF2 在跑） |
| b10 | `items/done-f5-blank-sikulix-ide.md:12` | accept | 已完成項目的歷史記錄；規則是「先檢查再動手」 |
| b11 | `items/done-project-md-deploy-folder-mode.md:1`（標題） | accept | 前一個 Contract 的完成記錄，內文已是資料夾模式的更正說法；該 item 不修改 |
| b12 | 同檔 `:8`（起因段） | accept | 同上（歷史記錄） |
| b13 | 同檔 `:13`（`.skl` 出現 0 次） | accept | 同上，活實況描述 |
| b14 | 同檔 `:14` | accept | 同上，活實況描述 |
| b15 | 同檔 `:15` | accept | 同上，活實況描述 |
| b16 | 同檔 `:21`（改了哪三處之 1） | accept | 同上，歷史記錄 |
| b17 | 同檔 `:22`（改了哪三處之 2） | accept | 同上，歷史記錄 |
| b18 | 同檔 `:23`（改了哪三處之 3） | accept | 同上，歷史記錄 |
| b19 | 同檔 `:32`（前一個 Contract 的 F-2） | accept | 同上；F-2 的 disposition 本 Contract 沿用 |
| b20 | 同檔 `:33`（前一個 Contract 的 F-3） | accept | 同上 |
| b21 | 同檔 `:35`（前一個 Contract 的 F-5） | accept | 同上 |
| b22 | 同檔 `:36`（前一個 Contract 的 F-6，即本次 O2 的修正對象） | accept | 歷史記錄；該列是登記 README:9 defer 的原文，本次 O2 處理後也不回頭改前一個 item |
| b23 | 同檔 `:41`（殘餘風險：之後若改回 `.skl`…） | accept | 同上 |
| b24 | `items/todo-f11-0930-4hr-silent-hang.md:51`（誤判舊案、PID 6052 IDE） | accept | 歷史調查記錄，命中來自引述 game-scheduler §8 的「對同一份 `.sikuli` 打包部署」IDE 風險描述，不是本專案現行部署說法 |
| b25 | `items/todo-f3-special-event-dates.md:38` | accept | 歷史記錄，且內文已寫不需重打包 `.skl`，與活實況一致 |
| b26 | **`README.md:9`**（職責描述「`.skl` 打包部署」） | **fix（O2）** | GF2 專案的現行職責說明，與 (c1)–(c4) 活實況衝突；全檔唯一一處 |
| b27 | `runtime/PROCESS_LOG.md:102`（09-08 與 game-scheduler 澄清 IDE 的流水記錄） | accept | 歷史流水記錄，命中來自引述 §8「打包衝突／點擊失準」IDE 風險描述的字面，不是本專案現行部署說法 |
| b28 | `runtime/PROCESS_LOG.md:287` | accept | 歷史流水記錄，已寫「folder mode 直接生效，不用打包 `.skl`」 |
| b29 | `runtime/PROCESS_LOG.md:650` | accept | 歷史流水記錄，已寫「原地、不重打包 `.skl`」 |
| b30 | `runtime/PROCESS_LOG.md:812`（前一個 Contract 的「目標」） | accept | 歷史流水記錄 |
| b31 | `runtime/PROCESS_LOG.md:813`（前一個 Contract 的「事實」） | accept | 歷史流水記錄 |
| b32 | `runtime/PROCESS_LOG.md:815`（前一個 Contract 的「未完成」，含 F-6） | accept | 歷史流水記錄；檔案純追加，不回頭改 |
| b33 | `runtime/PROCESS_LOG.md:816`（邊界） | accept | 歷史流水記錄 |
| b34 | `STATE.md:14`（10-07 更正段） | accept | 歷史記錄，與活實況一致 |
| b35 | `STATE.md:75`（已完成索引，前一個 Contract 那一列） | accept | 既有列，O3 只新增列、不改既有列 |

## (c) 活的部署實況 5 項（逐項原始輸出見 `O1-raw.txt`）

| # | 項目 | 結果 | 與預期 |
|---|---|---|---|
| c1 | 5 支 `.bat` 的 `runsikulix.cmd" -r` 行 | GF2／Bahamut／Ankulua／Nikke／PokeCard 第 2 行全是 `"…\SKL\runsikulix.cmd" -r ..\<Name>.sikuli`；另貼 `GF2.bat` 全文 4 行；字面 `'runsikulix.cmd -r'` 的 0 命中嘗試已保留（5 支皆 0） | 相符。引號在 `cmd` 與 `-r` 之間，故字面樣式 0 命中，不是缺該行 |
| c2 | `SKL\GF2.skl` 的 `ls -l --time-style=long-iso` | `1451801` bytes、`2026-07-21 01:17` | 相符 |
| c3 | `grep -c '\.skl' game-scheduler.ps1` | `0`（grep exit 1＝無命中）；補充 `:68 GF2 = Join-Path $SKLDir "GF2.bat"` | 相符 |
| c4 | `grep -rl 'GF2\.skl' SKL/*.bat game-scheduler/*.ps1` | 無輸出（exit 1） | 相符 |
| c5 | 引用先例 | `agent/PROJECT.md:101` 現行原文（「不需重打包：`SKL\GF2.bat` 直接跑 `GF2.sikuli` 資料夾…（2026-10-15 實測）」）；`plans/gf2-market-weekfree-tier-selected-check/…md` 第 24 行原文（「部署定義：`GF2.bat` 是 `runsikulix.cmd -r ..\GF2.sikuli` 直接跑資料夾，`SKL\GF2.skl` 已停在 07-21、不重打包…」） | 相符 |

## (d) 共享層與相鄰說法 3 項（只登記不處理）

| # | 位置 | 原文 | disposition |
|---|---|---|---|
| d1 | `skills/game-sikulix-index/SKILL.md` :98–100 與 :150 | :98–100 `SKL\Ankulua.skl`／`Bahamut.skl`／`PokeCard.skl` 各 + `.bat`；:150 `git add GF2.sikuli/GF2.py GF2.sikuli/GF2.skl` | F-3 defer（整檔，共享 skill 不在本專案管轄） |
| d2 | `llm-wiki/wiki/game-automation-system.md:605` | 「封存過程完全沒有動到 `GF2.py`/`GF2.html`/`SKL/GF2.skl`，GF2 維持原封不動持續運作。」 | F-4 accept（歷史敘述，描述封存當時狀況） |
| d3 | `agent/PROJECT.md:20` + `game-scheduler.ps1` :90–91、:93、:227–228 + `items/todo-livingroom-operations-room-claim-force-break-rerun.md:12` | :20 觸發列仍寫「semaphore 忙時**排隊不 skip**」；ps1 :90–91 註解「scheduler 的唯一守門職責：同一個專案不要被重複啟動。／「等鎖」由各遊戲腳本自己的 `common.Semaphore(..., "wait")` 負責，scheduler 不介入。」；:93 `function Test-GameRunning($name) {`；:227–228 `if (Test-GameRunning $name) {` → `"$name skip: already running"`；todo-livingroom :12「10-02 05:03:57 排程 `Triggered GF2 (PID=14156)`（之後在 `RemoteRun_lock` 排隊約 55 分鐘）」 | F-1 defer（重新分類：機制歸屬不精確，非行為錯誤；見下） |

F-1 重新分類佐證（`O1-raw.txt` 末段補充）：`libs/common.py:608` `Semaphore(..., "wait")` 是 `while os.path.exists(semaphore_file): ... time.sleep(60)`，無 timeout；`GF2.py:753` 呼叫 `common.Semaphore(semaphore_file, "wait")`。所以排程器沒有排隊層屬實（前一個 Contract 該部分正確），但「semaphore 忙時排隊」在行為上由腳本自己實現且仍成立；`PROJECT.md:20` 的問題是把排隊寫成排程器的觸發行為（機制歸屬不精確），不是行為錯誤。前一個 item 檔（`done-project-md-deploy-folder-mode.md`）稱該說法「過期（排隊層已移除）」，不修改該檔，由本 Contract 的 item 記錄重新分類。

## (e) 基線 4 檔（perl 計數；`git status --short` 皆為空）

| 檔 | CR LF | 預期 | git status |
|---|---|---|---|
| `README.md` | CR=0 LF=24 | CR=0、LF=24 | 空 |
| `STATE.md` | CR=0 LF=118 | CR=0、LF=118 | 空 |
| `USER-PROMPT.md` | CR=0 LF=105 | CR=0、LF=105 | 空 |
| `runtime/PROCESS_LOG.md` | CR=816 LF=816 | CR=816、LF=816 | 空 |

`README.md` 改前全文已 `cp` 為 `evidence/README.before.md`；兩者 sha256 皆為 `c14c5750dba7e8ae64413cc7f31b3a790eec92dab8e54473b18e783ed83d2483`。

## Findings disposition

| ID | 內容 | disposition |
|---|---|---|
| F-1 | `PROJECT.md:20`「排隊不 skip」機制歸屬不精確（排程器無排隊層，腳本自己在 `RemoteRun_lock` 等待） | defer |
| F-2 | `AGENT.md` P1（:20）／P2（:21）字面 | defer |
| F-3 | `skills/game-sikulix-index/SKILL.md` 整檔 `.skl` 說法 | defer |
| F-4 | `llm-wiki/wiki/game-automation-system.md:605` 歷史敘述 | accept |
| F-5 | `SKL\GF2.skl` 檔案殘留 | accept（不刪、不動） |
| F-6 | `archive/**` 歷史副本 | accept |

審核中無其他新發現。
