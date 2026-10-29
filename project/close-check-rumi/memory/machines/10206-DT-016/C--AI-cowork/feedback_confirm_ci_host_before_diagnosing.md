---
name: feedback-confirm-ci-host-before-diagnosing
description: 診斷 CI/Jenkins 問題前先跟用戶確認確切目標主機，不要用 memory 裡舊的單一主機記錄去假設
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2300a980-daa2-4c13-93e2-4c013558903b
  modified: 2026-08-26T07:02:43.495Z
---

用戶是 QA 工程師，會碰到的 CI 測試主機本來就有很多台，且常有相似命名（例如 `rumi725p.synology.me` 與 `SNQSynoCamCI.synology.me`）。診斷 CI/Jenkins 相關問題前，一定要先跟用戶確認「這次失敗的確切目標主機是哪一台」，不要直接套用 memory 裡舊的單一主機記錄去 SSH 操作。

**Why**：曾經直接假設 memory 裡記錄的 `rumi725p.synology.me`（實際是 DS725+，用戶個人對照測試機）就是 Jenkins CI 主機，SSH 進去診斷、pull image 測試，結果那台根本不是失敗 job 實際跑的節點（真正的節點是 `SynoCam-CI` label，機器是 `SNQSynoCamCI.synology.me`）。白做工，且差點把診斷結論套用到錯的機器上。

**How to apply**：
- 看到 Jenkins log 時，先看 `Running on <node-label>` 這行找出真正執行節點的 label/hostname，不要只憑經驗跳過。
- memory 裡記錄的「XX 測試機」是特定情境下的單一機器，不代表所有同類任務都用同一台——尤其用戶明確是 QA、環境裡機器數量本來就多。
- 公用/共用機器（多人使用）診斷前，先問用戶是否介意直接操作；若用戶要親自操作（如 [[project_synocam_ci_registry_auth]] 案例），改成提供診斷指令清單，不自己動手。
