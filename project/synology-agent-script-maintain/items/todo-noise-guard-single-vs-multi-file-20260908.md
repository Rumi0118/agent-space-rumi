---
source: STATE.md
source_heading: "2026-09-08 新增待辦：noise-guard 對「單一新檔案、全新目錄」與「多檔全新目錄」的 `-Paths` 用法剛好相反，需要在文件裡明確區分"
original_date: 2026-09-08
status: todo
---

## 2026-09-08 新增待辦：noise-guard 對「單一新檔案、全新目錄」與「多檔全新目錄」的 `-Paths` 用法剛好相反，需要在文件裡明確區分

**來源**：`07-plans/20260908-dc400-fw-hang-regression` 起草收尾，`/close` Intent 2 掃描，使用者指示記錄到本專案待辦。

**現象**：既有 [[reference-synology-git-backend-tool]] 記載的「全新目錄整批上傳」建議是用**目錄前綴** `-Paths`（例如 80 個檔案的全新目錄，`git status` 只回報一行目錄名，逐檔 `-Paths` 對不上會被 noise-guard 誤判）。本次撞到的是相反情境：對一個**全新目錄底下只有單一新檔案**的情況，先用目錄前綴 `-Paths`（例如 `'07-plans/20260908-dc400-fw-hang-regression/'`）呼叫 `publish`，反而被 noise-guard 判定為「working tree has changes outside -Paths scope」拒絕（noise paths 印出的正是該檔案本身的完整路徑）；改用**逐檔精確路徑**（`'07-plans/20260908-dc400-fw-hang-regression/20260908-dc400-fw-hang-regression.md'`）才成功。

**推測根因**（未逐行核對程式碼確認，僅為現象觀察）：git status 對「全新目錄+單一檔案」跟「全新目錄+多檔案」的輸出格式可能不同——單一檔案時 `git status --porcelain` 直接印出完整檔案路徑（而非目錄縮寫），所以目錄前綴反而對不上；多檔案時才會摺疊成一行目錄名。noise-guard 的比對邏輯目前看起來是「pre-commit git status 的輸出逐行跟 `-Paths` 做字串比對」，兩種情境需要不同粒度的 `-Paths`。

**待辦**：
1. 在 [[reference-synology-git-backend-tool]]（或本專案）補一條判斷準則：呼叫 `publish` 前，先用 `-Action status`（或等效 `git status --porcelain`）看一眼實際輸出是「單行目錄名」還是「逐檔路徑」，再決定 `-Paths` 要給目錄前綴還是逐檔路徑，不要憑「這是全新目錄」這個表面特徵直接套用其中一種寫法。
2. 評估是否值得在工具層做成自動判斷（noise-guard 比對時，若 `-Paths` 是目錄前綴，順便用 prefix-match 而非純字串相等去比對 git status 輸出的逐檔路徑），根治呼叫端需要先猜格式的問題——屬於機械可改的工具行為，consolidate 優先於 memoize，本次不寫 MEMORY，待後續有人專門處理這支工具時一併評估。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：連同上方 line 1146-1149、下方 line 1305-1335 兩則同類陷阱一併整理進 `C:\Users\User\.claude\tools\synology-git-backend\README.md`「呼叫慣例與已知陷阱」段落的三維度說明。

