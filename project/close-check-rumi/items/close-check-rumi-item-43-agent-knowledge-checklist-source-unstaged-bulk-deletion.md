# close-check-rumi-item-43: agent-knowledge NAS 端 checklist/source/ 27 個檔案的未暫存整批刪除，完整性無法百分之百核實

## 現象

2026-10-02 步驟 2（四 repo 三層同步）複查 `agent-knowledge`（`/home/jenkins/agent-knowledge`）時，發現
NAS 端 working tree 有 27 筆 `D`（已追蹤檔案、未暫存的刪除），全部集中在 `checklist/source/` 底下 7 個
子目錄（`synocam-test-cp1-writing`／`cp2-coding`／`cp3-dryrun`／`cp4-completeness`／
`synocam-test-workflow`／`synocam-test-writing`／`test-verification-design`，每個子目錄各自的
`CHANGELOG.md`／`PURPOSE.md`／`README.md`／`SKILL.md` 或等價檔案）。`branch.ab +0 -0`，純工作區層級異動，
無 commit 落差。

查最近 5 個 commit：

```
dadc309 新增 coding-style SKILL 的 USER-PROMPT.md，彙整 checklist/source 中與程式碼撰寫規範相關的段落
27b2b36 checklist: recover deprecated synocam-test-workflow content missed in first classification pass
17b38d2 checklist: scaffold 4 skill folders with classified USER-PROMPT.md base content from checklist/source
87197e3 checklist: add source/ historical reference material (synocam-test-cp1~4, synocam-test-workflow, test-verification-design)
8aa36fc agent-knowledge: remove synocam/index.md (renamed to README.md)
```

`17b38d2`／`27b2b36` 只新增了 `checklist-automation-feasibility`／`checklist-automation-implementation`／
`checklist-automation-rewrite`／`checklist-style-consistency` 這 4 個 skill 資料夾的 `USER-PROMPT.md`；
`dadc309` 另外新增 `automation-synoci/coding-style/USER-PROMPT.md`。這 5 個目的地資料夾的命名
（feasibility/implementation/rewrite/style-consistency/coding-style）與來源 7 個子目錄的命名
（cp1-writing/cp2-coding/cp3-dryrun/cp4-completeness/workflow/writing/test-verification-design）**不是
逐一對應的 1:1 搬遷**，看起來是主題式萃取（從來源材料中挑相關段落彙整進新 SKILL），而非來源目錄的
完整內容逐一有對應去處的保證。抽查 `dadc309` 內容確認它確實彙整了程式碼撰寫規範相關段落，但未逐檔
比對其餘 6 個來源子目錄是否每一份內容都已有對應去處。

## 為什麼 agent 不能直接處理

1. 這批刪除沒有 commit、沒有 commit message，無法從 git 歷史得知「是否已確認所有內容都遷移完成才刪」還是
   「遷移到一半先刪了來源，之後才補完目的地」——兩者在目前的檔案系統快照上無法區分。
2. 目的地資料夾命名與來源子目錄命名不是逐一對應的 1:1 關係，逐檔案核實「來源每一段內容是否都已在某個
   目的地資料夾有對應呈現」需要人工讀懂兩邊的實際內容語意並判斷「這段算不算已涵蓋」，不是機械比對檔名
   或雜湊可以決定的事。
3. 一旦誤判（例如其實還有子目錄的內容尚未萃取完成就先刪了來源），委託直接提交這筆刪除會造成歷史參考
   資料永久遺失，且發生在別人（很可能是另一併發 session，依 5 個 commit 的分類工作節奏推測）可能仍在
   進行中的多階段整理工作之中，貿然代為定案違反「不碰其他 session 正在進行的工作」的既有原則
   （`feedback_dont_touch_other_sessions_commit`）。

## 建議下一步

1. 使用者或知道這次分類工作意圖的人員確認：`checklist/source/` 7 個子目錄的內容是否已全部萃取進現有
   5 個目的地資料夾（`checklist-automation-feasibility`／`checklist-automation-implementation`／
   `checklist-automation-rewrite`／`checklist-style-consistency`／`automation-synoci/coding-style`），
   還是仍有部分來源內容尚未有對應去處。
2. 若確認已完整萃取 → 在 NAS 端補一個清楚的 commit message（例如「checklist: remove source/ now fully
   classified into skill folders」）把這批刪除提交推送；若確認尚未完整 → 先把遺漏部分萃取進對應目的地
   資料夾，再刪除來源，不要分開成「先刪、之後再補」兩段。
3. 本次執行**未對這批未暫存刪除做任何動作**（不 commit、不 restore）——与既有 item 41 遇到「看似合理
   但來源不明」的刪除時主動 `git checkout HEAD --` 還原的處置不同，這裡因為有 5 個 commit 的強烈脈絡
   支持「這是同一條分類工作的延續」，貿然還原同樣等於代為對一件正在進行中、尚未決定完成與否的工作下
   判斷；因此選擇維持現狀、原封不動留給使用者或原作業者核實，兩種方向都不替對方決定。
4. `agent-knowledge` 本輪因此**未達成**三層完全同步（NAS 端仍有未提交異動），與步驟 2 原則「NAS 端有
   未提交異動 → 直接 commit」的差異是：本項判斷這類異動屬於步驟 5 所稱「需要人工判斷才能定案的治理
   資產版本落差」的例外情境，優先權高於步驟 2 的機械化預設動作。

## 關聯

- [[close-check-rumi-item-41-agent-knowledge-synoci-ambiguous-deletion]]：同一天、同一個 repo 的另一批
  來源不明刪除（`automation-synoci/synoCI` 4 個檔案），性質相近但處置方向不同（該項選擇還原，本項選擇
  維持現狀），差異原因已在「建議下一步」第 3 點說明。
