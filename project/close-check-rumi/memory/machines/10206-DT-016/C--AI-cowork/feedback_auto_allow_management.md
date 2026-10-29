---
name: feedback-auto-allow-management
description: 自動允許規則的完整管理生命週期——新增時分類/評估、對話中反覆授權時主動建議、寫法偏好、累積觸發整併審核、執行前優先套用既有允許寫法。
metadata: 
  node_type: memory
  type: feedback
  originSessionId: aaf7e8f7-efa1-4c77-a001-c59b57811999
  modified: 2026-08-02T11:36:42.001Z
---

自動允許規則（`permissions.allow`）的完整管理生命週期。

## 規則 1：新增時寫入本機 settings

使用者說「加自動允許」時，寫入本機 `~/.claude/settings.json` 的 `permissions.allow` 陣列（立即生效）；若判定為單一專案適用，改寫入該專案的 `.claude/settings.local.json`。

**Why:** settings.json 是全域個人 auto-allow 的權威來源；settings.local.json 才適合裝一次性或專案特定規則。

**How to apply:** 使用者要求「加自動允許」時，先跑規則 5 評估（實用性/危險性）→ 依評估結果決定寫入位置（全域 settings.json 或專案 settings.local.json）與寫法。

## 規則 3：對話中反覆授權時主動建議

同一個或高度類似的操作（同工具、同或近似參數樣式），在**同一對話中被使用者手動核可 3 次以上**，主動建議：「這個操作已經授權 N 次了，要不要加自動允許？」

- 使用者說要 → 依規則 1 執行（含規則 5 評估）
- 使用者說不要 → 記住這對話不再問（同對話不重複建議同一個操作）

**Why:** 反覆同意同一件事等於用行動表達「不用每次問」，但沒明文說「加自動允許」Claude 會繼續問下去。主動辨識這個模式讓使用者省去每次都要開口的成本。

**How to apply:** 判斷「同或高度類似」的標準寬鬆一點沒關係（寧可多建議、不要漏），使用者說不要就不要再問。判斷時機是在完成當次授權動作之後，不是在請求授權時（避免打斷正在做的事）。

## 規則 4：規則寫法偏好——明確而非萬用

新增自動允許規則時的兩條寫法偏好：

**（a）Bash git 操作用 `git -C "<path>" <op>` 寫法，不用 `cd "<path>" && git <op>`**

- 只維護一組（`git -C`），對應 CLAUDE.md 對 git 呼叫的明確建議
- Claude 每次呼叫 git 都主動用這個寫法，遇到 `cd && git` 觸發 prompt 就是提醒改回來
- 不同時維護兩組寫法避免規則清單膨脹一倍

**（b）不用範圍過大的 wildcard 換取條目減少**

- ❌ `Bash(git -C "<path>" *)` 一條吃掉所有 git 操作——會放行 `reset --hard`、`push --force`、`branch -D`、`clean -f` 等破壞性操作
- ✅ 逐條列具體安全操作（status / add -A / commit -m * / push origin main / log* / diff* / fetch* / pull*）
- Wildcard 只用在**內容變異但操作本身安全**的位置（例如 `commit -m *` 只放行訊息變化，`log*` / `diff*` 是唯讀操作）

**Why:** 2026-07-18 整併 git 規則時發現：18 條 = 9 種操作 × 2 種寫法（git -C + cd && git），評估後只保留 9 條 git -C 寫法。用 `Bash(...*)` 全 wildcard 雖然只要 1 條但會擴權到破壞性操作，違反規則 3 邊界。

**How to apply:** 新增或審核自動允許規則時檢查兩點：(1) git 操作只用 `git -C` 寫法，不新增 `cd && git`；(2) 若使用者提議用全 wildcard 收斂，主動指出破壞性操作會被放行，建議改為逐條列具體操作。

## 規則 5：新增規則時主動評估「實用性」與「危險性」

Claude 在寫入新規則**之前**，主動評估並回報給使用者：

**（a）實用性**

- 使用頻率預期：反覆使用還是一次性？
  - 例：`Bash(grep -n "特定字串" 特定檔案)` 這種一次性指令 → **不值得加規則**（會累積成雜訊）
- 全域還是專案：規則跨專案都用得到 → 全域 settings.json；只對這個 project 有意義 → 專案 settings.local.json。

