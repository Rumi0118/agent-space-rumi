2026-08-28

把 TODO #6 todo-sync 改 skill class、#7 建立 synology-git-tools 統一 agent 介面 做一個 /home/jenkins/claude-skills/02-project/cases 叫 synology-git-tools管理更新之類的，然後把該做的已經做的規劃進去，都搬移進去之後再搜尋 TODO 看有沒有什麼東西也是要做一樣的內容也一併整理進去。

workspace-maintain 跟 synology-git-tools 方向完全不一樣：workspace-maintain 是要管理 git 上面的 SKILL，synology-git-tools 是要處理本地的 SCRIPT 運作。

---

2026-08-31：

> script-steward.ps1 baseline-per-local-path 陷阱（本次新發現：`git-write` 若用未曾 `git-read` 過的全新本機路徑會被拒絕「no baseline recorded」，須改用曾經 `git-read` 過的同一路徑）→ consolidate：補進 `execute-division` 的 `KNOWLEDGE.md` / `## KNOWLEDGE INDEX`
>
> 1. 記錄到 /home/jenkins/claude-skills/02-project/cases/synology-git-tools-maintain
> 2. 本地端 script-steward.ps1 要廢除改用 synology-git-tools

---

2026-09-02：

> （情境：push execute-item-tdd-maintain 的兩個檔案時，直接 git push 被 remote 拒絕，改走 synology-git-backend.ps1 的 write / push-files action，連續兩次都在 remote-lock 階段崩潰：`bash: -c: line 28: syntax error near unexpected token 'fi'`。手動 ssh/scp 繞過被權限分類器擋下。）
>
> 把問題記錄到 /home/jenkins/claude-skills/02-project/cases/synology-git-tools-maintain
> 剛剛你其他 session 都 push 成功了你再試一次

---

2026-09-02（架構邊界重拉）：

> 加到 /home/jenkins/claude-skills/02-project/cases/synology-git-tools-maintain 一起 maintain
> 兩個是前後端，記得拉好邊界，另外這樣子專案會需要改名稱
> 有兩個問題
>
> 1. synology-git-tools 包含了線上跟本地端的運作
> 2. synology-git-backend 跟上面不知道有沒有功能的重複
>
> 我想重新拉這個邊界，該怎麼做比較好
> 本地端的一包 synology git 的一包?
> 還要考量 /home/jenkins/claude-skills/01-intro/2. repo-clone 這邊的運作

> 我不要維護那麼多 skill
> 我要本地的一個 對線上的一個

（決策結果：本地端新資產命名為 `synology-agent-workspace`，取代 `synology-git-tools`；線上端 `synology-git-backend` 範圍不變。使用者選擇先記錄裁決方向，下次再正式走 asset-set + execute-division 執行。）

---

2026-09-18（`/project-run` 觸發指令逐字保存，依 `CONTRACT.md` J-4／`03-skills/execution/project-run` 步驟 0.0）：

> /home/jenkins/claude-skills/02-project/repeatable/asset-maintain/synology-agent-workspace-maintain
> 挑選專案的待辦內容，建議先執行項目
> 以"改善後有效果"或者"能快速完工"為優先考量
> 先確認內容是不真的需要處理

對應本次執行實例：`07-plans/sgb-readme-git-read-cjk-mojibake-caveat/`。

---

2026-09-25（整併 `permission-lifecycle-audit` 專案的決策記錄）：

初始整併請求：

> 幫我把 /home/jenkins/claude-skills/02-project/repeatable/asset-maintain/permission-lifecycle-audit
> 整理進 /home/jenkins/claude-skills/02-project/repeatable/asset-maintain/synology-agent-script-maintain
> 因為 permission-lifecycle-audit 的整理目標也是 synology-agent-script 所以就集中處理就好 並參考
> /home/jenkins/agent-workspace/_template 重新整理內容分布

AskUserQuestion 回答（釐清 `permission-lifecycle-audit` 實際稽核對象是 `permission-lifecycle` SKILL
而非 `synology-agent-script` 本身後，使用者對整併理由的回覆）：

> 我的想法裡「allow 彈跳視窗減少」落地會在 synology-agent-script

Plan-mode 對選取文字「allow 彈跳\n視窗減少」的訂正（逐字保留，此為最終定案的整併理由）：

> 目標讓 allow 彈跳視窗需要的步驟集中到 synology-agent-script，使 allow rule 只要允許
> synology-agent-script 就可以涵蓋大部分範圍

依此定案：`permission-lifecycle-audit/README.md`（5 條目標 bullet）併入本檔對應 README.md；
`permission-lifecycle-audit/USER-PROMPT.md`（本節之前、下方另一則歷史記錄即為其逐字內容）已
併入本檔；`permission-lifecycle-audit/STATE.md`（332 行）逐字搬入
`items/todo-permission-lifecycle-audit-merged-source-20260925.md`；6 個 self-check 測試腳本
搬入 `tests/self/` 並改名；整併完成後 `permission-lifecycle-audit/` 目錄不再獨立存在。

---

2026-09-25（併入 `permission-lifecycle-audit/USER-PROMPT.md` 全文逐字保留，含其原有分隔線與
日期標頭）：

在 02-project/repeatable/asset-maintain/ 下新建一個叫 permission-lifecycle-audit 的 repeatable project 子專案，依 asset-set 的 project kind 規格（README+USER-PROMPT+STATE），用來統一記錄 permission-lifecycle SKILL 的稽核信號現況，取代目前每次觸發就在 TODO.md 新增一筆的做法。

