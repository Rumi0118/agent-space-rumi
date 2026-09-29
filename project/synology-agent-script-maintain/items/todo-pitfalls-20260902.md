---
source: STATE.md
source_heading: "踩雷 / 工具限制（2026-09-02）"
original_date: 2026-09-02
status: todo
---

## 踩雷 / 工具限制（2026-09-02）

- **`write` / `push-files` 在 remote-lock（v2.6.0+）階段偶發性當機：`bash: -c: line 28: syntax error near unexpected token 'fi'`**：2026-09-02 在 `06-utils/claude-tools/synology-git-backend.ps1`（此時 auto-skill-sync 已把本機安裝版本帶到 v2.7.0）連續兩次呼叫 `-Action push-files`（同一組 2 個檔案、同一 `-FileMapFile`），皆在**尚未進到任何 scp 階段前**就以這個錯誤中止；`-Action write` 對單一檔案也重現同一錯誤。錯誤是**未被腳本自己的 `throw` 包裝的原始 PowerShell NativeCommandError**（不是 `Invoke-SSH` 慣用的 `"FAIL step: ..."` 格式），錯誤堆疊指向腳本本體第 307 行，即 `Invoke-SSH-Silent`：
  ```
  function Invoke-SSH-Silent {
      param([string]$RemoteCmd)
      $out = & ssh -o LogLevel=ERROR -p $Port -i $sshKeyPath "${SshUser}@${RemoteHost}" $RemoteCmd 2>$null
      if ($LASTEXITCODE -ne 0) { return '' }
      return ($out -join "`n").Trim()
  }
  ```
  **根因假說（尚未在 remote 端逐行確認，但高信心）**：`Invoke-SSH`（非 silent 版本）呼叫 `& ssh ...` 前後有 `$prevEAP = $ErrorActionPreference; $ErrorActionPreference = 'Continue'` 包住（程式碼註解也解釋了原因：PS 5.1 下 native command 的 stderr 若不特別處理，會被轉成 ErrorRecord 並讓 `$?` = false）。但 `Invoke-SSH-Silent` **沒有這層保護**，只靠 `2>$null` 抑制 stderr——而腳本頂部第 248 行是全域 `$ErrorActionPreference = 'Stop'`，這代表 native command 只要吐出任何一行 stderr，就會在 `2>$null` 生效前先被轉成**終止性例外**直接炸出整支腳本，`if ($LASTEXITCODE -ne 0) { return '' }` 那行永遠不會執行到。
  這條路徑目前只有一個呼叫點會構造多行 bash 腳本（`Enter-RemoteLock` 的 `$acquireCmd`，`if mkdir ... else if [ ! -f owner ] ... stat -c %Y ... fi` 巢狀結構，剛好 28 行，跟錯誤訊息的 `line 28` 吻合）。這支腳本本身逐行檢查過語法完全正確（已用完全相同內容手動組字串貼給 `ssh` 直接跑，ACQUIRED 成功、無錯誤），懷疑是**多 session 併發搶鎖時的競爭視窗**：`else` 分支對 `$ownerFile` 跑 `stat -c %Y` 或 `cat` 時，若剛好另一個 session 同時 heartbeat/release 把該檔案摸掉或整個 lockDir 被 `rm -rf` 掉，`stat`/`cat` 對已消失路徑報錯 → 觸發上述 EAP=Stop 未被 guard 的 crash。目前 repo 上同時間有大量其他 session 在 commit（`git log` 顯示同一時段湧入數十筆不相關 commit），並發程度足以支撑這個假說。
  **重現方式**：`-Action push-files`（或 `write`）在 repo 併發活躍時呼叫，對同一組 identity params 連續呼叫兩次皆重現。
  **建議修法**：`Invoke-SSH-Silent` 補上跟 `Invoke-SSH` 一致的 `try { $prevEAP=...; $ErrorActionPreference='Continue' } finally { 還原 }` 包裹，讓 `2>$null` 真正有機會生效，不被全域 `Stop` 搶先炸掉。修完後建議刻意製造併發鎖競爭（兩個 session 同時對同一 RemoteRoot 呼叫 mutating action）驗證不再崩潰。
  **暫時繞法**：本次繞過 `write`/`push-files`，改用 `synology-git-backend.ps1 -Action publish -Paths ...`（若已能手動把內容放上 remote）或請使用者確認是否要授權直接 `scp`/`ssh` 手動走一輪 add/commit/pull --rebase/push（跳過有問題的 lock-acquire 路徑）。

- **`synology-git-backend.ps1` 完全沒有 rename/move action，且 `list`/`remove`/`find`/`grep` 也有跟上面「未加引號」同源的 bug（2026-09-02，嘗試把 `02-project/one-shot/20260825(done)-skill-registry-migration` 改名成 `(done)20260825-...` 時發現）——quoting 部分已解決（2026-09-04 O3/O4 redo），move/rename action 部分仍然開放**：

  這條是把上面第 373 行「上游 TODO 已記：`[tooling] synology-git-backend 支援 git mv/rename`」那筆從「知道要做」推進到「確認範圍、有具體修法」：

  1. **無 rename/move action——仍未解決，非本輪範圍**：contract（見腳本開頭註解）只有
     `status/read/write/list/remove/publish/describe/rev-parse/diff-paths/find/grep/archive-plan/revert-and-sync/push-files`，
     沒有任何一個能把遠端一個路徑改名/搬移到另一個路徑——目前唯一做法是繞過 backend 直接
     `ssh ... git mv`，跟第 373 行記的「無 remove-directory」是同一類「backend 覆蓋不到、只能繞道」缺口。
     **disposition: defer**——2026-09-04 O3/O4 redo（`07-plans/synology-agent-workspace-split-and-
     path-space-fix`）的 Contract scope 明確界定為「含空白/特殊字元路徑的 quoting 修復」，不含新增
     action；新增 `move` action 是獨立的功能開發工作，需要另開 Contract，此處維持待辦不變。
  2. **quoting bug 不只 `write` 也不只 `sha256sum`/`mkdir`/`git status` 三處，`list`/`remove`/`find`/
     `grep` 這些 action 組 remote command 字串時，`$target`/`$fullPath` 全部直接內插、完全沒加單引號
     ——已解決（2026-09-04 O3/O4 redo）**：
     實測：對含括號的路徑 `02-project/one-shot/20260825(done)-skill-registry-migration` 呼叫
     `list`，遠端 bash 直接把 `(done)` 當語法解析，回報 `syntax error near unexpected token '('`，
     整個 action 中止（連「找不到路徑」的正常錯誤訊息都出不來）。空白字元已知會炸，這次確認
     `()` 這類 shell 特殊字元一樣會炸，範圍比先前記錄的「含空白路徑」更廣，凡 remote path 含
     shell 特殊字元（空白/括號/引號/`$`/`*` 等）的 action 呼叫都可能中招。
     **已解決**：`list`（`ls -1 --file-type '$target'`）、`remove`（`test -e '$fullPath'`、
     `rm -rf '$fullPath'`）、`find`/`grep`（組 `$cmd` 時的 `'$target'`——這兩個是 grep pattern
     結構性看不到的「隱藏於賦值行」bug，本輪額外回溯每個以變數為 `-RemoteCmd` 引數的呼叫點才找到，
     見 Contract Evidence 的 finding F14/F15）全部補上單引號。三個實體部署點（06-utils／
     03-skills／本機 work-script 副本）皆已套用，並對一個真實含空白**且**一個含括號的路徑各自
     跑過 `list`/`find`/`grep` 驗證成功（詳見 07-plans 同名 Contract 的 O3/O4 Evidence，含修復前
     `NOT_FOUND: .../sub` 這類截斷錯誤與修復後正確輸出的對照 transcript）。

  **修法**：
  - 新增 `move` action：仍為待辦，disposition=defer（見上方第 1 點）。
  - ~~把 `list`/`remove`/`find`/`grep` 這幾個 action 裡沒加引號的 `$target`/`$fullPath` 一併補上
    引號~~ **已完成**（見上方第 2 點）。
  - 更新 `describe` 的 capabilities 列表、header 文件註解、版本號：本輪已在 header 補充「Space/
    special-char path quoting」說明段落並將版號自 v2.7.0 -> v2.8.0（06-utils/03-skills）、
    v2.0.0 -> v2.0.1（本機 work-script 副本）；`describe` 的 capabilities 清單本身未變動（本輪
    未新增/移除 action，只修既有 action 內部的 quoting），故未另外修改。
  - `synology-git-tools.ps1`（上層 wrapper）：此 wrapper 已於本專案更早的 O1/O2 執行中封存/改名為
    `synology-agent-workspace`，且新資產刻意不吸收 `git-*` action 群組（見同一 Contract 的 O1/O2
    Evidence），故「比照補上 `git-move` action」這句已不適用於現況，維持 defer（隨上方第 1 點的
    `move` action 一起處理，屆時的載體是 `script-steward.ps1` 的 `git-*` 群組，不是已封存的舊
    wrapper）。
  - **驗證要求**：已於 2026-09-04 O3/O4 redo 完成（含空白與含括號的真實路徑各執行 `list`/`find`/
    `grep`，見 Contract O4 Evidence）；`move` action 因尚未實作，「`list` → `move` → `publish`
    全流程」驗證仍待該 action 補上後才能進行，非本輪範圍。
  （該目錄 `20260825(done)-skill-registry-migration` 改名一事本身仍未執行，理由不變：仍需要
  `move` action 才能不繞過 backend 直接手動 `ssh mv`。）

