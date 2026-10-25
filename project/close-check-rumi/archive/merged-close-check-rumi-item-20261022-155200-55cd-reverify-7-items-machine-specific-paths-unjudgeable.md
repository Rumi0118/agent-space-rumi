# reverify 有 7 筆 item 的檢查寫成他機路徑或已不存在的路徑，本機無法判定

## 現象
- 2026-10-22 收尾跑 `reverify.py`（本機 clone，items=100）結果有 7 筆 `ERROR`：b3d9、e7c3、e7a4（exit 2）與 b1d7、5481、e2b8、9a2d（exit 128）。
- 原因是 check 指令寫死他台機器的路徑（`C:/Users/User/.claude/agent-workspace`、`C:/Users/rumilu/.claude/...`）、本機已不存在的 `C:/ClaudeCode/prl-work/tasks1`，或指向已搬走的檔案；本機 `~/.claude` 底下現在沒有 agent-workspace clone。
- 另外：在 NAS 上跑 `reverify.py` 會讓所有 `ssh` / `nas` 檢查失敗（約 29 筆 ssh failed），必須在本機 clone 跑。
- 這 7 筆的原現象很可能已消失（本機沒有 aw clone，相關 diverged／dirty 描述的對象不存在），但現在只能憑推測，未經檢查證實。

```reverify
manual: 逐筆把 check 改成本機可執行的檢查（nas 前綴或本機存在的路徑）；改完後 reverify.py 這 7 筆不再是 ERROR
```

## 為什麼 agent 不能直接處理
- 改寫 item 的 check 屬於改既有待辦內容；需逐筆判斷原現象是否仍成立（涉及其他專案狀態），收尾只做重驗與封存事實類，不憑推測改寫或封存。

## 建議下一步
- 逐筆把 check 改為 `nas ...` 或本機可驗的路徑；能證實現象已消失者 `rename-then-archive`。
- 在 `close-check-rumi-scan` 的 SKILL 補一句：reverify.py 必須在本機 clone 執行，不要在 NAS 上跑。

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261024-014728-bd06-reverify-error-rows-git-exit128.md](../items/close-check-rumi-item-20261024-014728-bd06-reverify-error-rows-git-exit128.md)。reverify 對 7 個 item 的機器專屬路徑無法判定（同屬 reverify 對錯誤列的處理缺口）。
