---
name: project-backup-maintain
description: "workflow-backup repo 雙遠端備份機制（GitHub origin + NAS）的現況追蹤——同步狀態、落後原因、I-1 hook 相關事故；機制的操作方法見 claude-backup SKILL"
metadata:
  type: project
---

## 用途

追蹤 `C:\ClaudeCode\workflow-backup` 這個 git repo 的雙遠端備份（GitHub `origin` + NAS `nas`）**現況**——兩邊是否同步、若不同步是落後幾個 commit、卡住的原因、有沒有人在處理。

跟 `claude-backup` SKILL 的分工：SKILL 只描述「怎麼做」（push/pull 流程、lock 協議、初始設置），不記狀態；本專案只記「現在是什麼狀況」，不重複 SKILL 已有的操作說明。

## 備份機制基準資料

> 來源：`claude-backup` SKILL（2026-09-09 查證仍為現況）

- **repo**：`C:\ClaudeCode\workflow-backup`（standalone git repo）
- **origin**：GitHub `git@github.com:Rumi0118/claude-code-work.git`
- **nas**：NAS bare repo `Z:/Claude-code-work/claude-workflow-backup.git`（透過 SMB 掛載的 `Z:` 存取，NAS 側未開 SSH）
- **NAS push lock**：`Z:\Claude-code-work\.push-owner`（JSON，含 `session_id`/`machine`/`claimed_at`，10 分鐘 TTL），由 `workflow-backup-git.ps1` 自動管理，手動操作時要自己照協議走
- **日常 push 工具**：`C:\ClaudeCode\work-script\scripts\workflow-backup-git\workflow-backup-git.ps1`（`-Action commit-push`，`-Files` 精準指定，`-AllFiles` 僅限大規模重構）
- **CONTRACT.md I-1 Enforcement**：規則寫在 `CONTRACT.md`／`CONTRACT.rules.json`，掛在 NAS `claude-workflow-backup.git/hooks/update`（A 級 Gate，只有 NAS 側有這個 hook，**GitHub 沒有**，所以同一個違規 commit 可能「origin 過、nas 不過」）：

  | # | 規則 |
  |---|---|
  | 1 | `## Contract` commit 必須早於 (a) `## Evidence` commit，且 (b) 任何觸及 `targets` 的 commit |
  | 2 | 任一 outcome 缺 evidence、任一 finding 缺 disposition |
  | 3 | `audit` 型的 `checked` 與 scope 總量不符，或缺 `enumeration` |
  | 4 | `fix` 型缺 `audit_ref`，或所指 audit 不存在 |
  | 5 | Contract 區塊在 Evidence 出現後被修改，且 commit 前綴非 `contract-amend:` |

## 已知限制／踩雷

### NAS hook 只檢查「commit 順序」，不是檔案內容——不是單純 SMB 覆蓋

NAS 雖然是透過 SMB 掛載的路徑，但 `nas` remote 本身是 git bare repo，push 走的是 git 物件與 ref，還會經過 `hooks/update` 的內容檢查（見上表）。**這不是「把資料夾複製過去覆蓋」**——即使檔案最終內容一致，commit 的歷史結構不符合 I-1 規則一樣會被擋，force push 也一樣，因為 force 只影響 ref 的 fast-forward 檢查，不會跳過 `update` hook 的內容驗證。2026-09-09 事故正是誤把這個當成單純檔案同步、實際處理起來發現複雜度遠高於預期的來源。

### 多 session 共用同一個本地 repo，沒有各自的 clone

這台機器上所有 Claude Code session 操作的是**同一個** `C:\ClaudeCode\workflow-backup` working directory，不是每個 session 各自 clone 一份。這代表：
- 任何 session 都可能在你查完狀態之後、動手前，已經在同一個分支上推了新 commit（見下方事故案例）
- working tree 裡隨時可能混著其他 session 未 commit 的半成品（home-assistant 搬移、creditcard 暫存檔等）——修復 NAS 落差時絕對不能用 `add -A`

## 事故案例

### 2026-09-09：d14018d 違反 I-1 規則 1，NAS 落後，rebase 修復但使用者中途喊停

