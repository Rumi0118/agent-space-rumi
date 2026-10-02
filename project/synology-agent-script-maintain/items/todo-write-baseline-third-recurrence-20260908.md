---
source: STATE.md
source_heading: "2026-09-08 新增待辦：`synology-git-backend.ps1` write/baseline 呼叫慣例第三次踩坑，評估是否可從工具層根治（延續上方 J1）"
original_date: 2026-09-08
status: todo
disposition_note: README已補，工具層根治方向仍待評估
---

## 2026-09-08 新增待辦：`synology-git-backend.ps1` write/baseline 呼叫慣例第三次踩坑，評估是否可從工具層根治（延續上方 J1）

**來源**：另一 session（`project-run-memory-to-project-storage` Contract 執行後審核修正）`/close` Intent 2 掃描，使用者指示記錄到本專案待辦，並要求評估「工具層能不能處理」。

**現象**（J1 的第三個變體，J1 已記錄「write 只支援 `-LocalFile`，重複被誤以為有 `-Body`/`-BodyFile`」踩坑兩次；本次是同一組 read/write 呼叫慣例又冒出兩個新坑）：
1. 打算 write 回遠端時用錯參數名 `-LocalPath`（應為 `-LocalFile`）——`ParameterBindingException`，與 J1 描述的「猜測其他常見命名慣例」根因相同，只是猜錯的候選字不同（這次猜的是 `-LocalPath` 而非 `-Body`/`-BodyFile`）。
2. 修正參數名後，`write` 仍被拒絕：`Refusing to overwrite ... no baseline recorded`。原因是稍早查看遠端內容時用的是 shell redirect（`... -Action read ... > local.md`）取得檔案內容，而非 `-Action read -LocalFile <path>`——**baseline sha256 紀錄只在用工具自己的 `-LocalFile` read 動作時才會寫入**，就算本機檔案內容跟遠端逐字相同、且之後手動編輯的也是同一份檔案，工具一樣認定「沒有透過本工具建立過 baseline」而拒絕覆寫。最終要多一次「用 `-LocalFile` 重新 read 同一份檔案登記 baseline → 在該檔案上重新套用編輯 → 再次 write」的往返才成功。已 memoize 為本機 MEMORY `feedback_synology_git_backend_read_localfile_baseline`。

**待評估的工具層根治方向**（本項僅記錄方向，尚未執行、也尚未裁示採用哪個）：
- 方向 A（參數容錯）：`write` 動作的參數解析加 `-LocalPath` 作為 `-LocalFile` 的別名（PowerShell `[Alias()]`），根治猜錯參數名這個子坑。
- 方向 B（錯誤訊息更明確）：`no baseline recorded` 的錯誤訊息目前已經有教你「先 read 再 write」，但沒有點名「用 shell redirect / 其他工具讀取不算數，必須是本工具的 `-Action read -LocalFile` 呼叫」這個關鍵限制——可考慮在錯誤訊息裡補這一句，減少下次除錯要花的來回。
- 方向 C（放寬 baseline 判定）：`write` 前改為即時比對「本機檔案 sha256」是否等於「遠端當下 sha256」，只要吻合就視同有效 baseline（不強制要求 baseline 一定要來自本工具自己的 read 呼叫紀錄）——但這個方向要先確認是否會削弱工具原本「防止盲寫覆蓋掉中途被別人改過的遠端內容」的安全設計初衷（見 MEMORY 條目對此設計原因的說明），不能為了省一次往返就犧牲這層保護，需要謹慎評估、非顯而易見的正確方向。
- 三個方向互不排斥，也可能都不做（純文件/記憶提醒已足夠）——待後續有人專門處理這支工具時一併評估，不是本項待辦本身要立刻決定。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：README.md「呼叫慣例與已知陷阱」段落已明確記載「baseline 只認本工具自己的 `-Action read -LocalFile`」這項限制與正確操作順序（工具層根治方向 A/B/C 本身仍維持待評估，未在本次範圍內執行）。

**2026-10-02 `/close-check-rumi` 再次復發（非新坑，記錄為既有方向 C 的佐證）**：本輪為 `close-check-rumi` 專案自己的 `STATE.md`／item-47／item-49 兩次編輯都是「本機檔案已有想要的編輯內容、但尚未對該路徑建立過 baseline」的情境，執行流程被迫是：先把編輯好的內容備份到暫存目錄 → 對同一本機路徑執行 `read`（覆寫回遠端舊內容並登記 baseline）→ diff 比對備份與剛抓回的遠端內容確認沒有遺漏其他並發 session 的變更 → 用備份還原編輯內容 → 才能 `write`。這個「backup→read→diff→restore→write」五步往返在本輪重複了兩次（item-47+STATE.md 一次，item-49+STATE.md+item-50 一次），佐證上面「方向 C（放寬 baseline 判定：本機 sha256 吻合遠端當下 sha256 即視同有效 baseline）」若實作，可以把這個五步往返省成一步 `write`，但方向 A/B/C 是否採用、採用哪個，仍是待使用者裁示的事，本次只補記復發實例，不逕自決定方向。

