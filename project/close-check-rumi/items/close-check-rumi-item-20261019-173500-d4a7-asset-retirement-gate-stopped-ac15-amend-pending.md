## asset-retirement-reference-sweep：最終檢查依 §16 停止，Contract AC 15 漏列 `USER-PROMPT.md`，需新一輪修訂與重跑

**現象**：agent-workspace 的 `asset-maintain/agent-workspace-maintain/items/todo-asset-retirement-reference-sweep/item.md` 產出已全部發布（agent-framework 遠端 HEAD 含 `601ca62`／`04de450`／`bd2cd93`，asset-set SKILL v0.26.0 新增 `## 10. Retirement check`，部署 clone 同步 OK、manifest 全 OK），但 `/gate-qa` 第 1 輪 FAIL（Q10）、第 2 輪 FAIL（Q15、Q21），依 project-run §16 規則 (a)(c) 停止，不宣告 DONE，item 與 `STATE.md` 列仍是 `todo-`／待辦。原因是 Contract AC 15 的檔案清單漏寫 `skills/asset-set/USER-PROMPT.md`（實際有逐字附上使用者原話，+15 行）。完整交接紀錄在該 item 的「最終檢查紀錄與交接（project-run §16）」一節。

重驗方式：`grep -c "最終檢查紀錄與交接" /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain/items/todo-asset-retirement-reference-sweep/item.md` 為 1，且 `ls /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain/items/ | grep asset-retirement-reference-sweep` 仍是 `todo-` 前綴（未改為 `done-`、未在 archive/）即現象仍成立。

**為什麼 agent 不能直接處理**：§16 的非收斂停止規則明定該輪不得延續、DONE 不可在 no 存在時宣告；本 session 已是第 2 輪，再自行改 Contract 後重跑會等於在同一輪內自我放行。必須由接手的另一個 agent 開新一輪（§15 第 6 點修訂 Contract、舊文附到 `history.md`，再由新的 fresh agent 重跑完整最終檢查）。

**建議下一步**：接手 agent 修訂 AC 15，把 `USER-PROMPT.md` 補進檔案清單（舊文逐字附到 item 資料夾的 `history.md`）；不改任何產出；以新的 fresh agent 重跑 `/gate-qa` 全部題目；全 yes 後依 §9 結案（`check-state-items-consistency.ps1` 前後各跑、STATE.md 列移到完成、`todo-` 改 `done-` 並歸檔）。順帶可修正 Contract 末尾「部署副本」一節在 Windows 本機解析不到的相對連結。相關：[[close-check-rumi-item-20261019-120000-7c3e-q19-gate-qa-round2-fail-item-already-archived]]（同類 gate 停止案例）。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: unclear condition
manual: command not allowed
```
