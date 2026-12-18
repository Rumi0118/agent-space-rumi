# agent-space-rumi/project 資料夾分類整理

**狀態**：待辦（2026-12-18 建立）
**來源**：使用者 2026-12-18 原話：「https://github.com/Rumi0118/agent-space-rumi/tree/master/project 資料夾也要分類整理」

現況：project/ 下有 one-shot、repeatable/<domain>/<topic>，另有四個 flat project（close-check-rumi、space-install、synology-agent-script-maintain、todo-report）。做法：依 TAXONOMY（one-shot / repeatable/<domain>/<topic>）把 flat project 歸位，並確認 domain 命名一致。

## 方向修正（2026-12-18，使用者指示）

使用者原話：「在 project 整理的那個 item 我想要把一次性和重複性的這一層拿掉把內容網上一層，已完成或者已經不需要再用的就移到 archived 就好了，不需要預設分成一次性和重複性了」

取代上面「依 TAXONOMY（one-shot / repeatable/<domain>/<topic>）歸位」的做法：

- 拿掉 `one-shot` 與 `repeatable` 這一層，不再預設把 project 分成一次性和重複性。
- 原本在 `one-shot/`、`repeatable/` 底下的內容往上提一層，直接放在 `project/` 下（含 `repeatable/` 底下的 `<domain>`，如何呈現留到動手時看內容再定，不預設）。
- 已完成或已不需要再用的 project 移到 `archived`，不再靠 one-shot／repeatable 區分。
- 四個 flat project（close-check-rumi、space-install、synology-agent-script-maintain、todo-report）照新結構處理，不需要另外歸位。
- 與 `todo-archived-folder.md` 相關，動手前要先對照該 item 的 archived 位置與命名。
- 動手時，引用 `repeatable/` 或 `one-shot/` 路徑的文件（本資產的 STATE、items、runtime，以及其他資產的 SKILL／command）要一起檢查更新。

狀態：方向已記錄，尚未動手。
