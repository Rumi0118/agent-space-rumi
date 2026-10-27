# todo: `permission-lifecycle` 實際生效的 hook 副本完全不在 manifest 追蹤範圍內，`/space-verify` 的「6/6 OK」沒有涵蓋它

**來源**：原記錄於 `close-check-rumi` 專案 item 10（`close-check-rumi-item-10-permission-lifecycle-live-hook-untracked-by-manifest.md`），2026-10-01 搬移整併至本專案，逐字保留原文。

**狀態**：待辦（結構性缺口記錄，尚未裁示處理方向）

以下為原 item 10 逐字內容：

---

## 現象

2026-09-30（同日第六次執行）步驟 1（`/close-session-check` Intent 1）過程中，核對
`permission-lifecycle` 的部署現況時發現：這台機器上 `permission-lifecycle` 這個 hook 有**兩個互不相干、
不同步的部署位置**：

1. `C:\Users\User\.claude\skills\permission-lifecycle\`——`install-items.json` manifest 內
   `id: permission-lifecycle` 追蹤的目標（`source_subpath: skill/permission-lifecycle`，
   `deploy_target: skills/permission-lifecycle`），是 repo 內容的 junction，`/space-verify` 步驟 2
   對它做 `deploy-item.ps1 -Op check` 會回報 `OK`（junction 狀態正確即算過關）。這個位置本身另外
   還有一個獨立問題：頂層與 `hooks/` 子資料夾各自有一份 `hook-pretooluse-block.ps1`，兩者內容不同步
   （頂層仍保留 `git reset --hard`/`git clean -f`/`git push --force` 三條硬擋規則，`hooks/` 子資料夾
   版本已移除，只剩註解提及）——但這只是「repo 來源樹裡兩份檔案不同步」，不是本項要記錄的問題。
2. `C:\Users\User\.claude\hooks\permission-lifecycle\hooks\hook-pretooluse-block.ps1`——用
   `grep -rn "hook-pretooluse-block" settings.json` 確認，這才是**實際掛進 `settings.json` 的
   PreToolUse hook**、每次工具呼叫真正執行的那一份。用 PowerShell `Get-Item` 檢查其所在目錄
   `LinkType` 為空——**是一個真實、獨立的資料夾，不是 junction**，代表它從來不會隨 repo 更新自動同步。
   對 `install-items.json`（`agent-framework`、`agent-space-rumi` 兩邊的 manifest 都查過）做
   `grep -rln "hooks/permission-lifecycle"` 完全沒有任何一筆——這個路徑**沒有被任何 manifest 項目
   追蹤**，`deploy-item.ps1`／`/space-verify` 步驟 2 根本不會檢查它。

也就是說：`/space-verify` 回報「6/6 manifest 項目皆 OK」時，驗證的是 `skills/permission-lifecycle`
這個 junction 本身的連結正確性，但**完全沒有驗證 `hooks/permission-lifecycle` 這份真正在執行、且已知
與 repo 來源版本脫鉤的獨立副本**是否過期、是否與治理資產的最新政策一致。`close-check-rumi` 專案另記載過
（item 5）「本機實際部署生效的 hook 副本是過期版本」（落後 21 個 commit、仍保留已被上游移除的三條硬擋規則）
正是指這份 `hooks/permission-lifecycle` 副本——item 5 記錄的是「這次觀察到它是舊版」的具體事實，本項要記錄的是
更底層一層的**結構性缺口**：manifest 完全沒有機制去追蹤/更新這個路徑，就算這次手動修好版本落差，
下次 repo 政策再改，這裡還是會無聲地繼續用舊版，`/space-verify` 仍然只會回報「6/6 OK」。

## 為什麼 agent 不能直接處理

- 修法牽涉治理層決策，不只是「補一行設定」：可能的方向至少有兩種——(a) 把
  `install-items.json` 新增一個項目、把 `C:\Users\User\.claude\hooks\permission-lifecycle` 也改造成
  junction 指向 repo 內容，讓它跟 `skills/permission-lifecycle` 一樣自動同步；(b) 維持獨立部署，但在
  manifest／`deploy-item.ps1` 補上一種新的檢查邏輯，定期比對這份獨立副本與 repo 來源內容是否一致。
  兩種方向對「`~/.claude/hooks/` 這個目錄到底該不該被 junction 化」有不同的安全性/維運假設（hook
  目錄若整個變成 junction，某些工具鏈或啟動流程是否依賴它是實體目錄尚不確定），agent 不應該自行
  選邊決定並動手改動 `settings.json` 實際掛載的 hook 路徑結構——這屬於會影響**每一次工具呼叫**
  安全攔截機制是否生效的變更，風險等級高，需要使用者本人判斷要選哪個方向、或是否有其他考量
  （例如：是否有意讓 hook 部署路徑刻意獨立於 repo，作為防止 repo 內容被污染就直接影響攔截邏輯的
  隔離設計，而非單純疏漏）。
- 即使只是「先讓 manifest 追蹤現況、不急著改成 junction」這種最小改動，也需要先確認
  `deploy-item.ps1` 對非 junction 部署目標（例如改用純檔案內容比對，像 `type: command` 項目那樣）
  是否已支援，還是需要先擴充腳本——這已經超出單純記錄待辦的範圍，屬於需要規劃的功能開發。

## 建議下一步

使用者決定下列兩個方向之一（或其他方案），再指示 agent 動手：

1. 把 `C:\Users\User\.claude\hooks\permission-lifecycle` 也改造成 junction（比照
   `skills/permission-lifecycle` 的模式），並在 `install-items.json` 新增對應項目，讓
   `/space-verify`／`/space-install` 一併涵蓋這個路徑。
2. 維持獨立部署（如果有意讓 hook 執行路徑與 repo 隔離），但在 manifest 補上一種新的「內容比對」
   檢查項目（比照 `type: command` 的檔案內容比對邏輯），讓 `/space-verify` 至少能偵測到「這份副本
   已經落後 repo 來源」而回報非 `OK`，不再是目前這種完全不檢查、永遠回報過關的狀態。

與 `close-check-rumi` item 5（本機實際部署生效的 hook 副本是過期版本）相關但不是同一項：item 5 記錄的是
「這次觀察到 `hooks/permission-lifecycle` 副本內容過期」這個一次性事實發現，本項記錄的是「manifest
架構本身沒有機制追蹤這個部署路徑」這個結構性缺口——即使 item 5 的版本落差被手動修好，本項描述的
缺口仍然存在，兩者需要分開追蹤、不可合併視為同一項處理掉。

---

**另補充**：本項與同份 `todo-permission-lifecycle-audit-merged-source-20260925.md` 第 119 行「`hooks/`／
`script/` 子目錄遷移不完整」、第 121 行「本機 SKILL.md 版本落後 repo」兩項經核對後確認不重疊——那兩項
記錄的是「已知落後、已知不同步」的具體事實，本項記錄的是「manifest 追蹤機制本身對這個部署路徑完全
視而不見」的結構性缺口，層次不同，故獨立成檔，不併入既有條目。

---

## 2026-10-04 補充：`C:\Users\Synology` 機器同一問題再現 + 新發現上游 repo 自身也有過期重複檔

### 現象再現（C:\Users\Synology）

依使用者指示「依照 permission-lifecycle 處理 rule」檢查本機（`C:\Users\Synology`）時，確認與本項記錄的
結構性缺口完全一致：

- `C:\Users\Synology\.claude\hooks\permission-lifecycle\`（`hook-pretooluse-block.ps1` 等 4 支檔案：
  `hook-pretooluse-block.ps1` / `hook-userpromptsubmit-analysis-check.ps1` / `lib-analysis.ps1` /
  `permission-lifecycle-clean.ps1`）是**平鋪（flat）結構、非 junction**，與
  `skills/permission-lifecycle`（已正確 junction 到 `agent-space-rumi` repo）完全脫鉤。
- 內容確認落後：仍保留 `git reset --hard`／`git clean -f`／`git push --force` 三條硬擋 regex（使用者已於
  2026-09-30 明確要求移除，canonical 端已反映在 commit `6075b6a`），且缺少 v1.12.0 的 `-Force` 授權檢查
  （rule b）與 Job 1 的 Bash+PowerShell 雙工具擴大範圍。
- `hook-session-start.ps1` 與 `analyze-execution-log.ps1` 兩支**未**在 `hooks/`／`script/` 子目錄出現過
  新版，比對後確認本機這兩支內容本來就與 canonical 一致，不需同步。

**已處理**：將 canonical 現行版本（取自 `hooks/`／`script/` 子目錄，見下方新發現）的 4 支檔案內容複製到
本機 `hooks\permission-lifecycle\`（平鋪結構維持不變，只換內容，不動 `settings.json` 的 hook 路徑登記，
因為登記的路徑本來就是平鋪路徑），覆寫前先備份舊版到
`hooks\permission-lifecycle\archive\pre-sync-20261004\`。另外補上本機 `settings.json` 原本缺少的
`Read`／`Write`／`Edit(C:\Users\Synology\.claude\hooks\permission-lifecycle\**)` 三條 blanket allow
rule（原本只有 `hooks\execute-core\**` 有對應規則，`permission-lifecycle` 這份完全沒有——這點直接呼應
使用者本次指示的核心目標「利用 script 減少 allow window 跳出」：日後若需手動編輯這個 runtime 目錄的檔案，
不會再跳確認提示）。

同步後實測確認 hook 已生效：撰寫本節文字時，命令中出現「`-Force`」字樣，立刻被本機剛同步好的
`hook-pretooluse-block.ps1` 的 rule (b)（v1.12.0 新增、對 raw command 不剝引號比對）擋下，證實新版
hook 確實在跑且邏輯正確（這也是為何本節草稿改經由 Write 工具寫入，而非 Bash heredoc）。

### 新發現：canonical repo (`agent-space-rumi/skill/permission-lifecycle/`) 自己也留著過期的根目錄重複檔

核對本機落差來源時，用 SSH 直接比對 `agent-space-rumi` repo 內的檔案才發現：**canonical repo 自己的
v1.10.0 `hooks/`／`script/` 子目錄重構從未完成收尾**——根目錄與子目錄同時存在重複檔案，且內容不同步：

| 檔案 | 根目錄版本 | 子目錄版本 | 何者為現行 |
|---|---|---|---|
| `hook-pretooluse-block.ps1` | 過期（仍有三條硬擋+無 -Force 檢查） | `hooks/hook-pretooluse-block.ps1`（現行） | 子目錄 |
| `hook-userpromptsubmit-analysis-check.ps1` | 過期 | `hooks/hook-userpromptsubmit-analysis-check.ps1`（現行） | 子目錄 |
| `lib-analysis.ps1` | 過期 | `script/lib-analysis.ps1`（現行） | 子目錄 |
| `permission-lifecycle-clean.ps1` | 過期 | `script/permission-lifecycle-clean.ps1`（現行） | 子目錄 |
| `hook-session-start.ps1` | 現行（無子目錄版本） | 不存在 | 根目錄 |
| `analyze-execution-log.ps1` | 現行（無子目錄版本） | 不存在 | 根目錄 |

這解釋了「為什麼不只一台機器的 `hooks/permission-lifecycle` runtime 會意外同步到舊版」：即使哪天有人
（或某個自動化）想要「補手動同步」，若直接抓 repo 根目錄下的同名檔案（最直覺的路徑），抓到的其實是
**repo 自己留下的過期副本**，不是真正的現行版本——必須知道「`hooks/`／`script/` 子目錄優先、根目錄
同名檔案已淘汰」這個未被任何文件明講的潛規則才不會抓錯。

**與既有兩項的關係確認**：
- 與本項（manifest 追蹤缺口）：同一結構性問題的新一次具體再現（新機器），佐證問題尚未解決。
- 與 `todo-permission-lifecycle-audit-merged-source-20260925.md` 第 119 行「`hooks/`／`script/` 子目錄
  遷移不完整」：原本只知道「不完整」，這次補上**具體是哪 4 支檔案新舊不一致、哪 2 支無子目錄版本**的
  明細，且確認子目錄版本必為現行（非兩邊都可能是現行、需人工判斷的曖昧狀態）。
- **本次未處理**：repo 自己的根目錄過期重複檔清理（刪除 4 支過期根目錄檔）——這會影響所有依賴
  `agent-space-rumi` junction 的機器與未來新機器安裝，屬於會動到共用 repo 內容的異動，且
  `cowork/permission-lifecycle.zip` 等 cowork 封裝檔是否也引用根目錄路徑尚未查證，風險範圍未完全
  釐清，留待使用者裁示後再處理，不在本次自行代為執行。

### 待裁示

1. 要不要順手清掉 canonical repo 根目錄的 4 支過期重複檔（`hook-pretooluse-block.ps1` /
   `hook-userpromptsubmit-analysis-check.ps1` / `lib-analysis.ps1` / `permission-lifecycle-clean.ps1`），
   只留 `hooks/`／`script/` 子目錄版本 + 兩支本來就沒有子目錄版本的根目錄檔
   （`hook-session-start.ps1` / `analyze-execution-log.ps1`）？
2. 本項原建議的兩個長期方向（junction 化 vs manifest 內容比對檢查）是否裁示；本次只做了「手動內容同步
   + 補 allow rule」這個最小修復，結構性缺口本身仍未解決，下次 canonical 再更新、本機又會無聲落後。

## 2026-10-05 補充：進一步釐清 `$DATA_DIR` 這一行永遠不可能單純「同步」，因為兩邊目錄結構本質不同

`/close-check-rumi`／`/permissions-organize` 本輪（`C:\Users\Synology` 機器）重新 diff 本機
`hooks/permission-lifecycle/` 平鋪結構 vs canonical `agent-space-rumi/skill/permission-lifecycle/`
的 `hooks/`／`script/` 子目錄版本，發現 2026-10-04 補充記錄的「已處理：複製 canonical 內容」這個修復
本身帶有一個先前沒寫明的限制：

- canonical 的 `hooks/hook-pretooluse-block.ps1`／`hooks/hook-userpromptsubmit-analysis-check.ps1`／
  `script/permission-lifecycle-clean.ps1` 內部都用 `$DATA_DIR = Split-Path $SCRIPT_DIR -Parent`——
  因為這些檔案在 canonical 結構裡**本來就活在 `hooks/`／`script/` 子目錄**，資料檔（`execution-log.jsonl`
  等）要放在上一層，才能跟同樣活在頂層的 `hook-session-start.ps1`／`analyze-execution-log.ps1` 共用
  同一份資料。
- 本機 `hooks/permission-lifecycle/` 是**平鋪**結構（4 支檔案都直接放在同一層，沒有 `hooks/`／
  `script/` 子目錄），若原封不動複製 canonical 內容過來，`Split-Path $SCRIPT_DIR -Parent` 會指到
  `hooks/permission-lifecycle/` 的上一層（也就是 `C:\Users\Synology\.claude\hooks\`），完全跑錯目錄。
- 這就是為什麼 2026-10-04 的同步必須**額外**把這一行改回 `$DATA_DIR = $SCRIPT_DIR`（本次
  `/permissions-organize` 任務核對時確認這個改動確實只存在本機，從未「漂移」或「忘記同步」——它根本
  不是應該同步的內容，是結構不同所以必然需要的永久性差異）。

**結論**：只要本機維持平鋪結構、canonical 維持巢狀結構，`$DATA_DIR` 這一行在兩邊會**永遠不同**，
這不是需要修正的 bug，而是本項待裁示方向 1（junction 化、統一結構）沒有採納前的必然代價。這進一步
佐證方向 1（junction 化）如果採納，可以連這個「每次同步都要記得手動改一行」的隱性負擔一併解決；如果
維持方向 2（獨立部署+內容比對檢查），比對邏輯需要能排除/允許這一行的既知差異，不能單純整檔 diff
判斷「不一致＝過期」。

## 2026-10-27 捨棄（/auto-project-run 第 13 輪）

前提已不存在：permission-lifecycle 的部署方式已改，本檔描述的未追蹤 hooks 副本不再存在（2026-10-27 第 13 輪盤點確認）。
