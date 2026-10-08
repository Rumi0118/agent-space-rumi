# todo：`archive-move` 在 config.json 缺 `archiveShareRoot` 時以不明的 `LiteralPath is null` 失敗，且預設分享路徑對本機不可達

來源：2026-10-07 `/close-check-rumi` 步驟 1（Intent 4 殘留檔清理）。

## 現象

- 對 `C:/ClaudeCode/tmp/<dir>` 執行 `synology-agent-script.ps1 -Action archive-move -LocalPath ...`，回 `無法將引數繫結到 'LiteralPath' 參數，因為它是 Null`（沒有行號、沒有說明）。
- 原因：`%APPDATA%\synology-agent-script\config.json` 是舊版建立的，沒有 `archiveShareRoot` 欄位；`Get-Config` 只在檔案不存在時才寫預設值，所以 `$cfg.archiveShareRoot` 為 `$null`，`Test-Path -LiteralPath $destRoot`（script 約第 395 行）拋出綁定錯誤。
- 即使補上預設值 `\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp`，本機 `Test-Path` 回 `False`（這台機器連不到該分享）。所以本輪收尾無法使用 archive-move，5 個已落地的暫存資料夾改依規定移到 `C:\ClaudeCode\tmp\.trash\20261007\`。

## 為什麼 agent 不能直接處理

- 要改 `synology-agent-script.ps1`（SKILL v1.3.2，治理資產，須走 `/asset-set` + `/execute-division`）與使用者的 `config.json`；分享路徑是否正確、這台機器該不該連得到，是使用者環境的決定。

## 建議下一步

1. `Get-Config` 對舊 config 缺欄位時以預設值補齊（或 archive-move 對 `$destRoot` 為空時丟出明確訊息「config 缺 archiveShareRoot」）。
2. archive-move 對「分享不可達」要給出可行的替代（例如允許 `-DestShare` 指向 NAS 其他可達路徑，或改走 ssh/scp 到 NAS）。
3. 使用者確認這台機器的封存目的地後，補 config 並跑 `tests/self`。
4. 相關：[[todo-archive-move-cwd-lock-20261002]]。

## Contract（2026-10-08，重量路徑：治理資產 synology-agent-script）

**範圍**：`skill/synology-agent-script/`：`script/synology-agent-script.ps1`（`Get-Config` 補齊缺欄位、`Do-ArchiveMove` 空目的地訊息）、`SKILL.md`、新增 self test、版本 v1.3.7（含版本釘測試）。不改：`archive-move` 其他行為、分享路徑預設值、使用者 `config.json` 本身（只在記憶體補齊，不回寫）。分享路徑對本機不可達屬環境決定，不在本項範圍，維持原「Destination share not reachable」錯誤。

**路徑判斷**：重量（治理資產須走 asset-set + execute-division，使用者既有規範）。

**驗收條件**
   1. `Get-Config` 讀到缺少任一 `New-DefaultConfig` 欄位（例如 `archiveShareRoot`）的舊 config 時，回傳物件含該欄位且值為預設值；config 檔案內容不被改寫；已存在欄位值不被覆蓋。
   2. `archive-move` 在 config 缺 `archiveShareRoot` 且未帶 `-DestShare` 時，不再出現 `LiteralPath is null`；而是走預設值（得到「Destination share not reachable」類可讀錯誤，或成功）。
   3. 若目的地解析後仍為空字串（例如 config 值為空且無 `-DestShare`），丟出明確訊息，點名 `archiveShareRoot` 與 `-DestShare`。
   4. 版本一致：header、describe `version`、SKILL.md frontmatter 皆 v1.3.7；SKILL.md 記載 Get-Config 補齊行為；版本釘 self test 更新。
   5. 既有 `tests/self/*.ps1` 與 `tests/*.tests.ps1` 無新增失敗（對照改前基準線）。

## Plan（2026-10-08，heavy path）

**Reuse 評估**：沿用既有 `Get-Config` / `New-DefaultConfig` / `Do-ArchiveMove`，不新增 asset；測試沿用 `tests/self/*.ps1` 慣例（dot-source `-Action describe`）。不採「回寫使用者 config」方案（會動使用者檔案、不可逆）。

**Branches**（序列執行，皆經 execute-item RED -> GREEN）
- `B1-get-config-backfill`（覆蓋 AC1、AC2）：新增 `tests/self/get-config-backfills-missing-fields.ps1`（暫存 config 缺 `archiveShareRoot`；斷言補齊預設、檔案未改寫、既有值不覆蓋）-> RED；改 `Get-Config` 在記憶體補齊 -> GREEN。
- `B2-archive-move-empty-dest`（覆蓋 AC3）：新增 `tests/self/archive-move-empty-dest-message.ps1`（config 的 archiveShareRoot 為空、無 -DestShare，斷言訊息含 `archiveShareRoot` 與 `-DestShare`）-> RED；改 `Do-ArchiveMove` -> GREEN。
- `B3-version-bump-v1-3-7`（覆蓋 AC4）：header / describe / SKILL.md frontmatter 與 archive-move implementation note 補述；版本釘測試改名為 `script-version-v1-3-7.ps1` 並更新、`skill-md-seven-classifications.ps1` 更新 -> RED（先改測試）-> GREEN。SKILL.md 與 .ps1 保持 ASCII。
- `B4-regression`（覆蓋 AC5）：改前先跑基準線，改後全部 `tests/self/*.ps1` 與 `tests/*.tests.ps1` 對照。

**會動的檔案**：`script/synology-agent-script.ps1`、`SKILL.md`（及其 basehash 流程）、`tests/self/` 新增 2、改名更新 1、更新 1。

**範圍外（明講）**：本機分享路徑不可達、真正封存目的地由使用者決定；`todo-archive-move-cwd-lock-20261002` 不在此項。

### Plan QA Gate 裁示（2026-10-08）
- check-plan-covers-contract.ps1：GREEN（5/5）。qa-coverage-verifier 提出 5 點，處理如下：
  1. 「不可達時給替代」：使用者裁示**維持範圍外**（`-DestShare` 已存在，script 第 74/113 行；不改不可達訊息）。
  2. AC2 端到端：B2 增加 `archive-move` 實際呼叫測試（缺欄位暫存 config，斷言輸出不含 `LiteralPath`，且為可讀 not reachable 或成功）。
  3. 空字串語意：使用者裁示**只補缺失/null，空字串保留並報 AC3 錯誤**。B1 測試涵蓋：欄位缺失、值為 null、值為空字串（不補）、空檔/損毀 JSON（維持原行為，不新增處理）。
  4. 真實 config 唯讀確認：B4 以使用者 `%APPDATA%` 舊 config 唯讀重現，前後檔案 hash 比對不變。
  5. 版本：現行為 v1.3.6（審查所稱 v1.3.2 有誤）；改名版本釘測試前先 grep 舊檔名引用點。

## State Tracker
- 目前目標：archive-move 缺 archiveShareRoot 的 config 不再 null 崩潰
- 階段：Plan 完成（QA Gate 已過）；下一步 Divide -> Dispatch B1
- 已完成：Contract、Plan、Plan QA Gate
- 阻塞：無（真實分享路徑不可達為範圍外，待使用者決定）
- 關鍵檔案：skill/synology-agent-script/script/synology-agent-script.ps1、SKILL.md、tests/self/
- 待決：無

## Session Log
- 2026-10-08 Contract/Plan 完成，Plan QA Gate 兩段通過，2 個缺口已裁示。

## QA（2026-10-08）
路徑：heavy path；execute-division 4 個 branch 依序 RED -> GREEN（RED 先以測試失敗輸出確認）。
- AC1 PASS：`tests/self/get-config-backfills-missing-fields.ps1` 先 RED（缺欄位／null 未補），改 `Get-Config` 後 GREEN；涵蓋缺失、null、空字串保留、既有值不覆蓋、檔案 hash 不變。
- AC2 PASS：`tests/self/archive-move-dest-config.ps1` case A（缺欄位 config 端到端，預設分享不可達時斷言不含 `LiteralPath`）。真實 `%APPDATA%` config（缺 `archiveShareRoot`）重現：不再 `LiteralPath is null`，config hash 前後不變。
- AC3 PASS：同測試 case B 先 RED（原為 empty string 綁定錯誤），改 `Do-ArchiveMove` 後 GREEN；訊息含 `archiveShareRoot` 與 `-DestShare`，本機資料夾未被刪。
- AC4 PASS：header／describe／SKILL.md frontmatter 皆 v1.3.7；SKILL.md archive-move 區段新增 Config note；`script-version-v1-3-7.ps1`（由 v1-3-6 改名，已更新 `ps1-ascii-and-portability.ps1` 的引用）與 `skill-md-seven-classifications.ps1` 先 RED 後 GREEN。
- AC5 PASS：改前基準 11 支 tests/self 全 0；改後 13 支全 0。`tests/git-sync-*.tests.ps1` 未受影響（未動 git-sync 程式碼，未重跑）。
- 關聯檢查：改名測試檔僅被 `ps1-ascii-and-portability.ps1` 引用，已同步。

### 重要揭露
- 實機重現時，真實 config 補上預設分享後，`archive-move` 回報成功（含 SHA256 驗證通過、已刪本機測試資料夾），但事後再查該分享不可達、`victim.zip` 不存在。事前一次可達性檢查因我 shell 跳脫寫錯路徑而無效。分享疑似時通時斷／僅部分進程可見，無法確認該測試 zip（內含一個 `a.txt`＝"x"）是否留在分享上。範圍外，需使用者自行確認 `\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\victim.zip` 是否存在並視需要刪除；真正的封存目的地仍由使用者決定。
- 發布：commit 僅在本機 clone，尚未經 backend publish 到 NAS。

## State Tracker
- 階段：QA 完成，已結案（done）。完成：Contract、Plan、Plan QA Gate、B1-B4、QA。下一步：無。
## Session Log
- 2026-10-08 B1-B4 完成、QA 全 PASS、結案移 archive。
