# 2026-09-30 新增待辦：agent-framework 的 install-items.json 缺少 contract-check 項目

## 現象

`/close-check-rumi` 本輪執行三層同步時，agent-framework 新增了一個已完整、asset-set 合規的
skill/command 資產 `contract-check`（`commands/contract-check.md` + `skills/contract-check/`，
含 README/USER-PROMPT/SKILL.md + `script/contract-check.ps1` + `tests/self/*.ps1`，NAS 端 commit
`418defc`，本機已 fast-forward 拉到），但 `agent-framework/skills/framework-lifecycle/manifest/install-items.json`
未收錄這個新資產。`/framework-verify`／`/framework-install` 因此完全不會檢查、也不會部署這個
資產的本機 junction/command 複本——manifest 的「13 項全 OK」不代表本機已有 `contract-check` 這個
capability 可用。

## 為什麼 agent 不能直接處理

新增 manifest 項目需要決定新項目的 `id`/`deploy_target` 命名是否要跟現有其他 skill+command 成對
項目（例如 `project-systematize-skill`/`project-systematize-command`）的慣例一致，屬於治理資產
（`framework-lifecycle` 的 manifest 本身也是 asset-set 治理範圍）的結構性修改，不是單純內容同步，
按慣例應走治理流程而非本 command 直接動手改。

## 建議下一步

比照 manifest 現有 `project-systematize-skill` + `project-systematize-command` 兩個項目的寫法，
新增對應的 `contract-check-skill`（`type: skill`, `source_subpath: skills/contract-check`,
`deploy_target: skills/contract-check`）與 `contract-check-command`（`type: command`,
`source_subpath: commands/contract-check.md`, `deploy_target: commands/contract-check.md`）
兩筆，走 `/asset-set` + 對應 execute 流程發布，而非直接 Edit 這份 manifest 後裸推。

## 補充（2026-10-02，`/close-check-rumi` 本輪 framework-verify 複查）

重新核對本機現況，確認且細化本項目現象：

- `agent-framework` 原始碼（本機 clone 與 NAS 端一致）確實存在完整的 `skills/contract-check/`
  （含 `script/contract-check.ps1`、`script/build-gitlog.sh`、`SKILL.md`、`README.md`、
  `USER-PROMPT.md`、`tests/self/*.ps1`），**不是「backing script 缺失」**——script 本身存在，缺的
  是「部署」這一步：`skills/contract-check` 在已部署的 `~/.claude/skills/` 底下完全不存在（manifest
  沒有對應項目，`/framework-install` 自然不會建立這個 junction）。
- 但 `~/.claude/commands/contract-check.md`（部署後的 command 定義檔）確實存在——這不是透過現行
  manifest-driven 流程部署的（manifest 同樣沒有 `contract-check-command` 項目），應是歷史上某次
  手動／舊流程留下的殘留部署。實測比對內容（`diff` 後去除 CRLF 差異）發現這份部署副本**明顯過期**：
  仍引用改版前的路徑 `06-utils/claude-tools/contract-check/script/contract-check.ps1`（現在原始碼已
  是 `skills/contract-check/script/contract-check.ps1`）、仍要求讀取已不存在的根層 `CONTRACT.md`／
  `CONTRACT.rules.json`（現行原始碼版本已明文「不依賴任何額外根層文件，`contract-check.ps1` 本身就是
  唯一權威來源」）、`-AuditLogFile` 的固定路徑註解也還停留在舊版措辭。
- 這解釋了一個本次 session 早前實際發生的真實後果：本次 session 稍早一次 `/contract-check` 呼叫
  （針對 `project-running-maintain` 的待辦）執行時用的就是這份過期部署內容，PlanFile／build-gitlog
  路徑組出來的字面值明顯異常（例如把整段任務描述文字當成路徑的一部分），事後確認原因正是部署副本
  本身過期、路徑假設跟現行原始碼不一致，不是呼叫方輸入打錯。

**結論**：原待辦「建議下一步」維持不變且更關鍵——除了新增 `contract-check-skill`／
`contract-check-command` 兩筆 manifest 項目（讓 `script/contract-check.ps1` 真正被部署成可用的
junction）之外，也必須讓 `/framework-install` 補跑一次，把 `~/.claude/commands/contract-check.md`
這份過期殘留覆寫成與現行原始碼一致的版本——否則光補 manifest 不觸發實際安裝，過期內容會繼續留在
部署路徑上。本項目仍待使用者裁示走 `/asset-set` 流程處理，本次複查只讀不改。
