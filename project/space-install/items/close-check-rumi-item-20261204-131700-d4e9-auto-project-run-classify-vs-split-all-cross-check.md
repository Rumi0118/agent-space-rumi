# auto-project-run：補回 split-all 判定與 list_runnable.classify() 的交叉比對自測（原放在 agent-framework，已移出）

**狀態**：待辦
**記錄日期**：2026-12-04
**來源**：/close-check-rumi 收尾；2026-12-04 agent-framework commit `f103777`（Remove personal /auto-project-run references from framework tests）

## 歸屬

`/auto-project-run` 與 `list_runnable.py` 屬個人使用，歸 agent-space-rumi 的 space-install（使用者 2026-10-28 裁示，見 space-install/USER-PROMPT.md）。

## 現象

agent-framework 的 `skills/local-queue/tests/split_all_ruling_test.py` 原本帶一段交叉比對：同一批文字（「`- [x]` 條目」或「沒有該標題」的 item 文字）除了由 split-all 判定，也交給 agent-space-rumi 的 `skill/auto-project-run/script/list_runnable.py` 的 `classify()` 判定，兩邊結果必須一致。框架檔不該依賴個人 skill，該段已於 `f103777` 移除（`git -C ~/.claude/agent-framework show f103777` 可見原碼）。移除後，個人這一側沒有任何自測檢查 `classify()` 與 split-all 的判定一致；`skill/auto-project-run/tests/command_refs_test.py` 只確認文字出現 `split-all`。

## 為什麼 agent 不能直接處理

收尾流程沒有人可確認 split-all 規則是否仍以 local-queue SKILL 現行文字為準，且 `list_runnable.py` 修改屬個人 skill 維護，不在收尾範圍；已落地為待辦，由 space-install 下一輪處理。

## 建議下一步

1. 讀 `git show f103777 -- skills/local-queue/tests/split_all_ruling_test.py` 取出原交叉比對的輸入文字與預期結果。
2. 在 `skill/auto-project-run/tests/` 新增自測：對同一批文字，呼叫 `list_runnable.classify()`，並與 split-all 的規則（以 local-queue SKILL 現行文字為準）比對，不一致則 FAIL。
3. 跑 `skill/auto-project-run/tests` 全部到綠，發布 agent-space-rumi。
4. 完成後，將 [[todo-baseline-red-local-queue-readme-auto-project-run-20261204]] 的第 3 步驗證結果（`self-test-framework-no-personal-command` 轉綠）一併確認，再把該 item 標為已完成。
