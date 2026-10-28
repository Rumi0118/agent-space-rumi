# auto-project-run 的 archive_item.py 不能封存非 `todo-` 前綴的 item（如 close-check-rumi-item-*）

## 現象

2026-10-28 第 8 輪 /auto-project-run（token-saving）要封存 7 個 `items/close-check-rumi-item-<時間>-<hash>-<slug>.md`（2026-10-25 由 close-check-rumi 移入，檔名沒有 `todo-` 前綴）。`agent-space-rumi/skill/auto-project-run/script/archive_item.py` 只認 `items/todo-<slug>.md` 與 `items/todo-<slug>/item.md`，這批無法用它封存；當輪改用一次性 Python 腳本做同樣步驟（STATE 待辦列移到已完成、搬到 `archive/<prefix>-<原檔名>`、改寫連結），結果見 agent-workspace `39bdb565`。

```reverify
check: grep -c "close-check-rumi-item" ~/.claude/skills/auto-project-run/script/archive_item.py
still-true-if: equals 0
```

## 為什麼 agent 不能直接處理

`archive_item.py` 的函式依 SKILL「Provenance and limits」不得手改，要修 task 再經 `/local-item` 重新產生；同時要決定封存後的檔名規則（`<prefix>-close-check-rumi-item-...` 是否沿用），屬 auto-project-run 資產的設計與治理流程。

## 建議下一步

- 開 task 讓 `locate_item` 也接受 `items/<任意名稱>.md`（明確給完整檔名時），封存為 `archive/<prefix>-<原檔名>`；經 `/local-item` 重新產生，`tests/archive_item_test.py` 補一個非 `todo-` 前綴案例。
- 關聯：wiki inbox `session-20261028-234527-auto-project-run-r8-r9-pitfalls.md`。
