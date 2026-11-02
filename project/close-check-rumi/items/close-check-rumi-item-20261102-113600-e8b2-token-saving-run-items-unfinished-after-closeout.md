# token-saving 的兩個 run 模式 item 在收尾時未完成（offline-selftest 超過 120 秒、queue CR 比對的後續）

## 現象

2026-11-02 `/auto-project-run asset-maintain/token-saving --run` 被 `/close-check-rumi` 中止，迴圈不會自動接續。未完成的部分：

- `items/todo-delegate-offline-selftest-exceeds-120s.md`（上游 `57183df`，段落「2026-11-02 run 模式進度」）：`delegate.sh` 的 `fm`／`dflt` 改 bash 內建只完成一半（第一次完整跑 129 ok、2 failed，修正後的完整重跑沒有看到結果）；python3 stub 修正、並行分組、`run-self-tests.ps1` 在 120 秒內的驗證、Contract、`/gate-qa` 都沒做。
- `items/todo-queue-item-key-trailing-cr-silently-unmatched-20261028.md`（上游 `de45f52a`）：實作在 agent-framework `26e42f2`（未發布，見 [[close-check-rumi-item-20261102-113500-c1d4-backup-branches-hold-unpublished-local-commits]]）；佇列上 B 欄帶 CR 的舊 `sp-awm-*-1029` 列要等部署後在連得到試算表的機器上 `queue.py purge`。
- `items/todo-local-project-run-self-tests-read-userprofile-all-red-20261029.md`：還缺 Contract 與 `/gate-qa`，並要刪掉沒有出處的「上限 12000 bytes」。

```reverify
manual: token-saving 專案 STATE.md 中上述三個 item 是否仍在待辦區（未被封存）
```

## 為什麼 agent 不能直接處理

收尾流程沒有人可回覆，且前兩項依賴未發布的 agent-framework commit；offline-selftest 的完整重跑單次約 6 分鐘以上，不在收尾時限內。

## 建議下一步

下一次 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/token-saving --run` 從各 item「還沒做」清單接續；先處理 agent-framework 的發布（見上一項待辦），再跑 offline-selftest 完整驗證。
