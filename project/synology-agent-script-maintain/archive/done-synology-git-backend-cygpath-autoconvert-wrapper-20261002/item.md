# 新增待辦（2026-10-02）

## 現象

每次從 Bash（git-bash／MSYS 風格路徑）呼叫 `synology-git-backend.ps1` 的 `read`/`write` 等帶 `-LocalFile` 參數的 action 時，若路徑是 git-bash 風格（例如 `/c/Users/...` 或相對路徑），PowerShell 原生處理路徑的方式與 MSYS 轉譯規則不一致，過去已有多次因此造成的已知陷阱（見既有 memory：baseline 綁定本機路徑而非遠端路徑、MSYS path-mangling 造成假成功等），每次都需要人工先用 `cygpath -w`/`cygpath -u` 手動轉換成 Windows 原生路徑格式再傳入，才能確保與後續雜湊比對/baseline 記錄使用的是同一個路徑字串。

## 為什麼不能直接處理

這是一個腳本層級的功能補強（為 wrapper 增加路徑正規化邏輯），不是單次呼叫可以繞過的問題，也不是本次 `/close-check-rumi` session 的任務範圍——擅自修改 `synology-git-backend.ps1` 本體邏輯需要先確認所有既有呼叫方（分散在多個不同 session／工具）不會因路徑正規化行為改變而受影響，應該走正式的腳本維護流程而非在收尾 session 中臨時加補丁。

## 建議下一步

在 `synology-git-backend.ps1` 的 `-LocalFile` 參數處理邏輯最前面，統一加入路徑正規化步驟：偵測輸入路徑若為 MSYS/git-bash 風格（例如以 `/c/`、`/d/` 等單一磁碟機代號開頭的 POSIX 路徑），自動轉換為 Windows 原生路徑（等同 `cygpath -w` 的行為）後再進行後續雜湊計算與 baseline 比對，讓呼叫端不需要每次手動轉換。實作前應盤點現有所有呼叫端是否有依賴目前「原樣傳遞路徑字串」行為的用法，避免正規化後 baseline 比對出現非預期變化。本項僅記錄需求，不在本次 session 內實作。

## Contract（2026-10-07，`/project-run`）

**路徑判定**：heavy path——動 `skill/synology-git-backend/` 治理資產（SKILL.md／README.md／腳本版本），走 asset-set 治理 + execute-division/execute-item。

**現況核實**：2026-10-07 實測 `MSYS2_ARG_CONV_EXCL='*'` 時 `read -LocalFile /c/Users/.../x.md`，scp 下載成功但 `Get-LocalFileHash` 回空而 throw（`synology-git-backend.ps1:1392`）；預設轉換開啟時則正常。`-RemoteRoot` 已於 v2.13.1 處理，本項為本機路徑參數。

**Scope**：`-LocalFile`、`-MessageFile`、`-SshKey`、`-FileMapFile`、`-AuditLogPath` 五個本機路徑參數；僅 `synology-git-backend` 本體（含 README／SKILL.md／測試），不動其他部署副本。

**Goal**：Git Bash 風格本機路徑（`/c/Users/...`、`/cygdrive/c/...`）進入點自動轉 Windows 原生路徑，呼叫端免手動 `cygpath -w`；已是 Windows 路徑或相對路徑者行為不變。