**回報形式**：「這條**實用性**：✅ 建議加全域 / ⚠️ 建議只加本專案 settings.local.json / ❌ 一次性建議不加」

**（b）危險性（爆炸半徑）**

- 是否涵蓋破壞性操作？（`rm -rf`、`sudo`、`push --force`、`reset --hard`、`branch -D`、`clean -f`、`chmod` 全域、`>` 覆寫敏感檔）
- Wildcard 範圍是否過寬？（例如 `Bash(git *)` 會涵蓋 `git reset --hard`）

**回報形式**：「這條**危險性**：✅ 安全 / ⚠️ wildcard 過寬建議收窄為 X / ❌ 涵蓋破壞性操作不建議加」

**決策權在使用者**：Claude 只評估並回報，使用者裁示後再依規則 1 寫入。

**Why:** 過去累積了 270 條 `settings.local.json` 規則沒審過，很多是一次性的 `grep -n`、`find -name` 這種——真點 always allow 那當下沒思考「這條長期有沒有用」。新增時強制評估能從源頭停止累積雜訊。

**How to apply:** 使用者說「加自動允許」時，Claude 先讀規則要新增的內容，跑 (a)(b) 兩項評估並列表回報，使用者看到後決定寫入位置和內容修改；之後才依規則 1 執行寫入。

## 規則 6：執行指令前先查有沒有已允許的寫法，優先套用

執行任何指令前，先檢查本機 `~/.claude/settings.json`／專案層 `.claude/settings.local.json` 的 `permissions.allow` 有沒有涵蓋這個操作的已允許寫法（同工具、同或高度相容的參數樣式）。有的話直接照那個已允許的寫法執行，不要換一種功能相同、但沒被允許的包裝方式去跑（會觸發不必要的確認提示，使用者得再等一次）。

- 例：已允許 `Bash(git -C "<path>" status)`，就不要寫成 `cd "<path>" && git status`（規則 4(a) 已有此例，這裡是把它推廣到所有工具，不限 git）
- 例：已允許 `Bash(npm run build)`，加了不影響行為的 flag（如 `--silent`）觸發新的字串比對而重新提示時，優先用已允許的原始寫法
- 例（2026-07-18 實例）：`git -C "<path>" add -A`、`commit -m *`、`push origin main`、`push nas main` 都個別允許，但寫成 `cd "<path>" && git add X && git commit -m "..." && git push origin main && git push nas main` 這種串接單一指令，**整串字面比對不會命中任何一條**（每條規則只涵蓋單一操作，不是整條複合指令），照樣跳確認。git 多步驟操作要拆成多個獨立 Bash 呼叫，每個呼叫各自用已允許的 `git -C` 單一操作寫法，不要用 `&&` 串起來一次下

**Why:** 使用者不想每次都要等確認，尤其是操作本身安全、只是措辞或參數包裝方式不同的情況。指令沒有實質風險變化時，用已知安全、已經允許過的寫法執行，等同於使用者已經用行動表示「這件事不用再問」；規則 4(a) 已經對 git 訂了這個原則，但範圍應該推廣到所有指令，不是只有 git 才這樣做。

**How to apply:** 動手執行前養成習慣先想「這個操作有沒有已經被允許的等效寫法？」，有就直接用；沒有完全對應但功能相近時，優先選最接近已允許寫法的參數組合。**邊界不變**：破壞性操作（`push --force`、`reset --hard`、`branch -D`、`clean -f` 等）永遠不能因為「找到看似類似的已允許規則」就繞過確認——這條只管「同一個安全操作的不同寫法」，不能拿來當作擴權到危險操作的理由。

## 規則 7：整併性審核由「累積條數」觸發

**每累積 20 條新規則後**，主動提醒使用者做整併審核（去重、覆蓋關係、失效規則）。此機制現由 `permission-lifecycle` SKILL 內建：hook 偵測 delta ≥ 門檻時自動加 TODO 條目。

**Watermark 記錄**：由本機 `permission-lifecycle` hook 系統維護（見 [[reference-permission-lifecycle-install]]），存於本機 `watermark.json`。

**觸發機制**：由 SessionStart / UserPromptSubmit hook 讀取本機 settings.json + settings.local.json 條數，`delta ≥ 20` 時透過 `todo-management` SKILL 加 TODO 條目（分類 `[maintenance]`）。詳細機制見 [[permission-lifecycle]] SKILL。

