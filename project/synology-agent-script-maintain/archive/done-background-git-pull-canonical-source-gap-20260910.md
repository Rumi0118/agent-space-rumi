---
source: STATE.md
source_heading: "2026-09-10 新增待辦：`background-git-pull` hook 沒有 canonical 內容來源，導致本機重蹈已知 bug 覆轍"
original_date: 2026-09-10
status: done
---

## 2026-09-10 新增待辦：`background-git-pull` hook 沒有 canonical 內容來源，導致本機重蹈已知 bug 覆轍

**觸發**：使用者問「synology git 有跟上最新嗎」，實測本機 `claude-skills` clone 落後遠端 26 個
commit。追查發現本機 `~/.claude/hooks/` 底下**根本沒有** `background-git-pull` 這個目錄——這支
SessionStart hook 從未在這台機器上裝過，導致每次開 session 都沒有背景自動 `git pull --ff-only`，
落差累積無人察覺，直到這次被使用者當場質疑才發現。

**手刻新版重蹈 2026-09-06 已知覆轍**：因為不知道這支 hook 上方已有一段（本檔案 2026-09-06 條目，
「`background-git-pull` hook 失敗完全靜默（三層消音）」）記錄過的歷史，也因為 repo 裡完全找不到
這支腳本的實際內容存檔（`grep -r sessionstart-pull` 全庫只找到路徑引用，沒有任何一處是腳本本體），
本次臨時手刻了一份新的 `sessionstart-pull.ps1` 給這台機器，結構上**又是**「`Start-Job` 丟背景、
輸出用 `Out-Null` 接走、無條件 `exit 0`」——跟 2026-09-06 記錄的三層消音 bug 是同一種模式，等於
在不知情的狀況下把已知缺陷重新製造一次。這正是「多機器各自為政、沒有單一 source of truth，最後
版本各自漂移、修了這台沒套用到別台」風險的具體實例。

**同時發現的文件/腳本 drift（獨立於上面的複製問題）**：
- `01-intro/03-hook-check/run-check.ps1` 的 `$checks` 陣列裡**已經有**列
  `background-git-pull / sessionstart-pull` 這一條（Label/File/CmdFrag 三欄位齊全），驗收邏輯上
  理論上會抓出「這台機器沒裝」。
- 但同資料夾的 `01-intro/03-hook-check/README.md`，其「必要 hook 清單（source of truth）」表格
  **沒有列這一條**（也沒列 `execute-core` 兩項、`workplus-confirm`、`qa-execution-mode` 三項），
  文件表格只有 5 列，run-check.ps1 實際有 9 項檢查——文件跟腳本本身已經對不上，文件不能再被當成
  真正的「必要 hook 清單」使用。
- 就算兩邊都列全，也只解決「有沒有裝這個檔案」的偵測，**完全沒有解決「裝的內容從哪裡抄」**——因為
  `01-intro/03-hook-check/README.md` 自己寫的「深層機制：copy+basehash」（來源在對應 skill 的
  `hooks/` 子資料夾、以 basehash sidecar 比對本機檔案內容與 repo 來源是否一致）對 `background-git-pull`
  這支 hook 從未真正落地——repo 裡沒有任何一個「對應 skill 的 hooks/ 子資料夾」放著這支腳本的
  canonical 內容，`.basehash` 機制自然也無從比對。

**待辦（三項，優先序由低成本到高成本）**：
1. **最小**：把 `01-intro/03-hook-check/README.md` 的必要 hook 清單表格補齊，跟 `run-check.ps1`
   的 `$checks` 陣列同步（目前至少缺 4 列：`execute-core` 兩項、`workplus-confirm`、
   `qa-execution-mode`、`background-git-pull`），先讓文件跟腳本不再互相矛盾。
2. **中**：把 `background-git-pull/sessionstart-pull.ps1` 的實際內容檢入 repo（例如
   `06-utils/claude-tools/hooks/background-git-pull/sessionstart-pull.ps1` 或類似 canonical 位置），
   同時修掉 2026-09-06 記錄的三層消音 bug（見上方對應條目「兩個修法方向」）——這樣新機器才有
   「一份可以照抄」的內容，而不是每台各自手刻。
3. **配套**：`01-intro/03-hook-check/README.md` 的「部署機制對照表」宣稱 hook 是
   copy+basehash，若第 2 項落地，這支 hook 也應該補上 `.basehash` sidecar 機制，讓
   `git pull` 更新 clone 後能偵測到本機副本內容已過期（呼應本檔案上方「三層消音」條目
   建議的修法方向 1「讓失敗可見」，屬同一類「同步狀態要主動可見」的訴求）。

**與既有條目的關係**：本項與上方「2026-09-06 新增待辦：`background-git-pull` hook 失敗完全靜默」
是同一支腳本的兩個不同面向問題（那條是「腳本邏輯本身的 bug」，本條是「腳本沒有 canonical 來源、
導致多機器各自手刻重蹈覆轍」），處理時建議一併排入同一輪修復，不要分開兩次改同一支腳本。

**Priority**：Medium-High（已實際發生一次「本機手刻重蹈已知 bug」的具體事故，且暴露的 canonical
來源缺口影響所有未來要新裝這支 hook 的機器）

**來源**：2026-09-10 使用者對話（起因：確認 synology git 版本是否跟上最新）

**disposition 更新為 done（2026-09-11）**：上方三項待辦已由 `02-project/one-shot/20260911-background-git-pull-silent-failure/` 一併處理：第 1 項（`01-intro/03-hook-check/README.md` 必要 hook 清單表格補齊）與第 2 項（`sessionstart-pull.ps1`/`worker-pull.ps1` canonical 內容檢入 repo，並修掉三層消音 bug）均已落地，canonical 來源為新建 SKILL `03-skills/execution/background-git-pull/`；第 3 項（`.basehash` sidecar 機制）本次未採用，改採「SKILL 本身即 canonical 來源＋安裝腳本每次重跑覆蓋複製」的模式（見 `01-intro/02-repo-clone/install-background-git-pull.ps1`），未逐字實作 basehash 比對——若未來需要更細緻的「本機副本是否過期」偵測，仍可另開待辦補強，本次視為已解決核心缺口（多機器各自手刻重蹈覆轍的風險）。詳見
`07-plans/background-git-pull-silent-failure/background-git-pull-silent-failure.md`。