**驗收標準**
  1. `AC-1` 單元測試：`Resolve-LocalPath` 將 `/c/x/y`、`/C/x`、`/cygdrive/d/x`、`/c`（僅磁碟機）轉為 `C:\x\y`／`C:\x`／`D:\x`／`C:\`；Windows 路徑、相對路徑、空值、非磁碟機 POSIX（`/home/x`、`/tmp/x`）原樣返回；RED 先行。
  2. `AC-2` 主腳本進入點對五個參數套用，且在任何使用前（`Test-Path`、scp、hash）完成。
  3. `AC-3` 實機：`MSYS2_ARG_CONV_EXCL='*'` 下 `read -LocalFile /c/...` 成功寫入檔案並記錄 baseline；預設轉換下行為不變。
  4. `AC-4` 無回歸：既有測試相對 `execution/baseline.txt` 無新增失敗；`-RemoteRoot` 行為不變。
  5. `AC-5` 治理落地：版本 v2.13.2（header／describe／SKILL.md 一致）、README／SKILL.md 說明、`check-version-and-publish-scope.tests.ps1` 通過。
  6. `AC-6` 結案：item 資料夾歸檔、STATE 改列、consistency exit 0、發布 NAS。

## Plan

**Reuse**：沿用 `remote-root-normalizer.ps1` 的 dot-source 純函式模式，在同檔新增 `Resolve-LocalPath`（不新增檔案）。

**規則**：`^/cygdrive/([A-Za-z])(/(.*))?$` 或 `^/([A-Za-z])(/(.*))?$` → `<大寫磁碟機>:\<rest，/ 換 \>`；其他原樣。

- Branch B1 `local-path-normalizer`（TDD）：`tests/local-path-normalizer.tests.ps1` 先對 stub RED，再實作 GREEN。對應 AC-1。
- Branch B2 `wire-version-docs-live`（依賴 B1）：主腳本在 `Resolve-RemoteRoot` 後對五參數套用；版本 v2.13.2；README／SKILL.md；`tests/self/...-local-path-normalizer-v2132.ps1`；實機驗證。對應 AC-2、AC-3、AC-4、AC-5。
- 結案 AC-6 於 closeout。

## Plan QA 修訂（2026-10-07，qa-coverage-verifier 審查後；以下取代前述 Contract／Plan 的衝突處）

**使用者裁示**：單字母開頭路徑一律視為磁碟機；轉換發生時往 stderr 印一行提示（`[local-path] converted '<in>' -> '<out>'`）。

**採納的缺口修正**
- Scope 增加 `-FileMapFile` JSON 內每筆 `local` 欄位（push-files、sync-upload-ahead 兩處解析後各自套用）。主腳本 `-LocalFile` 另含 `archive` 類動作（約 line 1847）同一參數，進入點轉換即涵蓋。
- 函式放新檔 `local-path-normalizer.ps1`（沿用 `remote-root-normalizer.ps1` 模式，dot-source，可無 SSH 單測）；不再說「同檔」。
- 套用順序：在 `$sshKeyPath` 的 `ExpandEnvironmentVariables`（約 line 495）之前，先轉 `-SshKey`，其餘參數同位置轉；環境變數展開在轉換後。
- AC-1 補測：`/c/`、`/cygdrive/c`、`/cygdrive/cc/x`（原樣）、`//server/share`、`/c:/x`、`C:/x/y`（原樣）、空白與中文字元、混合分隔、`~`。
- AC-3 擴充：`read`、`write`、`push-files`（`-FileMapFile` 含 `/c/` 的 local）、`-MessageFile`、`-SshKey` 於 `MSYS2_ARG_CONV_EXCL='*'` 下；負向：`/c/` 不存在檔案須給「not found」類明確錯誤而非空 hash；轉換前舊 baseline（`.basehash` 以 `$LocalFile` 為名）仍匹配（轉換後同一檔案產生同一 `.basehash` 位置）。
- AC-4：明列執行 `remote-root-normalizer.tests.ps1`、既有 self 測試與 baseline 比對。
- 呼叫端盤點（原 item 要求）：`.basehash`／`.remote-latest` 皆由 `$LocalFile` 派生，轉換於進入點完成後路徑一致；列入 Execute 紀錄。
- 版本：v2.13.2（行為變更於 SKILL.md／README 明載）。

## Execute / QA 紀錄（2026-10-07）

路徑：heavy（治理資產 synology-git-backend，v2.13.1 → v2.13.2）。commits：`88a2c99`（實作）、其後 QA 修正 commit。

- AC-1 PASS：`tests/local-path-normalizer.tests.ps1` 先對缺檔 RED，實作後 GREEN；含 `/c/`、`/cygdrive/c`、`/cygdrive/cc/x`、UNC、`/c:/x`、`C:/x/y`、空白／中文、尾端換行。
- AC-2 PASS：進入點 5 參數 + push-files／sync-upload-ahead 的 FileMap `local`，皆在 `$sshKeyPath` 展開與任何 Test-Path／scp／hash 之前（post-review 逐點確認）。
- AC-3 PASS（部分實機）：`MSYS2_ARG_CONV_EXCL='*'` 下 `read -LocalFile /c/...` 成功、`.basehash` 位置不變；`write` 與 push-files FileMap 對不存在的 `/c/` 路徑回明確「not found: C:\...」。未實機：`-MessageFile` 與真正寫入遠端（避免動正式 repo），由單元測試與程式審查涵蓋。
- AC-4 PASS：其餘測試 exit code 與 baseline 完全相同；`remote-root-normalizer` 測試 PASS。
- AC-5 PASS：header／describe／SKILL.md 皆 v2.13.2；`check-version-and-publish-scope.tests.ps1` PASS；README/SKILL.md 明載行為變更。
- 呼叫端盤點：`.basehash`／`.remote-latest` 由 `$LocalFile` 派生，轉換於進入點完成故一致；`native-publish-verify.ps1` 有自己的參數不經此轉換（行為不變）。
- section 3 check-references：關聯檔僅一般性提及腳本名稱，語意不受影響。
- post-review（qa-coverage-verifier）：無 Blocker/Major；M3 改 `\z` 並補測、README 兩處過時敘述補註；M1/M2（`/cygdrive/x`、前綴不分大小寫）屬已裁示的單字母規則之延伸，接受。
