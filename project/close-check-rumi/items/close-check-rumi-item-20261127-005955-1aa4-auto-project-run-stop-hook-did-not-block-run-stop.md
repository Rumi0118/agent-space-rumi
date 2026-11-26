# /auto-project-run --run 在 RUNNABLE-COUNT 非 0 時停下，Stop hook 沒有擋住，原因未查證

## 現象

2026-11-26 到 27 的 session 中，`/auto-project-run /home/jenkins/agent-workspace/asset-maintain/token-saving --run` 在 `list_runnable.py` 最後印出的 `RUNNABLE-COUNT` 不是 0 時結束了回合。使用者問「為什麼還是停下來了／他是依照哪條規則停下來的」，當時只能指出照 `hook-stop-auto-run-guard.ps1` 的規格應該要擋，但沒有查證實際原因。可能的原因包括：hook 沒觸發、transcript 中最後一個 human prompt 不是帶 `--run` 的 `/auto-project-run`（中間有「Try again」等人類輸入會解除）、或 hook 判讀失敗。本輪沒有讀 hook log 或 transcript 來確認。

```reverify
manual: needs human judgment
```

## 為什麼 agent 不能直接處理

查原因要回讀當時的 session transcript 並重放 Stop hook，屬於 auto-project-run 資產的除錯工作，而這次是在 `/close-check-rumi` 收尾流程中，使用者關窗後不會回覆，不能在這裡改 hook。另外，「Try again」這類人類輸入依 SKILL 設計本來就會解除 guard，所以這是不是 bug 需要判斷。

## 建議下一步

1. 用 `skill/auto-project-run/tests/self/self-test-run-mode-stop-guard.ps1` 的作法，把 2026-11-26 那個 session 的 transcript（`~/.claude/projects/C--ClaudeCode/b3028a76-f349-4adc-a4f3-04f8644169e3.jsonl`）餵給 `hook-stop-auto-run-guard.ps1`，看它輸出 block 或空白。
2. 若是「Try again」解除 guard 才停，屬預期行為，把這點補進 auto-project-run 的 README 說明後關閉本 item。
3. 若 hook 應擋未擋，走 /asset-set + /execute-division 修 hook，附回歸測試。
