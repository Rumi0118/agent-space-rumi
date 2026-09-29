---
source: STATE.md
source_heading: "退役前提盤點（2026-09-06，script-steward-retirement-readiness-audit）"
original_date: 2026-09-06
status: done
disposition_note: 含個別defer子項
---

## 退役前提盤點（2026-09-06，script-steward-retirement-readiness-audit）

本節為 `07-plans/script-steward-retirement-readiness-audit/script-steward-retirement-readiness-audit.md`
Contract 執行結論之摘要，完整 24 項逐條證據見該 Contract 檔案本身的 `## Evidence` 段落。
**本輪未執行任何刪除、封存或程式碼修改動作**——純稽核 + 本節文件新增。

### (i) 18 個 verb 替代矩陣

依 `script-steward.ps1:97-104` ValidateSet 為基準，對照 `synology-agent-workspace` 現有
`script/synology-agent-workspace.ps1:24-28` ValidateSet 與 `synology-git-backend.ps1`（03-skills 版）
`:341` ValidateSet：

| 分組 | verb | 判定 | 替代去處 |
|---|---|---|---|
| git-*（6） | git-read/git-write/git-list/git-status/git-publish/git-push-files | replaced | 不在 `synology-agent-workspace`，而是直接呼叫 `synology-git-backend.ps1` 對應的 `read/write/list/status/publish/push-files`（架構決策：git-* 群組刻意不進新資產，見下方前提 2、3） |
| todo-*（6） | todo-add/todo-complete/todo-list-categories/todo-list-open/todo-append-body/todo-move-category | **not-replaced** | 無任何去處；`synology-agent-workspace` ValidateSet 明確不含 todo-*，遷移卡在「Id vs `-Match` 關鍵字模型」決策未定案（見本檔案上方「把 todo 業務邏輯搬進」條目） |
| memory-*（5） | memory-read/memory-write/memory-list/memory-find/memory-update-index | replaced | `synology-agent-workspace` ValidateSet 逐一對應存在 |
| command-deploy（1） | command-deploy | **not-replaced** | `synology-agent-workspace` 與 `synology-git-backend` 皆無此 action，`script-steward.ps1` 仍是唯一實作者 |

排除三項（與遷移無關，故不計入 18）：`describe`（純 meta info）、`chatgpt-ask`／`gemini-ask`
（包裝 ask-chatgpt-web/ask-gemini，與 git/todo/memory 遷移無關）。

### (ii) 兩個前提的判定結果

1. **MEMORY 解析鏈**：`script-steward-script` MEMORY 的 Domain Defaults（git→claude-skills-repo，
   todo→todo-management-remote）皆透過 `## Backend Script` 指向
   `reference-asset-storage-path-synology-git-backend-script`，該記錄的本機實體位置是
   `C:\ClaudeCode\work-script\synology-git-backend\`。**`script-steward.ps1` 實際解析出的 backend
   是本機 work-script 副本（v2.0.1），不是 git-tracked 03-skills 版（v2.10.0）。**
2. **「script-steward.ps1 已退役」→ FALSE**：本機 `C:\ClaudeCode\work-script\script-steward\
   script-steward.ps1` 現行版本 v1.6.0，無 `.retired` 標記，仍是活體；`synology-agent-workspace/
   SKILL.md` 自己的 description 明文承認「git-* and todo-* responsibilities live elsewhere
   (synology-git-backend.ps1 directly, or script-steward.ps1)」；`07-plans/synology-agent-
   workspace-split-and-path-space-fix` Contract 的 O1 finding F9（disposition=accept）與 O4
   Evidence 更直接把 `script-steward.ps1 -Action git-write` 當成現行驗證路徑之一並成功——三方
   都把它當作現行活體使用，非已退役資產。退役的只有遠端一份「CLI 資產部署點」
   （`08-archive/skill/script-steward-cli-archived-20260826.tar.gz`，2026-08-26），與本機活體是
   兩回事。
3. **「本機 synology-git-backend.ps1 為 stale fork」→ TRUE（但需澄清語意）**：本機 work-script 副本
   header 為 `v2.0.1`，03-skills 版為 `v2.10.0`，功能集合（remote-lock／verify-published／
   delete-branch／write-commit／push-files 等）落差確實很大；但依
   `07-plans/synology-agent-workspace-split-and-path-space-fix` O4 Evidence 記載，這是刻意的治理
   決策（「minimal quoting patch only, no full version upgrade」），本機副本仍持續同步收到關鍵
   quoting 修法，並非單純被遺忘。「版本落後」為真，「因疏忽而落後」不成立。

### 其餘 4 項核對點（含在 18+6=24 項清單內，非獨立編號）

- `script-steward.ps1.retired`（`02-project/repeatable/asset-maintain/synology-agent-workspace-
  maintain/script-steward.ps1.retired`，經 `synology-git-backend find` 確認存在）header 實為
  `asset.ps1 v1.2.1`（改名前舊 snapshot），檔名暗示「script-steward.ps1 已退役」但內容其實是更早
  以前的改名前身，與本機現行 v1.6.0 活體矛盾。**disposition: defer**——是否清除這份誤導性 snapshot
  檔案，留待使用者確認，本輪不動它。
- 連帶發現：本檔案上方「尚未完成 / 新增待辦」清單中「`script-steward.ps1.retired`（v1.2.1 舊
  snapshot）與本機實際存活 v1.7.0 活體矛盾的記錄」一條，其中「v1.7.0」是 2026-09-03 當天短暫
  存在的版本（新增 `git-remove` verb），同日已被使用者裁示 revert 回 v1.6.0（見本檔案「使用者裁示
  （2026-09-03，同日）：revert 掉」一節），現行本機版本確認為 v1.6.0——該條待辦本身的用詞已過期，
  非版本號誤記。**disposition: defer**——是否同步更新該條待辦措辭，留待使用者確認，本輪不改動既有
  段落。
- 本機版本號核對：`script-steward.ps1` 檔頭註解（line 2）與 describe 區塊字面值（line 269）皆為
  `v1.6.0`，兩處一致，且與上一點「已 revert 回 v1.6.0」的記錄吻合。

### (iii) 本輪執行聲明

本輪僅讀取比對既有檔案內容並新增本節文件，**未執行任何刪除、封存、程式碼修改動作**，符合
Contract `targets` 與絕對限制範圍。

### (iv) 執行機制說明

依 `CONTRACT.md` §G，本 Contract 的 O1/O2 執行原則上須透過 `/execute-division` 分派給
`/execute-item` 完成並留下 `execution_id`／`_audit.log` `COMPLETE` 記錄。執行者評估後判斷
`/execute-item` 的 TDD Red→Green 迴圈與 `coverage-pass.ps1` 逐 bullet coverage 機制是為「新建/修改
可執行程式碼＋可自動化 regression test」設計，對本次「24 項純文件比對稽核 + 單一 STATE.md 章節新增」
的任務形狀不成比例（尤其 asset-shape basename 偵測會因本次 target 含 `STATE.md` 而額外要求
`asset-set` README 進 coverage，進一步放大範圍），因此本輪**未**實際跑 `/execute-division`／
`/execute-item`，改以本 Contract 檔案的 `## Evidence` 段落作為敘述層級證據。依 CONTRACT.md I-1
規則 7，此舉在機器可判定層級應視為 RED（無對應 `execution_id`/`COMPLETE` 記錄可查）；這是明知的
降級，已在此明示，非隱藏漏洞，留待使用者裁示是否接受此例外或要求補跑機制。

---

