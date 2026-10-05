# 2026-10-05 待辦：/permissions-organize 瘦身為僅第一段 permission-lifecycle 稽核，並部署進 agent-space-rumi

## 背景

`/permissions-organize`（原始版本目前只存在本機 `C:\Users\Synology\.claude\commands\permissions-organize.md`，
尚未收進 `agent-space-rumi/commands`）原先設計分三段：第一段 permission-lifecycle §C-3 稽核、第二段
delegation-maintenance §禮5 健康檢查、第三段 MEMORY 同步。本次 session 手動跑過一輪第一段後，使用者
比對原始 command 定義，做出以下裁示：

1. 第二段的關注點已經併入 `agent-framework/commands/close-session-check.md` 的 Intent 2
   （Token-saving opportunities：consolidate into script/skill/command），不需要在本 command 重複。
   （已實地讀取 `close-session-check.md` 內容核對，Intent 2 確實涵蓋「觀察到的重複操作 -> 建議收斂
   成 script/skill/command」這個性質，與原第二段「確認 delegation surface 都有對應 allow rule」
   是同一類關注點的不同顆粒度，可視為已整合。）
2. 第三段 MEMORY 同步「對跨機協作不利」——使用者明確否決，不恢復。
3. 固定回報格式保留。
4. 原始版本另外帶兩個 stale bug：hook script 路徑寫死 `C:\Users\rumilu\...`（這台機器實際帳號是
   `Synology`）、第二段引用已退役的 `script-steward.ps1`（已失效 2026-09-12，見 MEMORY
   `feedback-use-script-steward-for-git-not-raw-backend`）。這兩個 bug 隨第二段整段移除自動解決。

## Contract

**範圍**：
- 重寫 `/permissions-organize` 成僅含第一段 permission-lifecycle §C-3 稽核 + 固定回報格式；hook
  script 路徑改走 permission-lifecycle SKILL §C-3 既有的 `<permission-lifecycle-hook-script>` MEMORY
  slug 解法，不在 command 本身硬編碼（根治重複維護兩份路徑導致漂移的根因，而非只修正路徑字串）。
- 新檔案落地到 `agent-space-rumi/commands/permissions-organize.md`（目前尚不存在，為新增，非覆寫）。
- 在 `agent-space-rumi/install/manifest/install-items.json` 新增一筆 `type: command` 項目，讓
  `/space-install`／`/space-verify` 既有的 manifest-driven 流程自動涵蓋這個新 command。
- 本次任務記錄為 `synology-agent-script-maintain` 專案的一筆待辦，全程依 `/project-run` 走
  Contract -> Plan -> Execute -> QA。

**路徑判斷**：改動對象是 `agent-space-rumi`（個人工具 repo），不是 `agent-framework` 下的共用治理
檔案；範圍侷限在單一 command 定義 + 一筆 manifest 項目 + 一筆待辦記錄，但涉及多個檔案、需要完整
書面計畫才能動手 -> **Light path / Tier 2**。

**驗收標準**：
1. `agent-space-rumi/commands/permissions-organize.md` 存在，內容只含第一段稽核 + 固定回報格式，
   不含第二／三段，不含任何寫死的單機路徑。
2. `install-items.json` 新增的 `permissions-organize` 項目 schema 與既有 `close-check-rumi` 項目一致
   （`id`/`type`/`source_subpath`/`deploy_target`）。
3. 本機 `C:\Users\Synology\.claude\commands\permissions-organize.md`（目前的舊版）透過既有
   manifest-driven 部署機制（`bootstrap-install.ps1`）同步更新為新內容，不另開第二條手動覆寫管道。
4. 所有遠端寫入透過 `synology-git-backend.ps1` 的 SSH 管道完成（`write-commit`），不直接從 Windows
   端 `git push`（依 MEMORY `feedback-gitlab-via-jenkins` 的 GitLab/Jenkins-only 鐵則）。
5. QA 階段：本機尚未部署 `/contract-check`（已知缺口，見
   `items/todo-framework-manifest-missing-contract-check-20260930.md`），依本專案既有 precedent
   （`archive/todo-native-ssh-postpublish-verify-script-20261001.md`）改採對上述 1-4 項逐項人工稽核，
   如實記錄結論，不虛報 GREEN。

