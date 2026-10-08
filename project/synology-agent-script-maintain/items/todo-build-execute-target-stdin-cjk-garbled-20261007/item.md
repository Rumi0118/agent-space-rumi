# todo：execute-division build-execute-target.ps1 讀 STDIN JSON 遇 CJK 在 PowerShell 5.1 亂碼

來源：2026-10-07 `/close-check-rumi` 步驟 1（Intent 2，固定動作）。

## 現象
`build-execute-target.ps1` 從 STDIN 讀 JSON，Windows PowerShell 5.1 預設編碼會把 CJK 轉成亂碼，報「STDIN is not valid JSON」；使用者 prompt 含中文時必須手動改成純 ASCII payload 才能成功。

## 為什麼不是 LLM 工作
純編碼問題，修法固定：腳本讀 STDIN 時以 UTF-8 解碼（`[Console]::InputEncoding`／讀 raw bytes 再 `UTF8.GetString`），或提供 `-PayloadFile` 參數；不需判斷。

## 建議下一步
修腳本並加含 CJK payload 的回歸測試（先 RED 再 GREEN）。腳本屬 agent-framework 的 execute-division，修改走 `/asset-set` 流程。

---

## Tier 判定（2026-10-08，/project-run）

**Tier 1**。理由：目標 `execute-division`（`agent-framework/skills/execute-division/`）是共享治理資產，依使用者慣例走 `/asset-set` + `/execute-division`。選此項的依據：以 TARGET.md 為基準，修後每次 Tier 1 都不用再手動把中文 prompt 改成純 ASCII payload，且修法固定、改動很小。

## 現況確認（2026-10-08 實測）

`build-execute-target.ps1` 第 54 行為 `[Console]::In.ReadToEnd()`（依主控台碼頁解碼）。用 Bash `cat payload.json | powershell -File build-execute-target.ps1`（payload 含中文）實測：exit 2，`REFUSE: STDIN is not valid JSON`，內容已變 mojibake，與 item 描述一致。另補一個邊界：呼叫端若是 PowerShell 5.1 且以物件管線（`$str | powershell -File ...`）送字串，編碼由呼叫端的 `$OutputEncoding`（預設 ASCII）決定，中文在送出前就已變 `?`，被呼叫端無法修復；這類呼叫端需要 `-PayloadFile`。

## Contract

### Scope
只改 `agent-framework/skills/execute-division/` 下三處：`script/build-execute-target.ps1`、`tests/script/run-all.ps1`（加回歸案例）、`SKILL.md`（記錄 STDIN 為 UTF-8 與新參數，版本 0.5.0 → 0.5.1）。不改 `finalize-execute-target.ps1`、README、其他 skill；不改既有 STDIN JSON schema 與 fail-closed 行為。

### 驗收標準
1. STDIN 以 UTF-8 位元組解碼，與主控台碼頁無關：以 UTF-8 位元組送入含中文的 payload，exit 0，產出的 execute-target JSON 中 `user_prompt`、branch `title`／`scope` 與原文逐字相同。
2. STDIN 若帶 UTF-8 BOM 也能解析（BOM 被去除，不造成 JSON 錯誤）。
3. 新增選用參數 `-PayloadFile <path>`：從檔案以 UTF-8 讀 payload（含 BOM 亦可），行為與 STDIN 路徑相同；檔案不存在或為空 → fail-closed（exit 2、不寫 execute-target）；同時未給 `-PayloadFile` 與 STDIN 時沿用既有 STDIN 路徑。
4. 既有 7 個案例（golden-path 與 6 個 refuse）全數維持 GREEN，fail-closed 行為（exit 2、不寫檔）不變。
5. 新增回歸案例先 RED 再 GREEN：對修改前的腳本，中文 STDIN 案例與 `-PayloadFile` 案例必須 RED（證明有鑑別力）；修改後 GREEN。回歸套件 `run-all.ps1` 全綠。
6. `SKILL.md` 的 Divide 節載明：STDIN 一律當 UTF-8 解碼、`-PayloadFile` 是 PowerShell 呼叫端的建議做法；版本 0.5.1；`tests/self/` 既有檢查在改動前後失敗清單無新增（基準於 Execute 前先量）。
7. 變更範圍只含 Scope 列的三個檔案（以 `git diff --stat` 為證）；`/project-run` §3 關聯檢查（`check-references.ps1`）已執行並逐一確認。
8. 收尾：item 搬 archive、STATE.md 改列已完成、`check-state-items-consistency.ps1` exit 0；變更經 backend 發布（見下方「發布」）。

### 發布
agent-framework 與 agent-space-rumi 各自 commit；是否 push 到 NAS 在 QA 通過後另行向使用者確認（push 屬對外動作）。

## State Tracker

- 目前目標：修 build-execute-target.ps1 讀 STDIN 的 UTF-8 解碼，並加 `-PayloadFile`
- 目前階段與進度：Contract 完成
- 已完成：Tier 判定、現況確認、Contract
- 阻塞：無
- 下一步：Plan（Divide 成分支、Plan QA Gate）
- 關鍵檔案：`agent-framework/skills/execute-division/script/build-execute-target.ps1`、`tests/script/run-all.ps1`、`SKILL.md`
- 待決：push 授權

## Session Log

- 2026-10-08 Contract：item 轉資料夾（§12），實測重現亂碼，寫 Contract。
