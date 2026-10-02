---
source: STATE.md
source_heading: "2026-09-08 新增待辦：本機第四份副本應終局遷移成 Junction，收斂成單一 source of truth——以此為前提整理尚待裁決的子項"
original_date: 2026-09-08
status: todo
disposition_note: 2026-10-02 子項1已裁決（兩項均吸收進canonical），待執行/project-run Contract
---

## 2026-09-08 新增待辦：本機第四份副本應終局遷移成 Junction，收斂成單一 source of truth——以此為前提整理尚待裁決的子項

**來源**：延續上方 2026-09-06「本機第四份路徑」發現段落（line 531）與 2026-09-07 F-O1b-2「minimal-fix，不同步升級」裁決（line 1052-1053）。另一 session（`07-plans/sgb-local-copy-publish-ignorenoise-expose/` Contract 執行完成後）使用者追問版號落差，實測發現比單一版本落差更根本的結構性事實：

- `01-intro/02-repo-clone/README.md` 本身已明載，`01-git-setup` 拷入的 seed 副本（包含 `synology-git-backend`）都應換成 Junction，否則會停在 seed 當下版本、不隨 pull 更新。
- `synology-agent-workspace.ps1`（`03-skills/tools/synology-agent-workspace/script/synology-agent-workspace.ps1` 第 73 行）內建 config 預設值本身就假設 `synologyGitBackendPath` 是 Junction 路徑。
- 但實測這台機器：`~/.claude/skills/` 底下其他 8 個 tool/behavior skill 全部正確 Junction 化，**唯獨 `synology-git-backend` 整個沒被裝進 `~/.claude/skills/`**（`Test-Path` 回 False），只存在 `~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 這份獨立拷貝（非 Junction，`LinkType` 為空）；`%APPDATA%\synology-agent-workspace\config.json` 的 `synologyGitBackendPath` 被改成指向這份獨立拷貝以繞過缺失的 Junction。既有 MEMORY（`reference-synology-agent-workspace-config-paths`，2026-09-04 記錄）當時已寫下這一點，但選擇繞過而非補 Junction，一放就沒人回頭修。
- 使用者本次明確裁示：**這份獨立拷貝終局要換成 Junction**，不再維持「本機第四份副本」這條獨立於 canonical 的版本線；本待辦以此為既定前提整理，不重新討論要不要做，只整理「怎麼做才安全」尚待裁決的子項。

**與既有 F-O1b-2 裁決的關係（更新，非推翻）**：F-O1b-2 當時裁定「minimal-fix，不同步升級、保留本機獨有的 `move` action」，理由是「同步新 action 屬 scope creep，超出當次 quoting 修復任務範圍」——這個裁決在**當次任務範圍**內仍然正確，但不代表這是終局狀態。既然終局要收斂成 Junction（不再有第二份 source of truth），F-O1b-2 保留的兩項本機專屬能力必須先有明確去向，才能無損轉換：

1. **`move` action**（canonical 兩個部署點 `03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/` 已移除，本機副本保留且已於 2026-09-07 O6 實際依賴它完成一次改名，commit `3381b2d`）。
2. **`Show-ProjectGovernanceReminder` / `$script:SgbLastCommittedPaths`**（v2.8.3 新增，本機專屬，canonical 完全沒有這段）。

**待辦（裁決順序，需依序處理，不可跳步）**：
1. 裁決上述兩項功能是否要正式吸收進兩個 canonical git-tracked 部署點：
   - 若吸收：分別評估 `move`（需要補齊上方 line 1193-1202 已記載的「`move`+`-Paths` scoped publish 會把 rename 拆成兩個 commit」已知陷阱，不能原封不動搬過去）與 `Show-ProjectGovernanceReminder` 兩項的實作方式，開一次獨立 `/project-run` Contract（targets 明確指向兩個 canonical 部署點），完成後兩個部署點與本機副本 capability 對齊。
   - 若不吸收（裁定這兩項本機專屬功能直接捨棄）：需先確認目前是否有其他 session/流程仍依賴 `move` action（上方記錄僅 2026-09-07 O6 一次實際使用案例，需要重新盤點是否還有其他呼叫點），確認捨棄不會造成既有流程斷裂。
2. 上述裁決完成、且必要的吸收 Contract（如果選擇吸收）已執行完畢後，才能安全執行 Junction 化本身：
   - 刪除 `~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 這份獨立拷貝（先確認無其他 config/reference 仍指向它）。
   - 在 `~/.claude/skills/synology-git-backend` 建立指向 clone（`~/.claude/claude-skills/03-skills/tools/synology-git-backend/`）的 Windows Junction，比照其他 8 個已正確 Junction 化的 skill。
   - 修正 `%APPDATA%\synology-agent-workspace\config.json` 的 `synologyGitBackendPath` 欄位，改回 `synology-agent-workspace.ps1` 內建的預設 Junction 路徑，移除目前指向獨立拷貝的 override。
