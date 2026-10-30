# auto-project-run 的 archive_item.py 不能封存非 `todo-` 前綴的 item（如 close-check-rumi-item-*）

## 現象

2026-10-28 第 8 輪 /auto-project-run（token-saving）要封存 7 個 `items/close-check-rumi-item-<時間>-<hash>-<slug>.md`（2026-10-25 由 close-check-rumi 移入，檔名沒有 `todo-` 前綴）。`agent-space-rumi/skill/auto-project-run/script/archive_item.py` 只認 `items/todo-<slug>.md` 與 `items/todo-<slug>/item.md`，這批無法用它封存；當輪改用一次性 Python 腳本做同樣步驟（STATE 待辦列移到已完成、搬到 `archive/<prefix>-<原檔名>`、改寫連結），結果見 agent-workspace `39bdb565`。

```reverify
check: grep -c "close-check-rumi-item" ~/.claude/skills/auto-project-run/script/archive_item.py
still-true-if: equals 0
```

## 為什麼 agent 不能直接處理

`archive_item.py` 要決定封存後的檔名規則（`<prefix>-close-check-rumi-item-...` 是否沿用），屬 auto-project-run 資產的設計與治理流程。

## 建議下一步

- 開 task 讓 `locate_item` 也接受 `items/<任意名稱>.md`（明確給完整檔名時），封存為 `archive/<prefix>-<原檔名>`；`tests/archive_item_test.py` 補一個非 `todo-` 前綴案例。
- 關聯：wiki inbox `session-20261028-234527-auto-project-run-r8-r9-pitfalls.md`。

## 2026-10-29 /auto-project-run 負責範圍檢查：移出

- 原專案：`agent-space-rumi/project/synology-agent-script-maintain`
- 判定不在範圍的依據：本項要改 `skill/auto-project-run/script/archive_item.py`；`space-install/README.md`「範圍」末條（2026-10-28 使用者裁示納入）寫明 `commands/auto-project-run.md` 及 `skill/auto-project-run/` 由 space-install 負責；本專案 `TARGET.md` 三個 asset 不含它。
- 移往：`agent-space-rumi/project/space-install/items/`（檔名不變）。相關：space-install `todo-auto-project-run-archive-item-assumes-one-state-layout.md`。
- simply-check（2026-10-29，原樣）：items/todo-archive-item-non-todo-prefix-items-20261028.md simply-1 | no | evidence: items/todo-archive-item-non-todo-prefix-items-20261028.md:7-10 (reverify block), :14 ("不得手改…經 /local-item 重新產生"), :18 (new test case in tests/archive_item_test.py); Synology-git-backend-SPEC.md and README.md:7-22 never mention archive_item.py or auto-project-run; the item records no user ruling words | deviation: the "do not hand-edit, regenerate through /local-item" limit, the new non-todo test case and the reverify `equals 0` stop condition point only to auto-project-run's SKILL "Provenance and limits". That is not a section of the named SPEC or the user's ruling words, so none of them has a source here.（sources 為本專案文件；移到 space-install 後應以該專案與 auto-project-run SKILL 為出處重判）

## 2026-10-30 併入（asset-maintenance /auto-project-run review-3）

- 同一根因的另一個症狀：`skill/auto-project-run/script/list_runnable.py` 只收 `todo-`／`contract-`／`plan-`／`execute-`／`qa-` 前綴，asset-maintenance 從 close-check-rumi 移入、檔名仍是 `close-check-rumi-item-*` 的兩項（`items/close-check-rumi-item-20261008-165215-c4d1-synocam-skill-missing-version/item.md`、`items/close-check-rumi-item-20261023-100417-8be2-wiki-ingest-preexisting-lint-issues.md`）已有執行指示，卻不會出現在 RUNNABLE 或 SKIP 任何一行，run 模式永遠選不到，也沒有任何輸出提示。
- 來源：asset-maintenance 2026-10-30 review 時新開、未發布即撤回的 `todo-list-runnable-ignores-moved-in-item-names-20261030`（simply-check 判 no：方向 2 新增 `SKIP unknown-prefix` 輸出沒有出處，且與本項同根因）。
- 本項處理時一併決定：是讓 `locate_item`／`list_runnable.py` 認得任意檔名，還是在移入時改名成 `todo-`（`commands/auto-project-run.md` review-1 負責範圍檢查第 2 點目前寫「檔名不變」）。兩者擇一要使用者裁示，未裁示前不寫執行指示。