## Plan（Tier 2，完整書面計畫）

**改動檔案清單**：
1. `agent-space-rumi/project/synology-agent-script-maintain/items/todo-permissions-organize-stage1-reorg-20261005.md`
   （本檔案）——Contract/Plan/Execute/QA 逐階段累加內容，每階段各自一次 `write-commit`。
2. `agent-space-rumi/commands/permissions-organize.md`（新增）——重寫後的僅第一段版本。
3. `agent-space-rumi/install/manifest/install-items.json`——新增一筆 `permissions-organize` command
   項目，schema 比照既有 `close-check-rumi` 項目。
4. 本機 `C:\Users\Synology\.claude\commands\permissions-organize.md`——不手動覆寫，改為執行完
   2、3 後直接跑本機 `install/script/bootstrap-install.ps1`（`/space-install` 底層腳本），讓既有
   manifest-driven 部署機制把新內容複製進來，驗證其確實把本機這份舊版換成新版；不另開一條手動
   覆寫管道，避免兩套部署邏輯並存漂移。
5. `agent-space-rumi/project/synology-agent-script-maintain/STATE.md`——完工後在已完成索引表加一筆
   （本任務整個 Contract -> Plan -> Execute -> QA 在同一 session 內走完，不先進待辦索引表再收尾）。

**不改動**：`install/space-install.md`、`install/space-verify.md` 本文——已實地讀過兩份檔案全文，
內容是純粹對 manifest 的通用 driver（呼叫 `bootstrap-install.ps1`／`sync-status.ps1`+`deploy-item.ps1
-Op check`，帶固定 `-ClonePath`／`-ManifestPath` 覆蓋參數），沒有逐項列舉部署項目，所以不需要（也
不應該）逐項加文字——對這兩份文件做文字編輯反而會破壞其既有的通用設計。manifest 註冊（上方第 3
項）就是使用者要求的「加到 space-install.md/space-verify.md」在這個架構下的正確落地方式：下次跑
`/space-install`／`/space-verify` 時這個新 command 會自動被涵蓋，不需要這兩份文件本身知道它的存在。

**執行順序**：2 -> 3 -> 跑 `bootstrap-install.ps1` 驗證本機套用 -> 把驗證結果記錄進本檔案 Execute
區塊 -> STATE.md 收尾 -> QA（人工逐項稽核，見上方驗收標準第 5 項）。

**遠端寫入方式**：全程用 `synology-git-backend.ps1` 的 `write-commit`（單檔原子 write+commit+push），
不用 `publish`，避免掃到遠端目前另一個 session（`close-check-rumi` 專案）留下的未提交雜訊（本次
Contract 階段 commit 時已實測遇到：`project/close-check-rumi/STATE.md` 未提交異動＋一個未追蹤檔案，
用 `-IgnoreNoise` 繞過；該 session 的內建 `git pull --rebase` 仍被同一批雜訊卡住，改手動 SSH
`git push origin HEAD` 完成最終推送，符合已知缺口記錄
[[feedback_git_backend_publish_ignorenoise_rebase_gap]]）。那批雜訊是別的 session 的進行中工作，
不屬於本次範圍，不應被我的 commit 意外掃入或處理。

## Execute

依 Plan 順序實際執行，commit 序列（`agent-space-rumi`，全程 `write-commit -IgnoreNoise` + 手動 SSH
`git push origin HEAD` 繞過被雜訊卡住的內建 `pull --rebase`，已知缺口見
[[feedback_git_backend_publish_ignorenoise_rebase_gap]]）：

| Commit | 內容 |
|---|---|
| `fe8a53c` | 待辦 Contract |
| `203b80d` | 待辦 Plan |
| `7bf57e3` | 新增 `commands/permissions-organize.md`（僅第一段版本） |
| `bf29741` | `install-items.json` 新增 `permissions-organize` command 項目 |

