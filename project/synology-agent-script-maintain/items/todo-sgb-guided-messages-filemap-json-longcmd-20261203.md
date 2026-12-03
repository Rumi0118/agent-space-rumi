---
狀態: 待辦
日期: 2026-12-03
---

# sgb 呼叫端錯誤訊息補引導（第二批）：-FileMapFile、sync-upload-ahead 的 JSON／local 欄／非法路徑、ssh.exe 命令列過長

- 建立：2026-12-03（來自 [todo-office-sheet-tid16-fail-collect-and-prevent-20261128](../archive/done-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md) 的 FAIL 分類）
- 類型：功能增強（synology-git-backend，訊息引導，不新增封堵）
- 依據：使用者 2026-11-27 常設裁示「不要用封堵的方式去做，看有沒有辦法用引導的或者其他方法」

## 現況（tid=16 蒐集）

- `-FileMapFile not found`（約 11 列）：2302、2747、3056 行附近，訊息沒說明檔案格式與正確路徑寫法。
- sync-upload-ahead 的 `not valid JSON (fail-closed)`（5 列）、`entry missing 'local' key`（4 列）、`local file not found`（4 列）、`Illegal characters in path`（6 列）：訊息沒有範例。
- `ssh.exe` 命令列過長（7 列，ACTION_FAILED）：沒有 live item；已封存的 done-publish-large-paths-command-line-too-long-20261007 只處理過一種路徑。

## 要做的事

1. 對上述每種訊息加範例與下一步（FileMap 範例 JSON、正確 `local` 欄寫法）。
2. 命令列過長：調查是哪個動作組出過長命令，改成走檔案或分批，並給下一步。
3. 每個方法過 initiative 檢查；先 Contract 再 TDD；改 backend 要同步 SPEC 並跑 /sgb-spec-gate。