3. 完成後回頭確認：本檔案 2026-09-06（line 531）、2026-09-07 F-O4-1/F-O1b-2（line 1041）、2026-09-08「補 `-IgnoreNoise`」（line 1339）三段記錄的「本機第四份副本」問題應同步標記為「已隨 Junction 化收斂消失」，不需要再個別維護（quoting bug、版本號落差、`-IgnoreNoise` 缺口都是「存在第二份副本」這個根本問題的症狀，Junction 化後症狀連同根因一併消失）。

**與另一專案 TODO 的關係**：`02-project/repeatable/asset-maintain/claude-skills-install-method/STATE.md`（commit `03a266a`）已記錄同一事件的另一半——`04-skill-ref-check` 目前只做正向掃描（檢查已存在的 Junction 是否正確），抓不到「canonical 有、但 `~/.claude/skills/` 整個沒裝」這類缺口（`synology-git-backend` 正是此案例）；該專案負責「安裝驗收機制」本身的補強，本專案（`synology-agent-workspace-maintain`）負責「這個具體案例要怎麼安全轉換」的治理裁決，兩者分工不同，不重複。

**disposition**: 待裁決（子項 1 需要人工判斷是否吸收 `move`/`Show-ProjectGovernanceReminder`，非本次待辦記錄本身能決定）。

**Priority**：Medium-High（每多一次本機副本的功能/版本 backport，就多一次人工同步成本與版本標示不準確風險；且目前 `%APPDATA%` config override 讓這個缺口對 `04-skill-ref-check` 隱形）。

**補充提醒**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/` QA 審核建議）：本機第四份副本的 README.md 已於同日補齊七則呼叫慣例／已知陷阱說明（見上方各對應段落的「已於本機 README.md 補充完成」記錄）；其中 6/7 項是通用工具知識（非本機副本專屬限制）。日後真正執行本節 Junction 化時，執行者應先檢查這份本機 README 裡的通用內容是否已同步流入 canonical 部署點（`03-skills/tools/synology-git-backend/README.md`／`06-utils/claude-tools/README.md`）的文件，避免 Junction 化收斂後遺漏這批知識。

**2026-10-02 補充**（`synology-agent-script-maintain` 專案撰寫 `TARGET.md` 過程中重新量測）：實測本機第四份副本 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`，版本註解／`describe` 已來到 `v2.8.7`，`-Action` ValidateSet 仍缺 `write-commit`／`verify-published`／`delete-branch` 三個 action；同時對照 `C:\Users\User\.claude\agent-space-rumi\skill\synology-git-backend\SKILL.md`（canonical 文件，v2.11.4）記載這三個 action 皆已存在。此為**同一條已知落差**（F-O1b-2 2026-09-07 裁定的 minimal-fix 政策下的預期結果），不是新問題，只是落差隨時間繼續拉大（2026-09-08 當時量到的缺口是 v2.8.4，現在是 v2.8.7，缺口三項不變）。

本次僅重新量測與記錄現況，**未**逕自 backport 三個 action 或執行 Junction 化——理由：(a) 逕自 backport 等同重蹈 F-O1b-2 已明確裁定迴避的 scope creep；(b) Junction 化需先完成本檔案子項 1（`move`／`Show-ProjectGovernanceReminder` 兩項本機專屬能力的吸收裁決）才能安全執行，該裁決本身需要使用者裁示，非本次單一量測動作能代為決定。是否現在啟動裁決流程，待使用者回應。

**2026-10-02 裁決（使用者直接答覆）**：子項 1 兩項本機專屬能力**均選擇「吸收進 canonical」**——`move` action 與 `Show-ProjectGovernanceReminder` / `$script:SgbLastCommittedPaths` 都要正式搬進兩個 canonical 部署點（`03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/`），不捨棄。

**狀態更新**：子項 1 的裁決本身已完成，disposition 由「待裁決」改為「待執行」。依上方既定順序，下一步是開一次獨立 `/project-run` Contract，targets 明確指向上述兩個 canonical 部署點，範圍涵蓋：
1. `move` action：需處理已知陷阱（`move` + `-Paths` 範圍化 publish 會把一次 rename 拆成兩個 commit，不能原封不動搬過去）。
2. `Show-ProjectGovernanceReminder` / `$script:SgbLastCommittedPaths`：本機 v2.8.3 新增、canonical 從未有過的功能，需設計如何併入。

Contract 完成、兩個 canonical 部署點與本機副本 capability 對齊後，才進入子項 2（刪除本機獨立拷貝 → 建立 Junction → 修正 `config.json` override）。本次僅記錄裁決，尚未啟動 `/project-run`。

---

