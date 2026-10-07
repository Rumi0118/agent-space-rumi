---
source: STATE.md
source_heading: "執行進度（2026-09-04，本 session，O3/O4 REDO——上一輪 VERDICT: REDO 後的重做）"
original_date: 2026-09-04
status: todo
---

## 執行進度（2026-09-04，本 session，O3/O4 REDO——上一輪 VERDICT: REDO 後的重做）

**背景**：上方 O1-O4 全部完成後，adversarial reviewer 對 O3/O4（空白路徑 quoting 稽核與修復）給出
**VERDICT: REDO**（非 patch）——reviewer 自己重跑 Contract 指定的同一個 grep pattern，逐行人工判讀後
找到至少 5 個原 O3 完全沒揭露的真實 FAIL（`read`/`list`/`remove`/`find`/`grep`），其中 `remove` 的
`test -e $fullPath` 這個 FAIL 症狀與根因本 STATE.md 2026-09-03 章節其實**已經記載並重現過**
（`bash: test: .../1.: binary operator expected`），但原 O3 的 scope 完全沒把這個既有記錄納入已知
缺陷清單——構成 CONTRACT.md Doctrine #6（「我檢查過了」不是覆蓋率的證據）意義下的方法缺陷。

**本輪做了什麼**：
1. 讀完本檔案空白路徑 bug 全部歷史章節（含 O1-O4 段落與本節之前的所有踩雷記錄）。
2. 對 4 個實體檔案（`06-utils/claude-tools/synology-git-backend.ps1`、
   `03-skills/tools/synology-git-backend/synology-git-backend.ps1`、`C:\ClaudeCode\work-script\
   synology-git-backend\synology-git-backend.ps1`、`C:\ClaudeCode\work-script\script-steward\
   script-steward.ps1`）重新執行 Contract 指定的 grep pattern，對**每一個命中逐行**寫下 PASS/FAIL
   判定（不是聚合命中數），並額外回溯每個「以變數為 `-RemoteCmd` 引數」的呼叫點的賦值來源（找到
   find/grep 的 `$cmd` 賦值行本身就是 grep pattern 結構性看不到的 FAIL，這是本輪額外發現、連 grep
   pattern 本身都抓不到的盲點）。
3. 修好 5 類真實 FAIL（`cat`/`ls -1 --file-type`/`test -e`/`rm -rf`/find-grep 的 `$target`），套用到
   06-utils、03-skills（同步，sha256 確認逐位元組相同）、本機 work-script 副本三個檔案，
   commit `f1f1159`（已確認二跳推到真上游 `git.synology.inc`）。
4. 對 scp remote-spec（另一個獨立 quoting domain）做環境層級實測，而非直接套用 (a) 類的加引號修法：
   證實本環境（此機器實際使用的 OpenSSH client，預設 SFTP-mode scp）對含空白/括號路徑本身安全，
   不需要引號；並證實對 scp remote-spec 做反斜線跳脫（(a) 類修法的類比套用）在這個協定下是**已證實
   的迴歸**（`No such file or directory`）。這連帶更正了本檔案上方兩個既有記錄（「git-write scp
   目的地字串被損毀」、「read action scp download 未修」）——兩者的真實根因與現狀已重新確認並改寫。
5. 對含空白**與**含括號的真實遠端路徑（`02-project/one-shot/20260904-o3o4-redo-space-verify/`，
   純用 `ssh mkdir`/`printf` 建立，未經過 backend 自己的 write，避免用還沒修好的功能測試自己），
   分別驗證 read（ephemeral cat）／list／remove／write(scp，路徑 i 直接呼叫、路徑 ii 經
   script-steward.ps1 間接呼叫)／find／grep 六個類別，每個都留下修復前失敗、修復後成功的對照
   transcript，而非只放修復後的成功結果。驗證完畢後 `remove` 清除 scratch 目錄（該目錄從未
   `write`/`publish` 進 git，故清理不需要 commit，`git status` 確認無殘留）。
6. 用 `contract-amend:` commit（`5c057e6`，已確認二跳推到真上游）整段重寫 Contract 的 O3/O4
   scope/verification 與對應的 Evidence（含完整逐行表格），O1/O2 段落原樣未動。
7. 交叉核對本檔案既有 3 個 backlog 條目（「list/remove/find/grep 未加引號」、「publish-noise-guard
   雙引號比對」、「git-write scp 目的地字串損毀」），逐一標註本輪 disposition（見上方各條目本身的
   更新）；「新增 move/rename action」維持 defer（本輪 scope 明確界定為 quoting 修復，非新功能）。
8. 確認 script-steward.ps1 的 tar 修法（更早輪次已修）與 synology-git-backend.ps1 的 archive-plan
   action 的相似 tar 呼叫沒有回歸（實測後者在本機 tar.exe 版本上未重現 `Cannot connect to C:`）。

**相關 commit**（jenkins host，皆已確認二跳同步到真上游 `git.synology.inc:rumilu/claude-skills.git`）：
- `f1f1159` — fix: O3/O4 redo 的程式碼修復本體（5 類 FAIL，06-utils + 03-skills 一次 scoped commit）
- `5c057e6` — contract-amend: O3/O4 redo 的 Contract scope/verification + Evidence 整段重寫

**尚未完成 / 交給下一輪**：
- 本輪 REDO 尚未經過下一次 adversarial review 確認；上方「下一步」第 1-2 點（審核 subagent 對照
  Contract+Evidence 逐條核對 commit 真實性）改為針對本次 REDO 重新跑一次，而非針對舊版 O3/O4。
- `move`/rename action 仍是 defer 狀態，需要獨立 Contract 才能推進。
- 三份 `synology-git-backend.ps1` 部署點該不該合併成一份的架構決策，本輪未處理，維持既有記錄。
- CRLF heredoc bug、Windows bsdtar 磁碟機代號 bug、以及本輪修復/收斂完成的空白路徑 quoting 現況，
  三者已透過 `/wiki-save` 記錄到個人 LLM wiki（governed asset 的 KNOWLEDGE.md 已依 asset-set v0.10.0
  凍結，新 caveat 一律進 wiki 而非資產本地檔案）。
- **新 action 候選：遠端檔案「本機編輯往返」（download → Read/Edit → upload）**——來自另一個專案
  session（`synocam-release-test`）的 delegation-enhance 六維度檢討：該 session 對兩個不同遠端檔案
  各自手動跑一次「`scp` 抓遠端檔案到本機暫存區 → 本機 `Read`/`Edit` 工具改 → `scp` 傳回去」，每次重新
  想暫存路徑、重打兩行 scp 指令，屬於重複 shape（Dimension 1 + 3）。原始建議是加進
  `script-steward.ps1`，但依本專案目前方向（`script-steward.ps1` 正在被 `synology-git-tools`/
  `synology-agent-workspace` 取代，見上方「目標」），若要落地應改評估：優先擴充既有
  `synology-git-backend.ps1`／`synology-agent-workspace` 的 `read`/`write` action（例如讓 `read`
  支援「順便印出本機暫存路徑供編輯」、`write` 支援「從剛才 read 出來的暫存路徑直接傳回」），而非另開
  全新 verb，避免 action 數量膨脹。純記錄，尚未評估、尚未實作，處理時再看。

