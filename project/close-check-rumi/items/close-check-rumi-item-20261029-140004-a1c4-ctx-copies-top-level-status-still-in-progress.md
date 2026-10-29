# gate 用的 ctx 副本頂層狀態仍為 IN_PROGRESS

## 現象

gate-qa 取得的本機 ctx 副本其頂層 status 欄仍是 IN_PROGRESS，與實際 run 已 PASS 不一致。

來源：2026-10-29 run memory-consolidate-and-merge-project（7c3e）gate-qa 第 5 輪 note。

```reverify
manual: needs human judgment
```

## 建議下一步

確認 ctx 副本是否應在收尾時更新狀態，或明定其只代表開跑時快照。
