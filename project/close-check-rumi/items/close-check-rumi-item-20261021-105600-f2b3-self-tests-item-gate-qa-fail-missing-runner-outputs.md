# self-tests item 第 3 輪 /gate-qa 為 FAIL：item 資料夾缺 runner 逐支輸出，check-references 只涵蓋 11/31 個改動路徑

## 現象
1. 2026-10-20 對 `agent-workspace/asset-maintain/project-running-maintain/items/todo-self-tests-not-run-fail-closed-anywhere/item.md` 重跑第 3 輪總檢查（分組作答），verdict `GATE qa FAIL`，答「否」：qa-15.8、qa-15.9、qa-18（item 只記 `SELF-TESTS: run=… green=… red=…` 摘要行，`runner-*.txt` 逐支輸出不在 item 資料夾）；qa-15.10（check-references 只對 11 個路徑跑，改動共 31 個，且用 `@()` 包裝的複本執行）。答案行與 verdict 已逐字記進該 item，並在 `todo-gate-qa-round-can-not-finish.md` 追加現場驗收段。
2. 依使用者指示本輪不重做 branch、不呼叫 project-run，item 因此維持未 DONE。

## 為什麼 agent 不能直接處理
1. 指示明確要求 FAIL 時記錄後停下，由使用者決定下一步；補記輸出或重派 branch 屬重做 branch。
2. 缺的 `runner-*.txt` 原本放在原執行機器的暫存位置，是否還存在無法確認；重跑會是新證據而非原紀錄，是否接受需裁示。

## 建議下一步
- 決定走 project-run 的 §16 補做：只重做擁有缺口的 branch（把 runner 全文輸出與 check-references 對全部 31 個改動路徑的輸出寫進 item），再由新的 fresh reviewer 重跑整輪 /gate-qa。
- 機制面：todo-gate-qa-round-can-not-finish 的 ④「送檢前清點」要抓這類缺口（逐支輸出缺、check-references 沒涵蓋全部改動路徑）。

```reverify
check: nas ls /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-self-tests-not-run-fail-closed-anywhere
still-true-if: not-contains runner-
manual: confirm item.md now holds full runner outputs and a later /gate-qa round is PASS
```