1. **新 command 檔**：已新增 `agent-space-rumi/commands/permissions-organize.md`，內容只含第一段
   permission-lifecycle §C-3 稽核 + 固定回報格式，hook script 路徑改走 SKILL 本身的
   `<permission-lifecycle-hook-script>` 解法，不再硬編碼單機路徑。
2. **manifest 註冊**：先用 `-Action read` 下載現有 `install-items.json` 建立 baseline，再追加
   `permissions-organize`（`type: command`，schema 比照 `close-check-rumi`），`write-commit` 落地。
3. **本機套用驗證**：執行 `install/script/bootstrap-install.ps1`（未帶參數，沿用腳本預設）。
   本機 clone 原本落後遠端多個 commit（含另一個同時在跑的 `close-check-rumi` session 的大量
   archive 搬移異動），`sync-status` 判為 `OUT_OF_DATE`，fast-forward pull 乾淨成功、無衝突。
   部署層逐項 check 結果：`synology-git-backend: OK`／`synology-agent-script: OK`／
   `permission-lifecycle: OK`／`space-verify: OK`／`space-install: OK`／
   `close-check-rumi: MISMATCH -> OK`／**`permissions-organize: MISMATCH -> OK`**，
   `RESULT: OK -- all manifest items deployed and verified`。確認本機
   `C:\Users\Synology\.claude\commands\permissions-organize.md` 已被覆寫成新版（內容逐字核對一致，
   僅有 CRLF/LF 換行符號差異，屬本機 clone 既有已知噪音見
   `items/todo-agent-space-rumi-local-clone-autocrlf-noise-20261002.md`，非部署缺陷——deploy-item.ps1
   自身的 MISMATCH->OK 判定才是權威結果）。
4. **`space-install.md`／`space-verify.md` 本文**：依 Plan 判斷，未編輯，manifest 註冊即完成涵蓋。

## QA

本機尚未部署 `/contract-check`（已確認 `C:\Users\Synology\.claude\commands\contract-check.md` 不存在，
只有 `agent-framework/skills/contract-check/` 原始碼、未經 manifest 部署成可用 slash command；已知
缺口見 `items/todo-framework-manifest-missing-contract-check-20260930.md`）。依本專案既有 precedent
（`archive/todo-native-ssh-postpublish-verify-script-20261001.md`），改採對 Contract 驗收標準五項
逐項人工稽核：

| # | 驗收標準 | 結果 | 依據 |
|---|---|---|---|
| 1 | `permissions-organize.md` 僅含第一段+固定回報、無寫死路徑 | PASS | Execute §1；內容逐字核對 |
| 2 | manifest 新項目 schema 比照 `close-check-rumi` | PASS | Execute §2；`id`/`type`/`source_subpath`/`deploy_target` 四欄位一致 |
| 3 | 本機透過 manifest-driven 機制同步更新 | PASS | Execute §3；`bootstrap-install.ps1` 回報 `permissions-organize: MISMATCH -> OK` |
| 4 | 遠端寫入全程走 `synology-git-backend.ps1` SSH 管道 | PASS | 5 個 commit（`fe8a53c`/`203b80d`/`7bf57e3`/`bf29741`/`0d07352`）皆經 `write-commit`；內建 `pull --rebase` 被同時段另一 session 的雜訊卡住，改用的手動 push 步驟本身仍是在 rumi725p 遠端主機上對 `git.synology.inc` 執行 `git push`（SSH 執行，非 Windows 端直接 `git push`），未違反鐵則 |
| 5（本列） | QA 誠實記錄 | PASS | 本表即為人工逐項稽核紀錄，未虛報 `/contract-check` 已跑或 GREEN |

**結論：5/5 PASS，判定 GREEN。**

**副作用記錄（非本任務範圍，如實記錄不隱藏）**：本次 Execute §3 的 `bootstrap-install.ps1` 執行同時
fast-forward 拉入了另一個同時段 session（`close-check-rumi` 專案）大量未相關的 archive 搬移/
item 新增異動（101 個檔案、見 pull 輸出），純屬本機 clone 原本落後所致的正常同步結果，與本任務
無因果關係，不在本次驗收範圍內，不另外處理。
