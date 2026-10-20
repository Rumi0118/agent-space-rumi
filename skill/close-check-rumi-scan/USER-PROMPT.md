# USER-PROMPT

append-only 使用者原話紀錄。

---

## 2026-10-20

/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-close-check-rumi-reverify-script.md
處理這一項：把已產出並通過驗收的 reverify 腳本（/home/jenkins/agent-workspace/asset-maintain/token-saving/delegate/20261020-reverify-assembled/out/reverify.py，原 check.sh 已 PASS）落地到 agent-space-rumi：skill 外殼、manifest、close-check-rumi 步驟 5 改呼叫腳本；用真實 close-check-rumi 待辦試跑一次，量 Claude 端用量，結果寫回 item
核心運作文件：/home/jenkins/agent-workspace/asset-maintain/token-saving/SPEC.md，item 舊描述與它衝突時以它為準（item 的 State Tracker 寫 BLOCKED 已過時，見文末 2026-10-20 補記）
選這項的原因：腳本已完成並驗收，只差落地與試跑；完成後解鎖 todo-close-check-rumi-reverify-local-ai-convert
治理檔改動走 /asset-set 定案後交 /execute-division 執行
因為 project-run 可能會 loop，先不用 project-run 執行

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
------------------
