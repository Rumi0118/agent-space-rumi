# self-tests item：第 3 輪 /gate-qa 未跑完，證據檔已補傳到 item 資料夾，仍待分組重跑

## 現象
1. `agent-workspace/asset-maintain/project-running-maintain/items/todo-self-tests-not-run-fail-closed-anywhere/` 這一項（機制：tests/self 一定實跑、錯誤算紅、自測唯讀）在 2026-10-21 的 /project-run 中走到第 3 輪 /gate-qa：派一個全新 agent 一次答完整輪，長時間沒回報，使用者判斷跑不完，已中止，沒有答案行也沒有 verdict。第 2 輪結果只剩 qa-15.10 為 no，已補逐檔複查。
2. 收尾時已把本機證據檔傳到該 item 的 `execution/`（檔名 `evidence-<原名>`，共 8 個：三份 runner 逐支輸出、check-references 第 2 輪 331 行輸出、逐檔複查表、gate-maintain 輸出、check-references 複本腳本、11 條路徑清單），commit 03fa033a；item 的 Session Log 已記位置與做法。第 1 輪重播證據（本機 `C:\ClaudeCode\work\replay` 約 14MB）未上傳，內容已摘要在 item。
3. agent-framework 的改動（execute-item v0.9.0、project-run v3.2.0、commands/asset-set.md 步驟 9，commit 21e89d1）已發布且三層一致；兩個範圍外 todo 已開在 project-running-maintain（asset-set 文件仍寫不存在的 execute-check；既有資產 tests/self 含網路字眼可能變紅）。

## 為什麼 agent 不能直接處理
本次 close 流程不應在收尾時再重派整輪 /gate-qa 與可能的 branch 重做；且第 3 輪是否改用分組平行作答，屬 /project-run 內的 §16 流程，需由接手的 project-run session 執行。

## 建議下一步
接手的 session 讀 item 的 Session Log 最後兩筆，把 /gate-qa 的 Q15 依 Contract 條款分 2-3 組、Q16-Q20 一組，各派一個全新 agent 平行作答（只答被分到的題號，讀 item 與 `execution/evidence-*` 已有的輸出，不重跑整套自測），合併答案行；全 yes 才收尾（一致性腳本前後各跑、STATE 列移完成、todo→done 改名並封存）。相關既有項目：[[close-check-rumi-item-20261021-105600-f2b3-self-tests-item-gate-qa-fail-missing-runner-outputs]]（其缺的 runner 逐支輸出現已在 item 資料夾）。

```reverify
check: nas ls /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-self-tests-not-run-fail-closed-anywhere
still-true-if: nonempty
manual: confirm item.md holds a later /gate-qa round with verdict PASS
```
