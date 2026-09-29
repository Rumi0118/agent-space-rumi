---
source: STATE.md
source_heading: "2026-09-17 新增待辦：`diff-paths` 的 `-Paths` 為必填參數，不給時直接報錯，不能拿來做「全庫掃描找出所有變動路徑」用途"
original_date: 2026-09-17
status: todo
---

## 2026-09-17 新增待辦：`diff-paths` 的 `-Paths` 為必填參數，不給時直接報錯，不能拿來做「全庫掃描找出所有變動路徑」用途

**來源**：`C--ClaudeCode` session（`sgb-readme-msys-argconv-tar-caveat`/`sgb-state-o3-disposition-reauth` 兩個 Contract 的 Phase 5 覆核與封存收尾），`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案待辦，而非直接改兩份 README。

**現象**：`synology-git-backend.ps1 -Action diff-paths` 的 `-Paths` 是必填參數；若呼叫時不給 `-Paths`，指令直接報錯，並非退化成「回傳 `-BaseRef` 之後所有有變動的路徑清單」這種全庫掃描行為。呼叫端必須先明確知道要查哪些路徑，才能用這個動作做可達性佐證，不能拿它當成「我不確定改了什麼、幫我列出來」的探索工具。

**待辦動作**：評估是否把這條限制補進 `[[synology-git-backend]]` 兩份 README.md「呼叫慣例與已知陷阱」段落——與段落既有的「`-Paths` 多檔案是逗號分隔單一字串、不是陣列」屬同一參數的不同角度盲點，值得一併補一條，避免下次又預期它能做全庫掃描而白跑一次錯誤呼叫。

**disposition**：待評估／待固化（尚未動手；本次僅記錄觀察，未實際踩到報錯，屬預防性補充）。

**Priority**：Low（純屬呼叫慣例補強，非事故性缺陷；本輪未實際造成任何失敗呼叫）。