**Why:** 實用性和危險性是逐條特性（新增時判斷才有用），整併性是系統層面（累積到一定規模才會出現重複和覆蓋關係，逐條看時看不出來）。用條數而非時間觸發：條數才反映實際的「累積量」。20 條是「約 2-3 週實務累積」的估算，太少審核疲勞、太多回溯困難。用 hook 是因為純記憶機制在實測中證明不可靠——寫了規則不等於會被執行，涉及「每次事件後都要主動做某件事」的場景本來就該用 hook，不是規範文字。

**How to apply:** SKILL 內容見 [[permission-lifecycle]]。

---

## 規則 9：優先用內建工具，不用 Bash 等效指令

Claude Code 有多個內建工具已經涵蓋常見「查看檔案內容/列檔案/搜尋文字」用途，這些**不需要 Bash permission**、也**不受 wildcard 安全問題影響**（因為完全不進 shell）。

**強制替代對照**：

| 需求 | ❌ 不要用 Bash | ✅ 用內建工具 |
|------|--------------|--------------|
| 讀檔內容 | `Bash(cat file)` | `Read` |
| 讀前 N 行 | `Bash(head -N file)` | `Read` with `limit` |
| 讀後 N 行 / 特定行段 | `Bash(tail -N file)` / `Bash(sed -n 'X,Yp' file)` | `Read` with `offset` + `limit` |
| 搜尋文字內容 | `Bash(grep 'pattern' file)` | `Grep` |
| 找檔案 by 名字/pattern | `Bash(find dir -name '*.md')` | `Glob` |
| Python 一行式（debug / JSON 處理） | `Bash(python -c '...')` | 寫到 scratchpad → `Bash(python "C:/.../Temp/claude/*)`（narrow rule 已允許） |

**Why:** 用內建工具有三個好處——(1) 零 permission 問題（不進 shell）、(2) 結構化輸出（例如 Read 附行號、Grep 支援 output_mode）、(3) 效能（不 spawn subprocess）。用 Bash 版是「選錯工具」而不是「必要」。這條規則實質關閉了 wildcard target spec § 規則 8 的 8 個高風險 gap（原 12 條 wildcard 移除 8 條，改由內建工具承接）。

**How to apply:** 執行任務時 default 想 Read/Grep/Glob，只有它們做不到的情境（例如需要指令組合、需要副作用、需要 sudo 等）才 fallback 到 Bash。若過去累積的 Bash 呼叫習慣用了 cat/grep/find，主動改用工具版本、不視為「壞習慣改不掉」而繼續加 Bash 規則。

## 規則 10：採用固化 script 後、對應舊 auto-allow 規則的清理

當本機採用了固化 script（例：`skill-manager.ps1`、`synology-git-sync.ps1`），可以在 `~/.claude/settings.json` + `.claude/settings.local.json` 中移除被 script 涵蓋的舊 auto-allow 規則。目的：避免規則清單膨脹、讓「一支 script 一條規則」的固化收益真正實現。

判斷準則「本機實際採用了該 script 嗎？」——是 → 對應舊規則可以移除；否 → 保留。

### 各 script 對應的舊規則清單（供 review 參考、不是強制清單）

| 採用了 script | 可考慮清的舊規則 |
|---|---|
| **skill-manager.ps1** | `Edit(**/SKILL.md)` / `Write(**/SKILL.md)` / `Edit(**/CHANGELOG.md)` / `Write(**/CHANGELOG.md)`（改由 script 內部處理寫入） |
| **synology-git-sync.ps1** | 對應 SSH/SCP 到 GitLab claude-skills repo 的個別 git 操作規則（改由 script 一次處理，含 baseline guard）；保留 `log*` / `diff*` / `status*` 這類唯讀查詢 |

---

## 規則 8：Auto-allow wildcard 的目標規格（Target Spec）

**這條是規則 5「危險性評估」的技術判準**。所有 `Bash(cmd *)` / `PowerShell(cmd *)` 這類尾端 wildcard 規則，理想上要符合下列**四個安全屬性**——目前有已知 gap 未達成，記錄下來作為改進方向，而不是靠反覆 delete/add 修補。

### 四個目標安全屬性