**背景**：處理「刪除 `sikulix-game-automation` 資料夾又跑回來」的問題時，發現該資料夾的刪除與相關死連結修復從未 commit（只在檔案系統層級刪除）。整理後用 `workflow-backup-git.ps1 -Files ...` 一次 commit（`d14018d`）定案，包含新建的 `plans/game-wait-click-fail-reduction/`（含 `## Contract`）跟它的 `evidence/2026-09-08-waitclick-fail-catalog.md` **綁在同一個 commit**。

**結果**：`origin` push 成功（GitHub 沒有 I-1 hook），`nas` push 被拒絕：
```
remote: REFUSE: I-1 規則 1（Contract 必須先於 Evidence）
remote:   問題：plans/game-wait-click-fail-reduction/evidence/2026-09-08-waitclick-fail-catalog.md
          在 plan 'game-wait-click-fail-reduction' 尚無 Contract commit 的情況下被推入
remote:   修法：先 commit game-wait-click-fail-reduction.md（含 ## Contract 段），再 commit evidence/。
```

**修復嘗試**：既然 `d14018d` 已經是 origin/main 的一部分（已公開），不能直接 amend。原計畫：`git reset` 回到 `d14018d` 前一個 commit、拆成兩個 commit（先 Contract 檔、後其餘含 evidence 的檔案）、force-push 覆蓋。

**中途發現風險升級**：重新 `git fetch` 才發現另一個仍在跑的 session（Pokecard，`pokecard-f10-fix-audit` 工作）已經在 `d14018d` 之上疊了 7 個新 commit（`49ac4c9` ~ `54db8c5`）。這代表要拆分 `d14018d` 得連同這 7 個不相關的 commit 一起 rebase + force-push，風險比原本高很多。

**使用者當下決策**：先確認過那個 session 是否還在跑（`isRunning` 一度顯示 `true`，之後才轉 `false`／`.push-owner` lock 釋放），確認沒人在動之後，同意繼續：
1. 用非互動手法把 `d14018d` 拆成兩個新 commit（`5e0ada4` 只含兩份 plan 的 Contract 檔 → `6b461c8` 含 evidence 檔案與其餘所有修復），逐步用 `git diff --quiet` 驗證樹狀內容跟原本一致
2. 把後續 7 個 commit 依原順序 cherry-pick 接上，驗證最終樹狀內容跟原本的分支尖端逐位元組一致
3. 準備好 `git branch -f main tmp-split` + `git push --force-with-lease=main:<origin舊tip>` 三行指令交給使用者執行——**這一步被 `permission-lifecycle` 分類器擋下**（force push 類指令規定要使用者自己手動跑，即使先前已經口頭同意）

**最終決定（使用者，2026-09-09）**：使用者反應「太複雜了」，質疑「NAS 不是 SMB 直接覆蓋嗎」——才發現使用者原本的心智模型是單純檔案同步，不是 git 歷史結構修復。解釋清楚落差來源後，使用者選擇**今天先不管 NAS**，GitHub 已經是完整正確狀態，NAS 落差不影響資料安全，本地已保留 `tmp-split`（重建好的乾淨分支，樹狀內容與 origin/main 一致）與 `backup-pre-split-54db8c5`（原始 tip 的安全備份）兩個本地分支供之後接續使用，不需要重算。

**教訓**：
- 新 plan 的 commit 一律先只 commit 該 plan 的 `.md`（含 `## Contract`），evidence／targets 修改另外 commit——見 [[feedback_contract_before_evidence_commit_split]]
- 多 session 共用同一 working directory 時，任何「準備動手修復」跟「實際動手」之間都要重新 `ListAgents` + `git fetch` 確認風險前提沒變
- 跟使用者溝通 git 內部機制問題時，先確認對方的心智模型（例如「NAS 是不是純檔案同步」），落差沒說清楚會讓使用者誤判複雜度、產生不必要的挫折感

## 待處理

NAS 落後 origin 8 個 commit（`5a6e986` → `54db8c5`），現況與具體下一步見 `runtime/RESUME.md`。

## 關聯

- `claude-backup` SKILL——備份機制操作方法（push/pull 流程、lock 協議、初始設置）
- root `CONTRACT.md`——I-1 五條規則全文
- [[feedback_contract_before_evidence_commit_split]]（個人 memory）——這次事故固化出的規則
