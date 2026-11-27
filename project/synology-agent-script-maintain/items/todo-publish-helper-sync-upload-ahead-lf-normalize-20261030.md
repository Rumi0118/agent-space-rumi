# 發布 helper 每次由 agent 手寫 PowerShell（FileMap／LF／BaseCommit），應固化成 backend 的一個 action

**狀態**：待辦
**記錄日期**：2026-10-30
**來源**：`/close-check-rumi` 步驟 1 Intent 2（不需 LLM 介入的固定動作），依「Session 收尾要求」第 1 點立刻記錄；本項只記錄動作存在，不動手解決。

## 現象
2026-10-30 的 `/auto-project-run --run` 要把本機 clone 改好的幾個檔案發布到 NAS 兩個 repo，試了三種做法才成功，前兩種浪費大量 token：
1. v1.6 的 `write` + `publish`：`.basehash` baseline guard 拒絕覆蓋；`publish` 的 `pull --rebase` 在 NAS 工作樹有他人 WIP 時失敗。
2. Windows clone（autocrlf=true）上傳的是 CRLF，NAS 提交變成整檔 diff；只好在 NAS 用原生 ssh 收回 commit，再 `sed -i 's/\r$//'` 轉 LF 後重傳。
3. 最後用 v2 的 `sync-upload-ahead -TempWorktree`，每次都要：`rev-parse` 取上游 tip → 寫 FileMap JSON → 寫 message 檔 → 帶 `-BaseCommit`，檔案內容先轉 LF。這段固定流程寫成 `C:/ClaudeCode/tmp/pub2.ps1` 的 `Run-Sync`，只存在這台機器的 tmp。
另外 git-bash 呼叫時 `/home/...` 參數被轉成 Windows 路徑（要 `MSYS_NO_PATHCONV=1`）、命令文字含特定字樣會被 hook 掃描攔下，每次都要重新踩一次。

```reverify
manual: 無法機械重驗；看 synology-git-backend SKILL 是否已有 publish-files 類 action
```

## 為什麼 agent 不能直接處理
- 動作固定、不需 LLM 判斷，但要修改的是 `synology-git-backend`／`synology-agent-script` 本身的 SKILL 與腳本，屬該專案的 item，需經 `/project-run` 與 sgb-spec-gate；收尾流程裡只負責記錄。

## 建議下一步
1. 在 `synology-git-backend` 加一個 action（例如 `publish-files`）：參數是「本機路徑→遠端路徑」對照與訊息，內部自動 `rev-parse` 取 tip、把內容轉 LF、用 `sync-upload-ahead -TempWorktree` 上傳。
2. 或至少把 `Run-Sync` 收進 `synology-agent-script` 當標準 helper，並在 SKILL 寫明「Windows clone 上傳必須先轉 LF」與「git-bash 要 `MSYS_NO_PATHCONV=1`」。
3. 與既有的發布 helper 不可靠類 item 一併處理。

## 合併（2026-11-27，/auto-project-run review-3）

理由：同一個發布 helper 要處理的 EOL 正規化與重讀 baseline。以下 item 併入本項，各自要處理的內容：

- [todo-fresh-project-copy-fetch-and-baseline-reread-20261022](../archive/merged-fresh-project-copy-fetch-and-baseline-reread-20261022.md)：todo：固化「從遠端取一份完整專案新副本」與「baseline 不符時重讀再推」兩個固定動作（2026-10-22）
- [todo-sync-upload-ahead-eol-20261019](../archive/merged-sync-upload-ahead-eol-20261019.md)：`sync-upload-ahead` 不處理行尾：本機 `core.autocrlf=true` 時，上傳的檔案以 CRLF 進 NAS 倉庫，整檔變成差異

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：發布 helper 處理 EOL 正規化與重讀 baseline（含已併入的兩項）

- 目標：發布 helper 處理 EOL 正規化與重讀 baseline（含已併入的兩項）。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：放 backend action 或 sas helper 依 SPEC 的邊界自決並寫明依據；與 sgb-publish-sync-sequence-helper 重疊的部分以先完成者為準，另一項只記連結。
- 已裁決：（無）
