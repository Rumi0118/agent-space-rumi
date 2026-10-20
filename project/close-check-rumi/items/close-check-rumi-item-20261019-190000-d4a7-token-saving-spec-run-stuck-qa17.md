# token-saving SPEC 整合 run 在 qa-17 卡住，已結束且未宣告 DONE

## 現象
2026-10-19 `/project-run` 處理 `asset-maintain/token-saving/items/todo-consolidate-spec-single-file/item.md`：第 1 輪最終檢查 7 題「否」，返工後第 2 輪 4 題「否」（qa-15.17、15.18、qa-17、qa-19）。qa-19、qa-15.18 已處理（Contract 修訂、f9fc1c4 發布證據）；qa-17 無法由該 run 解決：execute-item 的 coverage-pass 把整個資產 README 規則都變成必過檢查，107 項只 95 項 GREEN，沒有 COMPLETE 紀錄。交接紀錄已寫入該 item 的 Session Log，STATE 列維持待辦。
重驗方式：`grep -c COMPLETE ~/.claude/executions/_audit.log` 搜 `20261019-token-saving` 無行，且 NAS 上 `asset-maintain/project-running-maintain/items/todo-project-run-no-defined-outcome-when-cannot-complete.md` 仍為待辦；該 PRM item 已定義「做不到」結局並重跑出 COMPLETE，即現象不成立。

## 為什麼 agent 不能直接處理
補 COMPLETE 要嘛修 8 個範圍外既有缺陷（違反 Contract 範圍），要嘛放行「否」（規則禁止）；使用者已裁示不豁免。根因是 project-run／execute-item 機制缺口，屬 `project-running-maintain` 的治理資產改動，需走 asset-set 流程。

## 建議下一步
- 在 `project-running-maintain` 處理 `todo-project-run-no-defined-outcome-when-cannot-complete.md`（定義「做不到」結局、限縮 coverage-pass 範圍）。
- 完成後重跑 token-saving 該 item 的返工 branch 至 COMPLETE，再跑 `/gate-qa`，PASS 後收尾。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```
