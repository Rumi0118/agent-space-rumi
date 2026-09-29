---
source: STATE.md
source_heading: "待辦 (sub-item: lines 145-182)"
original_date: n/a
status: done
---

- [x] **`git-list` action 壞掉（已修復並驗證，2026-09-01）**：`synology-git-tools.ps1` 呼叫 `Invoke-Backend @{ Action='list'; RemotePath=$RemotePath }` 曾拋
  `Invoke-Backend : 無法將類型 "System.Object[]" 的 "System.Object[]" 值轉換為類型 "System.Collections.Hashtable"`（PSInvalidCastException），
  懷疑是這條呼叫路徑上 hashtable literal 被拆成 array 而非直接以 hashtable 傳遞給 `Invoke-Backend`。
  2026-08-30 一個 session 要列遠端 one-shot 目錄內容時直接撞上此 bug，
  被迫繞道改用 raw ssh/scp 完成整輪上傳與目錄操作，多花了好幾輪工具呼叫才找到繞過路徑
  ——即本 case 已知的「停止手打 identity 參數」問題的反例：這次不是嫌麻煩才用 raw ssh，
  是封裝本身先壞掉才被迫退回 raw ssh。（發現於
  `02-project/one-shot/20260830-sgb-lock-and-coverage-gap` 拆分作業）

  **根因（2026-08-31 sgb-lock atomic-write-publish 分支調查確認，範圍比原記載更大）**：
  這不是 `git-list` 專屬的問題，而是 `synology-git-tools.ps1` 的 `Invoke-Backend` 函式本身
  的簽章錯誤——`function Invoke-Backend { param([hashtable]$Args) ... }`，把參數命名為
  `$Args` 撞上 PowerShell 保留的自動變數 `$args`，導致 hashtable 綁定完全失敗。孤立最小
  重現（與呼叫哪個 backend action 無關）：
  ```powershell
  function Test-Args { param([hashtable]$Args) Write-Host ($Args.GetType().FullName) }
  Test-Args @{a=1;b=2}
  # 拋出：無法將類型 "System.Object[]" 的 "System.Object[]" 值轉換為類型 "System.Collections.Hashtable"
  ```
  影響範圍是全部 `git-*` action（`git-read`/`git-write`/`git-list`/`git-publish`/
  `git-push-files` 皆共用同一個 `Invoke-Backend`），不是只有 `git-list`。

  **修法（已套用）**：把 `Invoke-Backend` 的參數名從 `$Args` 改為 `$BackendArgs`（本機與遠端程式碼
  皆已確認修好，`KNOWLEDGE.md` 有記錄）。

  **驗證結果（2026-09-01，execution_id `exec-20260901-sgt-b2-verify`，五個 action 逐一實測，
  不引用既有 `tests/self/sgt-b2-args-fix.ps1` 作為佐證——該測試路徑設定有本機帳號名地雷且只測
  git-status，覆蓋率不足）**：

  | action | 結果 | 驗證方式 |
  |---|---|---|
  | git-read | PASS | 讀取本檔案，sha256 與直呼 backend 的結果比對相符 |
  | git-write | PASS | 寫入 scratch 檔後 git-read 讀回，逐位元組相符 |
  | git-list | PASS | 列出 `02-project/one-shot/` 目錄，無錯誤 |
  | git-publish | PASS | jenkins host（rumi725p.synology.me）`git ls-remote origin master` 取得的 hash 與本機 `rev-parse` 取得的 commit hash `d3dc1b9cf406860de348e06d397432cc5cff9cf2` **完全相同**（非僅祖先關係），另以 `git merge-base --is-ancestor` 交叉確認 exit 0，未見 exit code 與 ancestry 矛盾 |
  | git-push-files | **FAIL** | `ParameterBindingValidationException`：`synology-git-backend.ps1` 的 `-Action` ValidateSet（`status,read,write,list,remove,publish,describe,rev-parse,diff-paths,find,grep,archive-plan,revert-and-sync`）**從未包含 `push-files`**，`synology-git-tools.ps1` 的 `Do-GitPushFiles` 呼叫的是一個 backend 從未實作過的 action。這是與 `$Args` 無關、獨立存在的能力缺口，不因這次的 bug 修復而解決，見下方新增待辦條目。錯誤發生在參數綁定階段，未觸及 SSH/檔案傳輸，對 remote 無副作用（已用 git-list 確認 scratch 目錄未見該檔案落地） |

  結論：**「git-* actions 全部正常」的舊敘述不成立**，正確狀態是 4/5 PASS、git-push-files FAIL（見下方新增待辦）。上方「已完成」段落已同步更新。
