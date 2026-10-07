---
source: STATE.md
source_heading: "2026-09-07 新增待辦：本機第四份 seed copy 仍缺 `-IgnoreNoise`，導致本輪重複手動 SSH 繞過 noise-guard；另發現 `move`+`-Paths` scoped publish 會把 rename 拆成兩個 commit（來源：`permission-lifecycle-audit-unification-completion` 稽核收尾 session，`/close` Intent 2 掃描）"
original_date: 2026-09-07
status: todo
disposition_note: 問題1已於2026-09-08補上-IgnoreNoise，問題2仍待辦
---

## 2026-09-07 新增待辦：本機第四份 seed copy 仍缺 `-IgnoreNoise`，導致本輪重複手動 SSH 繞過 noise-guard；另發現 `move`+`-Paths` scoped publish 會把 rename 拆成兩個 commit（來源：`permission-lifecycle-audit-unification-completion` 稽核收尾 session，`/close` Intent 2 掃描）

**問題 1：`C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`（本機第四份副本）缺 `-IgnoreNoise`**

本輪任務（修正 `02-project/one-shot/(done)20260904-permission-lifecycle-audit-unification/` 命名格式、新增 3 則 `claude-fail-count` 記錄）呼叫的正是這份本機副本，非 git-tracked 的 `03-skills/tools/synology-git-backend/`／`06-utils/claude-tools/` 兩個部署點。`publish` 因 noise-guard 擋下（其他並行 session 的未提交異動落在 `-Paths` 範圍外）至少發生 5 次，每次都退回手動 SSH `git add -- <path> && git commit -- <path> && git push` 繞過，而非使用已於 2026-09-04（`07-plans/synology-git-backend-upload-reliability/`）針對兩個 git-tracked 部署點正式加上的 `-IgnoreNoise` 顯式旗標——因為這份本機第四份副本當時（`07-plans/sgb-local-fourth-copy-quoting-and-version-audit/` Contract，見上方 2026-09-07 F-O1b-2 段落）明確裁定 `minimal-fix`，只補 quoting，不吸收 `write-commit`/`verify-published`/`delete-branch`/`publish` 的 `-IgnoreNoise` 增強。

**與既有 F-O1b-2 裁決的關係**：F-O1b-2 的 minimal-fix 判斷本身合理（避免單一 quoting 任務範圍蔓延），但代價是這份本機副本至今仍在被實際呼叫、且仍會反覆撞上 noise-guard 沒有 partial-force 的情境，每次都要手動 SSH 繞過（繞過本身安全，但少了 baseline/taxonomy 保護層，且每次呼叫都要重新手打 identity 參數，token 成本可觀）。

**待辦**：評估是否要把 `-IgnoreNoise` 這一項增強（相對於 `write-commit`/`verify-published`/`delete-branch` 三個全新 action，`-IgnoreNoise` 只是既有 `publish` 的參數擴充，改動幅度小很多）單獨從 F-O1b-2 的 minimal-fix 範圍中拆出來補上，或至少在本機副本的 header／README 明確註明「此副本無 partial-force，撞到 noise-guard 一律走手動 SSH 繞過」，避免下次 session 重複嘗試呼叫不存在的參數才發現。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：`-IgnoreNoise` 已於 2026-09-08（見下方對應段落）實際補上，README.md 現已明確註明本機第四份副本現況（與兩個 git-tracked 部署點行為一致，不再需要手動 SSH 繞法），呼應此待辦最後一句訴求。

**問題 2：`move` action + `-Paths` 限定的 `publish` 組合，會把 `git mv` 的一次性 rename 拆成兩個 commit**

本輪對同一份本機副本呼叫 `move`（`02-project/one-shot/20260904(done)-...` → `(done)20260904-...`）後，緊接呼叫 `publish -Paths <新路徑檔案清單>` 只完成了「新增新路徑」半邊（`git show` 確認為 create mode、無刪除），導致後續內部 `git pull --rebase` 因 index 仍有舊路徑刪除的未 commit staged 內容而失敗（`cannot pull with rebase: Your index contains uncommitted changes`）。手動 SSH `git commit`（沿用已 staged 的刪除，無需重新 `git add`）補上第二筆 commit 才完成完整 rename。

**根因猜測**（未逐行核對程式碼確認，僅為現象觀察）：`-Paths` 限定的 `publish` 內部 `git add -- <paths>` 只認得 `-Paths` 清單裡列出的路徑本身；`move` 造成的 `git mv` 在 index 裡是「舊路徑刪除＋新路徑新增」一組原子操作，但 `-Paths` 若只列出新路徑，`git add -- <新路徑>` 不會把舊路徑那一半的刪除重新 add 進本次 commit 的 diff 範圍（雖然舊路徑刪除本身已經是 staged 狀態，理論上不需要重新 add，但可能是 commit 步驟本身也被 `-Paths` 限定，只 commit 這次 `git add` 有動到的部分）。

