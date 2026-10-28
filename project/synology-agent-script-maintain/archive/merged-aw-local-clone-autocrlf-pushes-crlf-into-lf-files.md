# 本機 agent-workspace clone 的 core.autocrlf=true 讓 tar／scp 發布把 CRLF 推進 LF 檔

**狀態**：待審查
**記錄日期**：2026-10-11
**來源**：`/project-run` 處理 [[todo-project-run-rule-disagreement-separate-item-no-violation-coaching]] 期間，Execute B4 b4-16（R2 讀回）發現；依 project-run §6 範圍外需要，在發現當下另立
**Priority**：待審查時判定

## 哪條規則或哪個需要

agent-workspace 的檔案以 LF 存放；發布到 origin 的內容必須與本機要發布的內容位元組一致，讀回驗證必須能看出行尾差異。

## 意見

本機 Git for Windows 的系統設定 `C:/Program Files/Git/etc/gitconfig` 帶 `core.autocrlf=true`，所以 agent-workspace 本機 clone checkout 出來的工作檔都是 CRLF。發布 helper 用 tar／scp 把工作檔原樣傳到 NAS working tree 再 commit，NAS 端沒有轉換，CRLF 就進了 blob。讀回時若用 `git hash-object`（預設套 filter）或 Python 預設 universal newline 讀檔，CR 會被濾掉，比對仍判相等，沒有失敗訊號；git-bash 的 `grep $'\r'` 也看不到 CR，要用 `tr -cd '\r' | wc -c` 計數。

本次 run 的處置（僅限本 run 的 helper，未改任何共用規則或 script）：發布前把本 run 改動、且基準 blob 不帶 CR 的檔轉回 LF 再推；helper 加上「檔案帶 CR 而 origin/master 的 blob 不帶 CR 即拒絕」，checkout／pull 改用 `-c core.autocrlf=false`；讀回比對改用 `git hash-object --no-filters`。

建議：在 synology-git-backend 或相關發布規則寫明 aw 本機 clone 的行尾處理（例如 repo 層級 `core.autocrlf=false` 或 `.gitattributes` 的 `* -text`／`eol=lf`），並把「讀回以原始位元組比對（`--no-filters`）」列為發布驗證要求；同時檢查其他用 tar／scp 傳本機工作檔的 helper 是否有同樣問題。與 [[todo-aw-publish-readback-must-verify-upstream]]（讀回要核對到上游）相關但不重疊。

## 出處

[[todo-project-run-rule-disagreement-separate-item-no-violation-coaching]] 的 `evidence/r2-agent-workspace-remote.txt`（push 1 後發現、正規化與 push 2 的紀錄，以及每檔 blob 與 CR 計數）。

## 處理方向（2026-10-15 規劃）
- **判斷**：直接處理（收下 CR CR LF item 的行尾部分）
- **理由**：
  - 問題還在，而且已擴散：agent-workspace 本機沒有 `.gitattributes`、`core.autocrlf=true`，commit 內容已有 87 個 `i/crlf`、25 個 `i/mixed`；agent-framework 也有 15 個 crlf、1 個 mixed，另有 7 個 `-text` 的 CR CR LF 檔。
  - 根因是 repo 沒宣告行尾。每支 helper 各自轉 LF 是在補例外。
- **做法**：
  - agent-workspace 與 agent-framework 根目錄各加 `.gitattributes`：`* text=auto eol=lf`。這樣就算機器設了 autocrlf，工作檔也是 LF，tar/scp 出去也是 LF。兩個 repo 都沒有 .bat/.cmd，不需要 CRLF 規則。
  - 先把 `\r\r\n` 換成 `\n`，再 `git add --renormalize .` 正規化一次，單獨一個 commit、帶 pathspec。
  - 「讀回以原始位元組比對」放進 §9 的送達定義（見 §9 item），這裡不另立規則。
  - 正規化後 synology-git-backend 的 baseline 雜湊會變，下次寫入前要重新 read。
  - 改 agent-framework 需使用者授權。
- **驗證不減少的理由**：讀回改比原始位元組，行尾差異反而查得到。

## 再次發生（2026-10-18）

- [[done-project-run-back-to-two-original-goals-simplify-spec]] 處置其他待辦時，從本機 clone（`core.autocrlf=true`）複製檔案上傳，`sync-upload-ahead` 把 81 個原本 LF 的檔案推成 CRLF（agent-workspace `143e656`、`0e61143`、`236c366`）。
- 已用處置前 blob 判斷原行尾、轉回 LF 後補 commit `f8288de` 修正。
- 說明本項的 `.gitattributes` 做法仍需要；在那之前，從本機 clone 上傳前要先比對原 blob 的行尾。

## 機制連結（2026-10-18，/auto-project-run）

- 機制 item：[[todo-asset-set-section9-no-kind-for-clone-sidebranch-or-scp-return]]（§9「到達」改為正面定義：最上游分支含該 commit 且位元組相同），行尾與讀回問題由它涵蓋。

## 再次發生（2026-10-22）

- agent-framework `d8c4bd8`（project-run v3.7.0，經 `sync-upload-ahead` 發布）把 `skills/project-run/` 的 SKILL.md、README.md、USER-PROMPT.md、`script/check-contract-ready.ps1` 四個 LF 檔整檔推成 CRLF；接手 session 以 `06b15e2` 還原（內容不變）。同類前例：`8dd877c` → `166d024`。
- 第三次以上重現，說明「上傳前人工比對原 blob 行尾」靠不住；本項（或其機制項）應讓 `sync-upload-ahead` 在上傳既有檔案時自動比對上游 blob 行尾，不一致就拒絕或正規化。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：要改的是 synology-git-backend 的上傳（sync-upload-ahead）行尾處理，synology-git-backend 屬 agent-space-rumi `project/synology-agent-script-maintain`；本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。可併入該專案的 `todo-sync-upload-ahead-eol-20261019`。
- 移往：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`。

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-aw-local-clone-autocrlf-pushes-crlf-into-lf-files.md | simply-1 | no | evidence: items/todo-aw-local-clone-autocrlf-pushes-crlf-into-lf-files.md:50,55; items/todo-sync-upload-ahead-eol-20261019.md (建議下一步) | deviation: The ask that `sync-upload-ahead` compare upstream blob line endings and refuse or normalize is the same mechanism as todo-sync-upload-ahead-eol-20261019. The item's own move note says "可併入該專案的 todo-sync-upload-ahead-eol-20261019", so merging would replace it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

併入 [todo-sync-upload-ahead-eol-20261019](../items/todo-sync-upload-ahead-eol-20261019.md)：agent-workspace 本機 clone autocrlf 把 CRLF 推進 LF 檔：sync-upload-ahead 比對上游 blob 行尾，拒絕或正規化。
