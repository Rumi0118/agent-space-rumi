# reverify.py 對 10 筆既有待辦回報 ERROR（8 筆 git exit 128、2 筆 exit 2），無法機械重驗

## 現象
- 2026-10-24 /close-check-rumi 步驟 5 跑 `reverify.py project/close-check-rumi/items`。
  - 沒有 RESOLVED。
  - 10 筆 ERROR，依規則全部保留：
    - exit 2：e7c3、e7a4。
    - exit 128（git 類檢查）：b1d7、5481、e2b8、3c8e、8e5b、3f9a、4d6c、b7d4。
- exit 128 推測是 check 指令在本地跑 git，對著不存在的路徑或本地 clone，而不是 NAS 端。
- 這 10 筆每輪都會是 ERROR，等於永遠不會被自動封存。

```reverify
manual: 在 agent-space-rumi clone 根目錄跑 python -B ~/.claude/skills/close-check-rumi-scan/script/reverify.py project/close-check-rumi/items，看上列 10 筆是否仍為 ERROR
```

## 為什麼 agent 不能直接處理
- 要改的是這 10 筆 item 各自的 reverify block。
- 改之前得先判斷原本的 check 想驗什麼、要不要改成 `nas` 前綴或改路徑，等於重寫每筆的重驗語意。
- 收尾流程只允許讀 reverify 結果表，不允許逐筆改舊 item。

## 建議下一步
- 另開一輪處理，可用 `/local-item` 交本地 AI。逐筆讀這 10 筆的 block：
  - git 類改成在 NAS 端執行（`nas git -C /home/jenkins/<repo> ...`）；
  - exit 2 的查出參數錯在哪裡。
- 改完跑 `check_block.py` 與 `reverify.py`，確認不再是 ERROR。

## 2026-10-25 /auto-project-run 合併

以下 item 併入本項，已封存為 merged-；本項處理時一併涵蓋：

- [merged-close-check-rumi-item-20261022-155200-55cd-reverify-7-items-machine-specific-paths-unjudgeable.md](../archive/merged-close-check-rumi-item-20261022-155200-55cd-reverify-7-items-machine-specific-paths-unjudgeable.md)：reverify 對 7 個 item 的機器專屬路徑無法判定（同屬 reverify 對錯誤列的處理缺口）

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261024-014728-bd06-reverify-error-rows-git-exit128.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-bd06 | delegate/ccr-cls-bd06/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-bd06` 已上本地佇列，回收前不要自行製作。