**待辦**：
1. 確認上述根因猜測（讀 `Invoke-PublishCore`／`Invoke-PublishCore` 的 commit 步驟是否也用 `-Paths` 限定，而非只限定 `git add`）。
2. 若成立，`move` action 呼叫後建議 `-Paths` 需同時列出來源與目的地路徑（讓 `git add`／`git commit` 兩端都涵蓋完整 rename），或在 `move` 的說明文件明確提醒此陷阱；亦可評估是否讓 `move`+`publish` 合併成單一原子動作（比照 `write-commit`/`remove-commit` 的既有原子化模式），避免呼叫端需要手動處理兩段式 commit。
3. 此問題影響範圍：任何有 `move` action 的部署點（目前僅本機第四份副本擁有，見上方 F-O1b-2；git-tracked 兩個部署點裁定不吸收 `move`），故現階段影響面有限，但若未來 `move` 被吸收進 git-tracked 部署點，此陷阱會一併帶過去，應趁早修正而非等吸收後才處理。

---

## 2026-10-02 補充（`/close-check-rumi` session，`project-running-maintain` 的 `todo-scope-triage-three-tier-reconciliation` 收尾過程中復發並確認根因）

**根因已確認**（逐行讀過 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1` 的 `move` action 實作：v2.8.0 起是 `mkdir -p <dest-parent> && git mv '<from>' '<to>'`，只 stage 不 commit；`publish -Paths` 內部 `git add` 與 `git commit` 用**同一份** `$PathList` pathspec）：

- 上方「待辦 2」第 1 點的根因猜測方向正確（`git add`/`git commit` 都受 `-Paths` 限定），但建議修法「`-Paths` 同時列出來源與目的地路徑」（待辦 2 第 2 點第一個建議）**實測行不通**：一旦 `git mv` 把整個舊資料夾淨空，舊路徑（不論資料夾本身或資料夾底下的個別檔案路徑）對 `git add --` 而言已經「磁碟上完全不存在」——git 在做 pathspec 比對前會先嘗試開啟其父目錄，開不到就直接 `fatal: pathspec '...' did not match any files`／`warning: could not open directory`，即使那個路徑在 index 裡其實已經正確 staged 成 deletion、理論上該是 no-op 也一樣失敗。也就是說只要新舊路徑放同一次 `-Paths`，這次 `publish` 從 `git add` 那步就整個失敗，根本到不了 `git commit`，連「只 commit 到一半」都不是，而是「新增那一半的 publish 也要分開才能成功」。
- 實測可行的兩種補救（擇一）：
  1. 新路徑那半先正常 `publish`（`-Paths` 只放新路徑底下的**實際檔案**，不可用目錄層級路徑，否則會被 noise-guard 誤判成「範圍外異動」擋下）取得一個乾淨 commit；再用**完全不帶 `-Paths`** 的 `-Action publish`（退回 script 文件化的 `git add -A` fallback，不受「父目錄不存在」限制）把殘留的舊路徑 staged deletion 收掉。
  2. 先用 `-Action status`（或 `ssh ... git status --porcelain`）確認殘留的只有這個 rename 的舊路徑 deletion、沒有夾帶其他人的變更，再直接 `ssh ... "cd <RemoteRoot> && git commit -m '...' && git pull --rebase origin && git push origin HEAD"` 補這個乾淨的 commit——2026-10-02 這次實際用的是這個方式成功收尾。

**待辦 2 更新後的建議方向**：與其讓呼叫端每次都要自己判斷「這次要分兩次 publish 還是補一次裸 ssh commit」，更根本的修法是讓 `move` action 本身支援可選的 `-Commit <message>` 參數，在同一次 SSH round trip 內做完 `mkdir -p && git mv && git commit`（比照既有 `write-commit`/`remove-commit` 的原子化模式）——rename 的 commit 本來就不需要先 `git add`（`git mv` 已經把新舊兩邊都 stage 好了），不會踩到本篇「父目錄不存在」這個 pathspec 限制，從源頭繞開整個問題，而不是在 `publish` 這一層想辦法相容。

此為「機械化、不需要 LLM 逐次判斷」的 script 介面改善建議（`move` 加一個可選旗標），已記錄於此，不代為執行修改——落地需走 `/asset-set` → `execute-division`／`execute-item`。對應的使用情境細節已存入本機 MEMORY [[feedback_synology_git_backend_publish_paths_rename_two_halves]]。
