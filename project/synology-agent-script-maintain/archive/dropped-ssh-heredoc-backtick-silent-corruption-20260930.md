---
source: STATE.md
source_heading: "2026-09-30 新增待辦：ssh heredoc 內容含反引號時本機 shell 會提前展開，靜默腐蝕遠端檔案內容（來源：`/close-check-rumi` 第十五次執行）"
original_date: 2026-09-30
status: todo
---

## 2026-09-30 新增待辦：ssh heredoc 內容含反引號時本機 shell 會提前展開，靜默腐蝕遠端檔案內容（來源：`/close-check-rumi` 第十五次執行）

- [ ] **用 `ssh ... "cat >> <path> << 'EOF' ...內容... EOF"`（整條指令以雙引號包住當作 ssh 的單一參數）寫入含反引號 markdown code-span 的多行內容時，本機 bash 會在把字串送進 ssh 之前，先對雙引號字串裡的反引號做指令替換展開——即使 heredoc 終止字（`'EOF'`）本身是單引號（那只防止字串送達「遠端」shell 之後被展開，不影響本機組指令當下的展開）**（2026-09-30 `/close-check-rumi` 第十五次執行撰寫 `close-check-rumi` 專案 item 7 補充與 item 21 全文時發現）

  現象：內容中出現的反引號 code-span（例如 `` `tmp\` ``、`` `_pr_*` ``）被本機 shell 當成指令替換嘗試執行，因為那些片段不是合法指令，本機 stderr 冒出多行「command not found」（工具輸出裡看得到但容易被誤認為無害雜訊），而這些片段的空輸出取代了原本反引號夾住的文字，導致遠端檔案裡大段中文內容被靜默刪除、句子跳接不連貫——**沒有任何步驟回報失敗，只有事後讀回檔案內容才能發現已損毀**。

  影響範圍：任何用「ssh 整條指令雙引號包住 + heredoc」寫入遠端檔案、且內容含反引號（markdown code-span 是最常見來源）的操作都會中招；純 ASCII、無反引號的內容不受影響，這也是為什麼這個問題直到寫中文技術文件（大量引用檔名/指令用反引號標示）才被踩到。

  與既有 `[[todo-raw-ssh-scp-bypass-review-20260907]]`（原始 ssh/scp 全面繞過 wrapper 的既有已知風險）成因不同——那則是「該用 wrapper 卻沒用」的治理缺口，這則是「即使選擇用原始 ssh，heredoc 這個寫法本身在有反引號時就是不安全的」，屬於更底層的機制陷阱，值得獨立記錄。也與 `close-check-rumi` 專案既有 item 16（`permission-lifecycle` hook 對 heredoc 內容的誤判）不同——item 16 是 hook 主動攔截、有感知到問題；這則是本機 shell 靜默展開，完全沒有告警。

  已驗證的安全替代做法：改用 `Write` 工具在本機寫出乾淨檔案 → `scp` 直接上傳覆蓋目標路徑（不經過任何 shell 對內容的二次解讀）→ `ssh ... "diff <(cat) <remote-path>" < <local-file>`（exit code 0）逐位元組核對兩邊一致。這個「Write 本機 → scp 上傳 → diff 核對」三步驟已在本次執行中對兩個檔案（item 7 補充、item 21 全文）驗證成功，可作為往後任何 session 寫入含反引號多行內容到遠端時的建議標準做法。

  建議下一步：這是「不需要 LLM 介入判斷」的固定認知（一個純技術規則：內容含反引號就別用雙引號包住的 ssh heredoc，改用 Write+scp+diff），值得考慮收斂成一句可重複引用的操作準則（例如補進本專案 README 或某個共用 SKILL 的「已知陷阱」清單），但要收斂到哪個共用文件、由誰／哪次執行落地，留給後續認領。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-ssh-heredoc-backtick-silent-corruption-20260930.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-ssh-heredoc-backtick-silent-corruption | `delegate/ts-cls-sasm-ssh-heredoc-backtick-silent-corruption/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-ssh-heredoc-backtick-silent-corruption executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-ssh-heredoc-backtick-silent-corruption-20260930.md | simply-1 | no | evidence: items/todo-ssh-heredoc-backtick-silent-corruption-20260930.md:18-20; TARGET.md:9 | deviation: The proposed raw Write+scp+diff guideline has no source and conflicts with TARGET.md's rule that agents only call action verbs.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-ssh-heredoc-backtick-silent-corruption BLOCKED secs=226 model=ollama/qwen3.5-9b-16k J=0

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：TARGET.md 規定 agent 只呼叫 backend 動詞、不自己組 ssh/scp；backend `write`／`write-commit` 以 scp 傳檔，不經遠端 shell 展開，反引號腐蝕的路徑已不在正規流程內。提議的「Write＋scp＋diff」準則與 TARGET.md 衝突（simply-check 2026-10-28）。
