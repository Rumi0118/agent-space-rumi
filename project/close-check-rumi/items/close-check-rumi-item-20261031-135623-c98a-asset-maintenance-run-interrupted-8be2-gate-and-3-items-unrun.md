# asset-maintenance 的 `/auto-project-run --run` 因配額 429 中斷：8be2 的 gate 與結案未做、另 3 項未跑

## 現象

2026-10-31 對 `/home/jenkins/agent-workspace/asset-maintain/asset-maintenance` 跑 `/auto-project-run --run`：

- c4d1（synocam skill 缺版本）：DONE，已封存為 `archive/done-close-check-rumi-item-20261008-165215-c4d1-synocam-skill-missing-version`，commit 44fc2d66。
- 8be2（wiki-ingest 既有 lint 問題）：Contract PASS、branch COMPLETE（agent-knowledge 30fd7a5、agent-workspace 52e43365、拆出 7 個 todo）；`check-gate-ready`、`/gate-qa`、結案**未做**。子 agent 兩次遇到 claude-sonnet-5-5（group snq）API 429 配額錯誤而中斷。狀態已寫在該 item 的「2026-10-31 中斷紀錄」，commit f796e060。
- 其餘可跑 item 未開始：`gate-qa-note-asset-set-cov-23-non-ascii`、`project-systematize-guidance-doc-state-ref-single-file`、`template-state-index-link-format`。
- run-8 的最終輸出沒有產出。

```reverify
manual: 需檢查 NAS asset-maintenance 的 8be2 item 是否仍在 items/（未封存為 done-），本機無該專案 clone
```

## 為什麼 agent 不能直接處理

配額 429 屬外部限制：重試只會再被擋，且收尾 session 不能長時間等待重置；8be2 的 gate-qa 需要沒參與的 fresh 子 agent，同樣吃同一配額。

## 建議下一步

配額恢復後重新執行 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/asset-maintenance --run`：它會接續 8be2（跑 check-gate-ready → /gate-qa → 結案），再依序處理上列 3 項。8be2 結案後其餘 todo（`items/todo-wiki-*-20261030.md` 共 7 項）才有可能被 review 排序。
