# ollama-runner-directive 項目收尾留下的 TS 既有缺口與 Mac worker 實機跑未完成

## 現象
- 2026-10-25 完成 `todo-ollama-runner-directive-inside-file-block`（已發布、QA 通過、wiki-save 完成）後，token-saving-check 仍為 TS FAIL，原因皆為本 item 之前就存在、非本 item 擁有：ts-3、ts-4、ts-5、ts-7、ts-8、ts-10，以及 `todo-ts1-mismatch-fix` 的漂移。其中 ts-7 與 ts-5(b) 部分是空 stub 造成的假象。
- Mac worker 實機位元組複製（byte-copy）驗證未取得：當時本地佇列有積壓，新 task 跑不起來（測試 task 已取消）。

```reverify
manual: needs token-saving-check run and queue state; no mechanical single check
```

## 為什麼 agent 不能直接處理
- 這些缺口屬 token-saving 專案其他 item 的範圍，改動要走治理流程（gate、asset-set）；Mac worker 實機驗證需要佇列清空與 Mac 在線，不是 agent 能強制的。

## 建議下一步
- 由 token-saving 專案依 ts-n 逐項開 item 處理，最後重跑 `/token-saving-check` 到 TS PASS。
- 佇列清空後重做 Mac worker 位元組複製實機跑，結果寫回原 item 的 Session Log。