**（S1）指令分隔字元隔絕**：wildcard 不應涵蓋 `;`、`&&`、`||`、`|` 之後的內容。理想上 `Bash(grep *)` 只放行單一 `grep` 呼叫，不放行 `grep foo; rm -rf /` 這種複合指令。

**（S2）重導向隔絕**：wildcard 不應涵蓋 `>`、`>>`、`<` 之後的內容。`Bash(echo *)` 不應允許 `echo x > /etc/passwd`。

**（S3）子命令參數隔絕**：允許某工具不代表允許該工具的破壞性參數。例：`Bash(find *)` 不應涵蓋 `find -delete` / `find -exec rm {} \;`；`Bash(python -c *)` 不應涵蓋任意 Python 程式碼（等同無限制 code execution）。

**（S4）path 邊界**：如果規則含具體路徑（如 `Bash(git -C "C:\<some-repo>" *)`），wildcard 不應允許溢出到別的路徑。

### 目前狀態（2026-07-18 兩階段處理）

**第一階段（發現問題）**：加了 12 條尾端 wildcard 到 settings.json，事後審核指出 Claude Code Bash 比對是字面 prefix + wildcard、不解析 shell 語法——S1（分隔字元）、S2（重導向）全滅，`find *` / `python[3] -c *` S3 也滅。

**第二階段（依 target spec 修正）**：
- **移除 8 條**（Idea D 落地：優先用內建工具，見 § 規則 9）：
  - `grep` → Grep 工具、`find` → Glob 工具、`cat`/`head`/`tail`/`sed -n` → Read 工具
  - `python -c` / `python3 -c` → 改用 scratchpad python 檔（narrow rule 已允許）
- **保留 4 條**（實務常用、無工具替代、爆炸半徑受限）：`ls *` / `wc *` / `mkdir -p *` / `echo *`

**保留 4 條的殘餘風險紀錄**（明文承認）：
- S1 未達（`Bash(ls foo && rm)` 仍會匹配）、S2 未達（`Bash(echo x > file)` 仍會匹配）
- 判斷 acceptable 的理由：Claude 這 4 個工具的典型用法**不涉及複合指令**（ls 就是 ls、mkdir 就是建目錄），實務誤觸機率極低
- 觸發回收條件：若 audit / process log 看到誤用實例（例如 Claude 生成過 `ls dir && rm ...`），該條立即移除

### 改進方向（Target State）

**理想收窄形式**（未來達成路徑）：
- **A：Claude Code 支援 shell-aware 比對**——例如 permission format 支援 `Bash(cmd, single-command-only)` 或 `Bash(cmd, no-redirect)` 等 metadata
- **B：pre-Bash hook 檢查**——在 permission 通過後、實際執行前，用 hook 攔截含 `;`/`&&`/`||`/`|`/`>`/`>>` 的複合指令要求重新確認
- **C：改用具體「不含破壞性參數的完整命令」**——例如把 `Bash(find *)` 換成 `Bash(find <path> -name * -type f)` 這種明確不含破壞性參數的形式（要一條一條列，收益比較少）
- **D：Claude 側自律**——強化「執行 Bash 前檢查是否含 shell metacharacter，含的話先 raise 給使用者」的行為規範，不靠 permission 系統擋

**推薦**：等 Claude Code 端出 A（shell-aware permission），或先實作 D（Claude 自律 + 對已允許 wildcard 的補強行為規則）。

### 邊界

- 這 12 條 wildcard **不是 rule 5 通過的產物**——是繞過 rule 5 直接加的錯誤示範。今天發現後**明文承認 gap**、加入本 target spec 追蹤改進、但不 delete 避免 delete/add 震盪
- 未來若要新增類似 wildcard，**強制先依 spec 檢查 S1-S4**，不通過的**不加**
- 已加的 12 條若後續發現實際被誤用（例如某次 audit 發現 log 顯示 Claude 用了 `cat file && rm ...`），**該條立即移除**，屬於「事實觸發」不算震盪

---

## 邊界

- 這些規則只管「一般自動允許規則的管理」，不涵蓋破壞性操作（`push --force`、`reset --hard`、`clean -f`、`branch -D` 等）——這類操作**永遠**要跳授權提示，不加自動允許
- 提醒是「建議」不是「執行」，使用者決定就是 final，不重覆推銷
- 規則 5 的「不通過」不等於「拒絕使用者請求」——是回報評估後由使用者決定改寫、換寫入位置、或維持原案強制加入