把 permission-lifecycle audit 稽核記錄從 TODO.md 累積條目改為統一寫入 02-project/repeatable/asset-maintain/permission-lifecycle-audit/ 這個新的 asset-set project-kind 專案；透過 asset-set 修改 permission-lifecycle SKILL；新 project 依 02-project/README.md 治理規範；走完整 execute-division + execute-item 流程；既有 TODO.md 裡的 permission-lifecycle audit 相關條目搬進新 STATE.md 存底後從 TODO.md 刪除。

AskUserQuestion 回答一：採用完整、正式的 execute-division + execute-item TDD 流程（design -> coverage-pass -> verify，真實 RED -> GREEN），而非輕量手動驗證。

AskUserQuestion 回答二：把既有 TODO.md 的 7 筆 permission-lifecycle-audit-signal 條目搬進新 STATE.md 存底後，從 TODO.md 刪除（而非留著不動）。

---

2026-09-08（使用者訂正專案方向，逐字保留）：

「因為 settings.json 是綁在機器上
現在我有好幾台電腦
你跟我說的那些數字都沒有意義
因為各台電腦都不一樣
現在的重點是整理機制
讓他的修正可以確實落實在各機器上然後讓彈跳視窗減少增加效率
兩個點

1. 可以允許的項目整合
2. 原本有設計一個 hook 擋住需要 allow 的操作改用不需要 allow 的做法

原本的整合目標我記得是上面兩個方向
先幫我調整整個專案目標是要往這邊運作」

---

2026-09-09（使用者澄清，逐字保留）：

「對 他是多機通用設計所以整合的結果跨機都可以使用
兩個不衝突阿」

---

2026-10-02（新增待辦 `todo-native-ssh-postpublish-verify-script-20261001.md` 的觸發訊息，
逐字保留）：

「已完成更新並 push 到遠端 agent-workspace repo（commit 74bb5c8，working tree 乾淨）。

本次全程改用原生 ssh/scp 直連遠端，繞過 synology-git-backend.ps1 wrapper——依既有記憶，透過
本機 git-bash 呼叫該 wrapper 的某些動作在 MSYS 路徑轉譯下可能回報假成功，用原生指令並以
sha256 比對本機/遠端內容一致後才 commit+push，確保這次落地是真的生效，不是假成功。

這件問題加到 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain 待辦事項
並標記為優先處理解決
讓這邊之後可以使用 script 做這些固定的動作」

---

2026-10-02（`/project-run` 觸發指令逐字保存，完成本待辦）：

> todo-native-ssh-postpublish-verify-script-20261001.md
> 完成他

對應本次執行實例：`items/todo-native-ssh-postpublish-verify-script-20261001.md`（收尾後移至
`archive/todo-native-ssh-postpublish-verify-script-20261001.md`）；走完整 Contract→Plan→
Execute→QA 光路徑（Tier 2），詳見該檔案全文。

---

2026-10-04（本次觸發指令逐字保存）：

> /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
> 依照 permission-lifecycle 處理 rule
> 記得我們核心目標是利用 script 減少 allow window 的跳出

對應本次執行內容：詳見 `items/todo-permission-lifecycle-audit-merged-source-20260925.md` 的
「2026-10-04 補充（第二次）」段落——user-wide 規則萬用字元合併（43→39）、`clean-project-rules`
專案層級去重（3523→2944）、新發現的 `settings.local.json` tab 字元路徑損毀缺陷，以及一批高頻
exec-log 規則新增被 Claude Code auto mode 分類器以「Self-Modification」擋下、留待使用者決定。

---

2026-10-15（使用者範圍裁示，逐字保存；對象 item：`items/todo-permissions-organize-uncheckable-command-prompts-20261014.md`）：

> 我的重點在於這邊 怎麼覺得你問的問題跟我想要的東西都沒有太大關係
> 讓 allow 請求不再一直跳出來
> 這種另外加規則的不要吧 自找麻煩嗎 專心處理我想要處理的事情就好了可以嗎

---

2026-10-15（使用者範圍裁示，逐字保存；回覆「Contract v4 範圍：A（只偵測＋改寫建議）／B（A＋預防規則）／B+（B＋item 原本就有的「腳本搭一條窄 allow rule」，AC 收斂到 item 原本列的三步）」）：

> B+

---

2026-10-15（使用者範圍裁示，逐字保存；回覆 gate-contract 對 Contract v5 的 FAIL 後提問「asset-set 的 runnable 英文檢查要不要進 Contract：要＝翻譯整個 permissions-organize.md 也算本次工作／不要」）：

> 要： 翻譯整個 permissions-organize.md 也算本次工作

---

2026-10-15（使用者範圍裁示，逐字保存；回覆 Plan 前提問「預防規則要放在哪裡」與「[UNCHECKABLE] 要不要也涵蓋 PowerShell 工具的命令」）：

> 預防規則落點：permission-lifecycle SKILL.md（Recommended）
> [UNCHECKABLE] 涵蓋範圍：也涵蓋 PowerShell

2026-12-02：
> 這個問題要記錄到 /home/jenkins/agent-space-rumi/project/space-install 或者 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain 這邊處理 應該要用 synology-git-backend 處理，機制應該在 space-install 就處理好不要害你踩雷
