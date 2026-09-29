---
source: STATE.md
source_heading: "2026-09-06 新增待辦：`background-git-pull` hook 失敗完全靜默（三層消音）"
original_date: 2026-09-06
status: done
---

## 2026-09-06 新增待辦：`background-git-pull` hook 失敗完全靜默（三層消音）

**來源**：`20260830-sgb-lock-closure-decision` Contract（`07-plans/20260830-sgb-lock-closure-decision/20260830-sgb-lock-closure-decision.md`，round4 QA 核准，commit `69b9b35`）O3(b) 執行，disposition: defer——因為原始出處
`02-project/one-shot/20260830-sgb-lock/RECORD.md`（該 one-shot 專案本節執行後將標記為
`02-project/one-shot/(done)20260830-sgb-lock/RECORD.md`）屬於一次性專案資料夾，結案後不適合作為
長期追蹤待辦的唯一落點，故完整複製原始問題描述至此，作為可長期追蹤的落地點。

**與遠端鎖同源問題**：都是「同步機制在多 session 環境下出錯，但錯誤沒有任何一條路徑會浮現」。

`~/.claude/hooks/background-git-pull/sessionstart-pull.ps1` 全文只有 12 行，其中三處讓失敗無法被察覺：

```powershell
$ErrorActionPreference = 'SilentlyContinue'      # 1. 吞錯誤
$null = Start-Job { ... git pull --ff-only 2>&1 }  # 2. 丟背景 job，輸出被 $null 接走，
                                                   #    沒有任何 Receive-Job
exit 0                                            # 3. 無論結果一律回 0
```

**2026-08-30 實測的實際後果**：本機 clone 有 8 筆未 push commit（分支分岔），`pull --ff-only`
依定義不可能成功，實跑得到

```
hint: Diverging branches can't be fast-forwarded
exit code: 128
```

也就是它**每次 session 都跑、每次都失敗、失敗從不外露**。結果是本機 clone 一路落後到 24 筆，
而在那棵樹上讀 code 下的結論全都建立在過期快照上（本輪實際發生一次，被使用者當場質疑才發現）。

最容易誤導的是：`fetch` 那半段**是成功的**（`origin/master` 有更新到最新），只有 merge 失敗。
所以 `git log origin/master` 看起來很新、工作區卻是舊的，兩者可以差二十幾筆而沒有任何徵兆。

**兩個修法方向**（需裁示）：

1. 讓失敗可見——`Receive-Job` 的結果寫進 log（例如
   `~/.claude/hooks/background-git-pull/last-pull.log`），或在非 0 時留一行 marker 供下次
   SessionStart 檢查後提示。
2. 對「分岔」這個狀態主動示警——本 clone 依 `01-intro/README.md` 的定義是**唯讀消費端**
   （寫入一律走 backend `write` + `publish`），所以本機出現領先 commit 本身就是異常，
   值得明確報出來而不是靜默略過。

**判斷完成的方法**：人為在 clone 上造一筆本機 commit 使其分岔，開新 session，確認該失敗
以某種形式可被看見（log 檔有記錄，或 session 內有提示）；而不是像現在一樣只能靠人察覺
「怎麼一直是舊的」。

**disposition: defer**（不在 `20260830-sgb-lock-closure-decision` Contract targets 範圍內修復，該
Contract targets 僅含 `02-project/one-shot/20260830-sgb-lock/**`、`(done)` 後路徑、與本檔案本身——
本檔案的新增僅為「落地追蹤」，不代表已修復）。留待後續獨立分支或本 case 自身維護週期處理。

**disposition 更新為 done（2026-09-11）**：已由 `02-project/one-shot/20260911-background-git-pull-silent-failure/` 走 `/project-run` 全流程（Contract → QA 8 輪計畫審核核准 → 執行 → 執行後 QA 複審）修復，機制修法（同步化 `Start-Process` 取代 `Start-Job`、失敗可見性 log、UTF-8 編碼安全防護）與安裝方法（`01-intro/02-repo-clone/install-background-git-pull.ps1`）均已落地，歸屬 SKILL 為 `03-skills/execution/background-git-pull/`。詳見該一次性專案的 Contract 全文
`07-plans/background-git-pull-silent-failure/background-git-pull-silent-failure.md`。

**第三方依賴（2026-09-05 使用者確認裁決）**：若上述 permission-lifecycle 新增的 §B hook 需要部署到四台機器，走的是既有 `01-intro/03-hook-check` 的「必要 hook 清單」機制——**不需要新設計**，`01-intro/03-hook-check/README.md` 與 `run-check.ps1` 目前已經用同一套表格慣例列出 `permission-lifecycle` 現有 3 個 hook（session-start / pretooluse-block / userpromptsubmit）與 `synology-git-backend` 的 version-check hook，新規則只要照樣加新的表格列（Label/File/CmdFrag）即可讀到要裝哪些 hook。這份清單本身的維護歸屬 `claude-skills-install-method` 專案（`02-project/repeatable/asset-maintain/claude-skills-install-method/`），不歸 permission-lifecycle 或本專案——執行到這一步時，兩份新 hook（本項目若有新增 hook 亦同）都要記得在 `claude-skills-install-method` 底下同步補上 `01-intro/03-hook-check` 的對應列，而不是漏掉或誤以為屬於各自 Contract 的收尾工作。

**明確排除於本項目之外**：使用者原始構想中的「擴大 `git-guard` 成全域封鎖 commit/push」已完全放棄；既有 `git-guard`（只擋 `git@git.synology.inc:snq/`、`git@git.synology.inc:synology/` 這兩個公司 namespace，`rumilu/`（本 repo 所在的個人 fork）明文豁免）維持原樣不動——它保護的 repo/namespace 跟這次要解決的 `claude-skills` 內容衝突問題完全無交集，不應混為一談。

**未決事項（已裁決，見 Contract 決策記錄 D1/D2）**：新動作獨立命名為 `write-commit`，不併入
`write`/`push-files`（理由：write 的既有文件承諾「never commits」，push-files 是多檔 batch
容錯模型，皆不適合共用）。三份部署點是否合併：本輪確認本機並無獨立分岔副本需要維護——只有
git-tracked 的 03-skills／06-utils 兩份，本機透過既有 clone+Junction 機制直接消費其中一份的
實體內容，不存在需要合併的「第三份」；`C:\ClaudeCode\work-script\synology-git-backend\` 與
`script-steward.ps1` 是另一組獨立問題（非本專案「三份部署點」懸案的一部分），去留另案處理
（spawn_task task_adfc8d9e）。

**第三方依賴補充判斷（2026-09-05，本輪執行後）**：本輪未新增任何 hook，因此上方「第三方依賴」
段落點名的 `01-intro/03-hook-check` 清單補列義務本輪不觸發——該義務仍等待 permission-lifecycle
那條獨立 `/project-run` Contract 真的新增 §B hook 時才會觸發。

**Priority**：Medium-High（源頭是一次治理違規事件的補救設計，且多 session 併發已知反覆造成 publish 卡關/衝突）

**來源**：2026-09-05 對話 `/grill-me` 逐輪紀錄；原始暫存進度文件 `07-plans/permission-lifecycle-git-guard-consolidation/` 因框架整個過時（曾誤框成「全域封鎖」「歸口 permission-lifecycle」）已依 `TAXONOMY.md` 壓縮封存至 `08-archive/plans/permission-lifecycle-git-guard-consolidation-archived-20260905.tar.gz`，本條目取代其內容。

---

