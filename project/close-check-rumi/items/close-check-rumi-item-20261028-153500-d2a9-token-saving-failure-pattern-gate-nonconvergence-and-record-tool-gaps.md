# token-saving `todo-local-queue-failure-pattern-feedback` 的 /gate-qa 非收斂停止，以及兩個記錄工具的缺口

來源：2026-10-28 /project-run 同一個 session 的收尾。

現象：
1. token-saving 的 `items/todo-local-queue-failure-pattern-feedback/item.md` 四個原 branch 與一個修正 branch 都 COMPLETE 並發布（agent-framework `b14be6a`、agent-workspace 見 item），但 /gate-qa 第 1 輪 qa-18、qa-19 為 no，第 2 輪 qa-15.11、qa-15.13、qa-18 為 no，依 project-run §16 非收斂停止（`run-mark end NON-CONVERGENCE`），item 仍是 `todo-`，沒有 closeout，收尾後驗證（`/framework-install`、Mac mini 重新部署並重啟 Worker 讓新版 `queue.py` 生效、投影片重新匯入、`/token-saving-check`）都未做。第 2 輪後我已修完三項 no 並發布，但沒有新的 reviewer 驗證。
2. `script/record-command.ps1` 在 cp950 主控台下，把外部程式的 UTF-8 輸出記成 `??`：`queue.py list` 的 status「取消」被記成 `??`，第 1 輪審查者靠字元數接受，第 2 輪審查者判 qa-15.13 no。解法是呼叫前先 `[Console]::OutputEncoding=UTF8` 並設 `PYTHONIOENCODING=utf-8`，但這要呼叫端自己知道。
3. `record-command.ps1` 從 bash 呼叫時，以 `-Exe` 加其後的 dash 參數會撞 PowerShell 的 `ParameterAlreadyBound`；實際可行的是 `powershell -Command "& record-command.ps1 -ItemPath ... -Exe ... -Arguments @(...)"`，文件沒有寫這個用法。

為什麼 agent 不能直接處理：(1) 非收斂停止是 project-run 規則的結果，不允許判「不適用」或再派輪，接手要由新的 agent 在新週期做，且 qa-18 牽涉 asset-set §4（SKILL 不寫死外部名稱）與 Contract 準則 5（要求樣態表列出出現的 task）的取捨，已在 item 內修訂 Contract；(2)(3) 是 project-run 的腳本，屬 `project-running-maintain` 專案，這次 session 沒有授權改它。

建議下一步：(1) 新 agent 讀該 item 的 `## Handoff record（2026-10-28，/gate-qa 非收斂停止）`，先 `check-gate-ready.ps1`，掃 local-queue 與 token-saving-check 的 SKILL.md 有無硬寫的專案名、task id、路徑，再派新的 fresh reviewer 重跑完整 /gate-qa，通過後 closeout 與收尾後驗證；(2)(3) 在 `project-running-maintain` 開 item：`record-command.ps1` 內設 `[Console]::OutputEncoding` 為 UTF-8 並把子行程輸出以 UTF-8 解碼，並在 SKILL 補上從 bash 呼叫的寫法與測試。

```reverify
manual: item 是否仍停在非收斂停止、record-command 是否已修，需讀內文與實跑，無法機械重驗
```
