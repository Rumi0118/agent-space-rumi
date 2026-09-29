---
source: STATE.md
source_heading: "待辦 (sub-item: lines 184-227)"
original_date: n/a
status: done
---

- [x] **`git-push-files` action 已實作並完成端到端驗證（2026-09-01，Contract 執行
  `07-plans/synology-git-backend-push-files-fix/`，QA 核准 commit `fda6ac0`）**：取代上方舊的
  「未實作」敘述。`synology-git-backend.ps1` 新增 `push-files` action（v2.7.0）：`-FileMapFile`
  指向本機 JSON 檔（陣列，鍵名沿用既有範例的 `local`/`remote`），內部重用抽出的
  `Assert-BaselineAllowsWrite` / `Invoke-PublishCore` 共用函式（不遞迴呼叫本 script，避免
  `Enter-RemoteLock` 自我鎖死），加入 `$mutatingActions` 於最外層取一次 mutex 鎖。批次語意：
  taxonomy 預檢（`Assert-TaxonomyAllowsWrite`）與 baseline-guard 預檢（`Get-RemoteFileHash`
  純 SSH 讀取）兩輪皆對全部項目零副作用通過後才進入實際 scp；任一項失敗整批拒絕、不寫入。
  `-Message` 省略只 scp 不 commit；提供則 scp 完成後以 `-Paths` 對涉及的 remote 路徑做一次
  scoped commit+push。

  **端到端驗證證據（5 項全數 PASS，於 `02-project/one-shot/20260901-sgb-push-files-fix/` scratch 目錄執行，已清除）**：

  1. **happy path**：2 檔案（`scratchA.md`/`scratchB.md`）以一次 `push-files -Message` 呼叫推上遠端，
     jenkins host 本地 `git rev-parse HEAD`、`git ls-remote origin master`（真上游
     `git.synology.inc`）三方比對皆為 `713b1ac6dfb49ad870933a68d5d6ff25ce02d8f1`，完全相同；
     `git-read` 讀回兩檔案與本機原始內容逐位元組相符（`diff` 無差異）。
  2. **taxonomy 拒絕混合案例**：filemap 一項 `02-project/one-shot/20260901-.../scratchC.md`（allow）、
     一項 `09-archive/scratchD-bad.md`（deny），呼叫整批被拒（`taxonomy deny matched: ^09-archive/`），
     `git-list` 確認 scratchC 未落地遠端，HEAD 停留在呼叫前的 `713b1ac6...`。
  3. **baseline-guard 拒絕混合案例**：先用既有 `write` action 從另一本機副本改一次 `scratchA.md`
     遠端內容（製造原 sidecar 過期），filemap 一項 `scratchC.md`（可正常通過）、一項舊 `scratchA.md`
     （sidecar 不符），呼叫整批被拒（`remote changed since you last read it`），`git-list` 確認
     scratchC 未落地，遠端 `scratchA.md` 內容與 HEAD 皆未被進一步改動。
  4. **省略 `-Message`**：`scratchE.md` 呼叫 push-files 不帶 `-Message`，`git-read` 讀回內容相符，
     但 `git rev-parse HEAD` 與呼叫前相同（尚未 commit）；之後手動呼叫 `publish` 補一次 scoped
     commit 收尾（commit `ca9da09`），未留下未提交殘留。
  5. Scratch 目錄已用 `remove` + `publish` 清除（實際落地的清除 commit 為 `fb60aac`——與另一 session
     同時進行中的 STATE.md 編輯併入同一次 commit，非本次刻意合併；已現場確認清除生效：
     `ls 02-project/one-shot/` 不再有該目錄）。

  **過程中發現並一併修正的相依缺陷（在 O2 允許的 targets 範圍內，`synology-git-backend.ps1`
  本體）**：`Invoke-PublishCore`（`publish`/`push-files` 共用的 scoped-commit 核心）原本呼叫
  `git status --short`，對「整個目錄皆為未追蹤」的情境 git 會把目錄摺疊成單一行
  （`?? dir/`），導致 publish-noise-guard 逐檔比對 `-Paths` 時把自己剛寫入的檔案誤判為
  scope 外雜訊，refuse 整次 scoped publish——push-files 驗證項目 1（全新 scratch 目錄）直接
  踩到。修法：改用 `git status --short --untracked-files=all`，改善後 `publish` 與
  `push-files` 皆受益，非僅 push-files 專屬。

  **範圍外但驗證過程中順帶發現、留給既有相關條目處理、本次未修的問題**：`remove` 產生的刪除
  在 `git status` 也是逐檔列出（非目錄摺疊），與上述 write 情境不同源；`-Paths` 若只給目錄字串
  仍會被判為 noise，需明確列出個別檔案——這與另一 session 2026-09-01 同時記錄的「publish-noise-guard
  的 git status 雙引號比對」條目（見下方，含空白路徑時的 quoting 問題）相關但非同一成因，未在本次
  範圍內修改，留待該條目一併處理。
