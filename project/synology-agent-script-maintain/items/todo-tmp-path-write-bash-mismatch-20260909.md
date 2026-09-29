---
source: STATE.md
source_heading: "2026-09-09 新增待辦：Write 工具與 Bash 對同一個 `/tmp/...` 路徑解析不一致，導致 `synology-git-backend` `-LocalFile` 暫存檔操作多繞路"
original_date: 2026-09-09
status: todo
---

## 2026-09-09 新增待辦：Write 工具與 Bash 對同一個 `/tmp/...` 路徑解析不一致，導致 `synology-git-backend` `-LocalFile` 暫存檔操作多繞路

**來源**：另一 session 在 `claude-skills-install-method` 專案撰寫 STATE.md/USER-PROMPT.md 草稿並準備透過 `synology-git-backend.ps1` 寫回遠端時發現：用 `Write` 工具建立草稿檔於 `/tmp/csi/STATE.md`，之後對同一路徑呼叫 `-Action write -LocalFile "/tmp/csi/STATE.md"` 時失敗（`-LocalFile not found`）；另一檔 `USER-PROMPT.md` 走 Bash heredoc 建立後，`-Action write` 卻報 `Refusing to overwrite ... no baseline recorded`。

**根因**：這台機器上，`Write` 工具把裸的 `/tmp/...` 絕對路徑當成字面 Windows 路徑解析，實際落地在 `C:\tmp\...`；而 Bash（MSYS git-bash）自己的 `/tmp` 實際映射到 `C:\Users\User\AppData\Local\Temp\...`（可用 `pwd -W` 驗證）。兩者是不同實體目錄。若草稿檔用 `Write` 工具建立、卻用 Bash 風格的 `/tmp/...` 字串當 `-LocalFile` 參數餵給 `synology-git-backend.ps1`（該 script 走 Bash 執行），會指向錯誤的實體檔案，導致「明明檔案存在卻 not found」或「baseline 對不上」這類誤導性錯誤，需要額外一輪 `pwd -W`／`ls` 診斷才能抓到根因，浪費工具呼叫。

**待辦**：往後用 `Write` 工具產生要餵給 `synology-git-backend.ps1` `-LocalFile` 的暫存檔時，一律採用明確、不含歧義的 Windows 絕對路徑（例如 `C:/tmp/xxx` 或完整 `C:/Users/User/AppData/Local/Temp/...`），不要用裸的 `/tmp/...` 字串同時餵給 `Write` 工具和 Bash 用；如需確認 Bash 端真正對應路徑，先跑 `pwd -W` 核對再決定 `-LocalFile` 值。是否要把這條規則收斂進 `synology-git-backend` 的 README 或 wrapper 層級的參數說明（例如明確要求呼叫端一律傳 Windows 絕對路徑），可與既有「script API 需提供 inline body param」（見 `feedback_script_api_inline_body_param` 個人 memory）等 wrapper 改善方向一併評估。

**disposition**：待評估是否要在 `synology-git-backend.ps1` 或其 README 層級加防呆（例如偵測到裸 `/tmp/` 前綴就要求呼叫端改用絕對路徑），或純粹作為操作慣例記錄即可。

**Priority**：Low-Medium（非阻斷性，純粹增加工具呼叫次數與診斷時間；已知肇因單一且已有明確迴避方式）。

---

