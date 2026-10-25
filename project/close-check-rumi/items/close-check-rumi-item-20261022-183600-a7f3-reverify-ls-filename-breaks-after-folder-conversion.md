# 2026-10-22 收尾：reverify block 用 `ls` 比對 item 檔名，item 轉成資料夾後會誤判 RESOLVED

## 現象
`reverify.py` 對 d6e1 item 回 `RESOLVED`，但被檢查的 token-saving item `todo-state-items-consistency-folder-prefix-whitelist` 並未解決：同日 /auto-project-run 依 project-run §12 把 `todo-<slug>.md` 轉成資料夾 `todo-<slug>/item.md`，block 裡 `contains <slug>.md` 就不再命中。凡是 block 以 `ls items` 加檔名（含 `.md`）判斷 item 是否仍存在者，只要該 item 被轉成資料夾，同樣會誤判。已把 d6e1 自己的 block 改成不含 `.md` 的寫法；其他 item 的 block 未逐一掃描。

```reverify
manual: 需掃描所有 item 的 reverify block 是否含 `.md` 結尾的檔名比對，無機械化條件可表示
```

## 為什麼 agent 不能直接處理
修正方向（check_block.py 對「ls 加 .md 檔名」的寫法報警、或 reverify.py 對檔名自動容許資料夾形式）是改 close-check-rumi-scan 的規則與腳本，屬使用者要裁示的機制變更；逐一改寫其他 item 的 block 需分辨各 item 的現象方向，且部分 item 可能有併發 session 在寫。

## 建議下一步
1. 在 check_block.py 新增檢查：`nas ls` 的 `contains` 值以 `.md` 結尾時回 FAIL，提示改用不含副檔名的 slug。
2. 以同一規則掃現有 items，列出命中的 block，逐筆改寫。
3. 在 close-check-rumi-scan 的 SKILL 寫明 item 轉資料夾後的比對寫法。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261022-183600-a7f3-reverify-ls-filename-breaks-after-folder-conversion.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-a7f3 | delegate/ccr-cls-a7f3/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-a7f3` 已上本地佇列，回收前不要自行製作。
