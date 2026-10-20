# project-run-local 的 lint 對 task.md 內「/tmp」字樣誤判，且 check.sh 的 py_compile 會在 input/out 旁寫 __pycache__

## 現象
1. 2026-10-20 第二次真實試跑（token-window.py 轉 ASCII）：`prl.sh lint` 因 task.md 出現「Never write to /tmp」被判違規（該字樣是禁止句，不是寫入指示），需改寫為「Write only under out/ and result.md」才通過。
2. check.sh 的 C2 以 `python -m py_compile` 驗證，會在被驗檔案旁產生 `__pycache__`，污染 deliver 目錄。
3. 呼叫端 python3 與 python 版本不同（Git Bash 與 Windows），check.sh 需自己兩種名稱都試。
4. 已記錄於 agent-workspace `asset-maintain/token-saving/items/todo-project-run-local-command.md` 的「second real trial」段，但尚未有人改 prl.sh。
5. 重驗方式：`grep -n "/tmp" <project-run-local>/script/prl.sh`（lint 規則仍以字面比對 /tmp 即現象仍成立）；其餘兩點無法機械重驗。

## 為什麼 agent 不能直接處理
prl.sh 屬 governed asset（SKILL 與其腳本），改動須走 /asset-set + /execute-division，且「禁止句是否算違規」是 lint 規則的設計取捨。

## 建議下一步
- lint 改為只檢查「指示寫入 /tmp 的肯定句」，或明定禁止句的固定寫法白名單。
- check.sh 範本改 `python -B` 或設 `PYTHONDONTWRITEBYTECODE=1`，並內建 python3/python 自動選用。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```
