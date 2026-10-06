# todo: permission-lifecycle-clean.ps1 regex 截斷 bug 修復

**來源**：`claude-skills/02-project/one-shot/20260921-permission-lifecycle-clean-regex-truncation-fix`（一次性 one-shot 專案盤點時歸類至本專案，2026-09-29 歸檔）
**狀態**：待辦（尚未執行修復，僅記錄問題本身；per 原始使用者裁示，本次歸檔動作不順便跑真正的清理）

以下為原 `USER-PROMPT.md` 逐字保留內容：

---

# USER-PROMPT.md — 逐字保存（CONTRACT.md 步驟 0.0）

保存時間：2026-09-21
觸發方式：`/project-run` skill 呼叫，`args` 參數全文如下（逐字，未經摘要或改寫）：

---

依 `permission-lifecycle-audit 專案的 STATE.md 待辦（2026-09-21 新增）：修復 permission-lifecycle-clean.ps1 的 clean-project-rules action 裡，抓取 permissions.allow 陣列的正規表示式有截斷 bug。

問題所在：`03-skills/behaviors/permission-lifecycle/script/permission-lifecycle-clean.ps1` 第 246 行：
[regex]::Match($raw, '"allow"\s*:\s*(?<arr>\[(?s:.*?)\])')

這個非貪婪匹配（.*?）在陣列裡任何一條規則字串本身含有字面 `]` 字元時，會在那個 `]` 提早結束匹配，導致後面所有規則被漏掉。已在 C:\ClaudeCode\.claude\settings.local.json（實際 2531 條 allow 規則，其中第 3 條是一條 grep -oP 指令、字面含正規表示式字元類別 [^"\\] 內含 ]）上實測重現：這個 regex 只抓到前 389 個字元、2 條規則。

這不只是 dry-run 顯示錯誤數字而已——clean-project-rules 是拿 $arrGroup.Index / $arrGroup.Length 這個（錯誤的）匹配範圍去重寫整個檔案的 allow 陣列（見同檔第 297 行 $newRaw = $raw.Substring(0, $arrGroup.Index) + $newArrText + $raw.Substring($arrGroup.Index + $arrGroup.Length)）。如果拿掉 -DryRun 真的執行，會把 2531 條規則的陣列截斷成只剩 2 條寫回去，直接毀損使用者的 settings.local.json。

修復方向建議（僅供參考，實際設計請自行判斷）：改用有引號/跳脫字元感知的括號配對演算法（逐字元掃描陣列內容、追蹤目前是否位於字串內，只在字串外時才把 `[`/`]` 當作陣列邊界），取代目前這種對陣列內容一無所知的非貪婪 regex。

範圍：這支 script 在 repo 內有兩個位置——`03-skills/behaviors/permission-lifecycle/script/permission-lifecycle-clean.ps1`（現行 canonical 路徑）與根層舊副本 `03-skills/behaviors/permission-lifecycle/permission-lifecycle-clean.ps1`（子目錄遷移不完整留下的舊檔，STATE.md 已有既有待辦追蹤此遷移問題，這次修復請只處理 canonical 路徑那份，不要一併處理遷移問題，除非你評估後認為兩者必須綁在一起處理）。

修好後請務必用上述 C:\ClaudeCode\.claude\settings.local.json 這個真實案例（2531 條規則、第 3 條含字面 ]）做 -DryRun 驗證，確認能正確回報全部 2531 條，且不再提早截斷，作為此修復的驗收證據之一。

目前 settings.local.json 本身完全未被修改，這次任務只需要修 script，不需要（也不應該）在這個 skill 呼叫裡順便去跑真正的清理。

---

**上游原始使用者指令**（觸發本次 `/project-run` 呼叫的當次對話，`AskUserQuestion` 回答欄位逐字）：

> 把這件事情加到 /home/jenkins/claude-skills/02-project/repeatable/asset-maintain/permission-lifecycle-audit 待辦事項
> 然後用 /project-run 處理

（此指令出現的問題背景：dry-run 執行 `clean-project-rules` 對 `C:\ClaudeCode\.claude\settings.local.json`（2531 條規則）只回報 2 條，經查為上述 regex 截斷 bug；`AskUserQuestion` 提供三個選項——(a) 先記錄到 STATE.md 待辦，暫停清理（推薦）(b) 我在這裡直接修這支腳本的 regex (c) 兩者都做——使用者選擇的是「記錄到 STATE.md + 用 /project-run 處理」，明確排除「直接在稽核 session 內修」與「兩者都做」這兩個選項。）

此檔案依 `CONTRACT.md` 步驟 0.0／J-2 規定，一經寫入不得事後改寫或摘要取代逐字稿；後續步驟 4 執行後審核以此逐字稿為對照基準。

---

**2026-09-29 補記**：原 one-shot 專案路徑引用（`03-skills/behaviors/permission-lifecycle/...`）為 2026-09-21 舊 repo 結構下的路徑，實際落地執行前需先核對 repo 三拆分（`agent-framework`/`agent-knowledge`/`agent-workspace`，2026-09-21 後）後的現行對應路徑，不可直接沿用；`permission-lifecycle-audit` 專案本身亦已改名為 `synology-agent-script-maintain`（本專案），故此待辦即歸檔於此，未另尋其他專案。
