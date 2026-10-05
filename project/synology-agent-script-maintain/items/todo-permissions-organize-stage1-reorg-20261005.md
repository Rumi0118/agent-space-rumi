# 2026-10-05 待辦：/permissions-organize 瘦身為僅第一段 permission-lifecycle 稽核，並部署進 agent-space-rumi

## 背景

`/permissions-organize`（原始版本目前只存在本機 `C:\Users\Synology\.claude\commands\permissions-organize.md`，
尚未收進 `agent-space-rumi/commands`）原先設計分三段：第一段 permission-lifecycle §C-3 稽核、第二段
delegation-maintenance §禮5 健康檢查、第三段 MEMORY 同步。本次 session 手動跑過一輪第一段後，使用者
比對原始 command 定義，做出以下裁示：

1. 第二段的關注點已經併入 `agent-framework/commands/close-session-check.md` 的 Intent 2
   （Token-saving opportunities：consolidate into script/skill/command），不需要在本 command 重複。
   （已實地讀取 `close-session-check.md` 內容核對，Intent 2 確實涵蓋「觀察到的重複操作 -> 建議收斂
   成 script/skill/command」這個性質，與原第二段「確認 delegation surface 都有對應 allow rule」
   是同一類關注點的不同顆粒度，可視為已整合。）
2. 第三段 MEMORY 同步「對跨機協作不利」——使用者明確否決，不恢復。
3. 固定回報格式保留。
4. 原始版本另外帶兩個 stale bug：hook script 路徑寫死 `C:\Users\rumilu\...`（這台機器實際帳號是
   `Synology`）、第二段引用已退役的 `script-steward.ps1`（已失效 2026-09-12，見 MEMORY
   `feedback-use-script-steward-for-git-not-raw-backend`）。這兩個 bug 隨第二段整段移除自動解決。

## Contract

**範圍**：
- 重寫 `/permissions-organize` 成僅含第一段 permission-lifecycle §C-3 稽核 + 固定回報格式；hook
  script 路徑改走 permission-lifecycle SKILL §C-3 既有的 `<permission-lifecycle-hook-script>` MEMORY
  slug 解法，不在 command 本身硬編碼（根治重複維護兩份路徑導致漂移的根因，而非只修正路徑字串）。
- 新檔案落地到 `agent-space-rumi/commands/permissions-organize.md`（目前尚不存在，為新增，非覆寫）。
- 在 `agent-space-rumi/install/manifest/install-items.json` 新增一筆 `type: command` 項目，讓
  `/space-install`／`/space-verify` 既有的 manifest-driven 流程自動涵蓋這個新 command。
- 本次任務記錄為 `synology-agent-script-maintain` 專案的一筆待辦，全程依 `/project-run` 走
  Contract -> Plan -> Execute -> QA。

**路徑判斷**：改動對象是 `agent-space-rumi`（個人工具 repo），不是 `agent-framework` 下的共用治理
檔案；範圍侷限在單一 command 定義 + 一筆 manifest 項目 + 一筆待辦記錄，但涉及多個檔案、需要完整
書面計畫才能動手 -> **Light path / Tier 2**。

**驗收標準**：
1. `agent-space-rumi/commands/permissions-organize.md` 存在，內容只含第一段稽核 + 固定回報格式，
   不含第二／三段，不含任何寫死的單機路徑。
2. `install-items.json` 新增的 `permissions-organize` 項目 schema 與既有 `close-check-rumi` 項目一致
   （`id`/`type`/`source_subpath`/`deploy_target`）。
3. 本機 `C:\Users\Synology\.claude\commands\permissions-organize.md`（目前的舊版）透過既有
   manifest-driven 部署機制（`bootstrap-install.ps1`）同步更新為新內容，不另開第二條手動覆寫管道。
4. 所有遠端寫入透過 `synology-git-backend.ps1` 的 SSH 管道完成（`write-commit`），不直接從 Windows
   端 `git push`（依 MEMORY `feedback-gitlab-via-jenkins` 的 GitLab/Jenkins-only 鐵則）。
5. QA 階段：本機尚未部署 `/contract-check`（已知缺口，見
   `items/todo-framework-manifest-missing-contract-check-20260930.md`），依本專案既有 precedent
   （`archive/todo-native-ssh-postpublish-verify-script-20261001.md`）改採對上述 1-4 項逐項人工稽核，
   如實記錄結論，不虛報 GREEN。
