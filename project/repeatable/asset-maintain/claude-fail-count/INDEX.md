# INDEX — claude-fail-count

## 目的

追蹤 Claude Code 執行失敗的次數與原因：工具呼叫失敗、任務中斷、hook 擋下、治理流程被跳過、其他非預期錯誤等。目的是累積資料，找出重複出現的失敗模式並回饋改善（skill、permission、流程）。

## 檔案結構

| 檔案 | 用途 |
|---|---|
| `NOTES.md` | 存根：僅保留開案記錄，實際事件依分類記錄於 `categories/*.md` |
| `categories/*.md` | 依失敗模式分類的事件記錄，每檔開頭附「分類定義／判斷準則」 |

## 分類索引

| 分類 | 判斷準則（一句話） | 目前則數 | 檔案 |
|---|---|---|---|
| language-not-chinese | 回覆使用者的訊息未使用繁體中文 | 4 | `categories/language-not-chinese.md` |
| governance-skip-on-instruction | 接到操作指令時未先查閱既有治理文件就直接動手，跳過應走的 Contract/QA/close-one-shot 流程 | 5 | `categories/governance-skip-on-instruction.md` |
| analysis-claim-unverified | 撰寫根因分析/記錄檔案內容摘要時，未回頭核對手邊已有的原始檔案就直接下定論 | 0 | `categories/analysis-claim-unverified.md` |
| governance-exception-as-user-choice | 把「豁免已被規則要求的檢查步驟」包裝成與正規做法對等的選項交使用者選 | 0 | `categories/governance-exception-as-user-choice.md` |
| scope-confirmation-before-action | 範圍/決策界線/環境現況未確認查證前就自行判斷方向或引用舊記錄當現況並動手 | 0 | `categories/scope-confirmation-before-action.md` |
| tooling-bug-space-path | 底層工具（mkdir/scp/wrapper）對含空白字元路徑處理不完整，產生非預期殘留 | 0 | `categories/tooling-bug-space-path.md` |
| unnecessary-task-halt | 已查證無實際衝突/風險，卻仍因非阻塞性周邊狀況主動停下請示，打斷任務執行順暢度 | 0 | `categories/unnecessary-task-halt.md` |
| verification-layer-mismatch | 宣稱完成時只核對某一抽象層（如 git 狀態），未核對使用者實際查看的另一層（如檔案系統路徑），導致殘留物件未被自己發現 | 0 | `categories/verification-layer-mismatch.md` |
| git-cross-session-content-boundary | 共用 git working tree 上 write/commit/publish 操作不慎重，導致自己的操作意外影響/吸收到其他並行 session 的內容，造成內容或責任歸屬混亂 | 2 | `categories/git-cross-session-content-boundary.md` |

## 新事件如何記錄

1. 發生失敗事件後，先對照上表各分類的「判斷準則」，判斷本次事件符合哪一個既有分類。
2. **符合既有分類**：直接附加到對應 `categories/<分類>.md` 檔案末尾（依日期分節，格式沿用該檔內既有的「情境／失敗現象／根因／後續處理」結構），並更新上表該分類的「目前則數」。
3. **都不符合既有分類**：新建 `categories/<新分類>.md`，檔案開頭寫清楚「分類定義／判斷準則」段落，並在上表新增一列登記（分類名稱、判斷準則、則數、檔案路徑）。不得為了省事把不符合既有準則的事件硬塞進既有分類檔，也不得堆進單一流水帳。
4. 不確定屬於哪一類時，寧可先照判斷準則逐條核對，不要憑印象或標題關鍵字直接分類。

## 範疇

- Claude Code 在本機或跨 session 執行時的失敗事件（工具錯誤、hook 擋下、任務中斷、治理流程被跳過、非預期行為）
- 不含單純的使用者操作錯誤或已知且已有 KNOWLEDGE.md 記載的 skill 內部踩雷（那些留在對應 skill 自己的 KNOWLEDGE.md）

## 來源

機制完整移植自 `R:\claude-skills\02-project\repeatable\asset-maintain\claude-fail-count`（2026-09-08）。分類架構（9 類判斷準則）與記錄流程照搬；原始案例內容不予保留，本檔自此重新起算計數。
