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

因為 project-run 可能會 loop，先不用 project-run 執行
用 /asset-set + /execute-division 處理 /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-reverify-py-tilde-and-start-failure.md
改動對象是 agent-space-rumi 的 skill/close-check-rumi-scan/script/reverify.py（治理資產，不直接改）：
- 檢查沒跑成時（路徑在本機不存在、含未展開的 ~、指令啟動失敗、逾時）不得判 RESOLVED，改回 ERROR 或 MANUAL
- grep 沒有符合這類正常的非零結束仍要能正確判定
- 補測試：存在的路徑、不存在的路徑、~ 路徑、grep 無符合
- 修完對 /home/jenkins/agent-space-rumi/project/close-check-rumi/items 重跑，和修改前的結果比對，不得新增 RESOLVED；數字記進 item 的 Session Log
- 可機械驗收的部分（產生測試、跑腳本取回結果）交給本地／免費 AI（/project-run-local 或 local-ai-delegate）；判斷與最終驗收由 Claude 做

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
------------------

因為 project-run 可能會 loop，先不用 project-run 執行
用 /asset-set + /execute-division 處理 /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-convert-new-close-check-rumi-items-reverify.md
先讀該 item 的 2026-10-21「並行選題」補記，遵守並行邊界：
- 改動點只在 agent-space-rumi（skill/close-check-rumi-scan/、commands/close-check-rumi.md、project/close-check-rumi/items）；不碰 agent-framework（另一個 session 正在做 token-saving SPEC 合規檢查 command）
- token-saving 裡只寫本 item 與 STATE.md 的本項那一列；發布用 -Paths 只列自己的路徑
- 機制：close-check-rumi 新增 item 缺 reverify block 時要被機械檢查擋下或報出，並附測試
- 轉換腳本收進 close-check-rumi-scan 的 script 目錄；舊的 c01/c02 腳本找不到就依 archive/done-close-check-rumi-reverify-local-ai-convert.md Session Log「機制改版」重建：腳本抽指令、模型只答 still-true-if 方向、腳本組 block。不要用「模型產出整段 block」的做法
- r15、sgb contract 兩項補上 block（追加，不改原文）；reverify.py（v0.2.0）重跑後 NO-BLOCK 只剩原本就沒有重驗方式者，數字記進 Session Log
- 腳本撰寫、轉換這類可機械驗收的工作交給本地／免費 AI（/project-run-local 或 local-ai-delegate）；判斷與最終驗收由 Claude 做

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
------------------

處理 token-saving 的 todo-reverify-remote-ssh-checks：在 reverify.py 加遠端唯讀白名單與用 synology-git-backend 唯讀 action 當 check 類型之間，選最簡單、唯讀、可機械驗收的一個，把理由寫進 item Contract；用 /asset-set + /execute-division 改 close-check-rumi-scan（reverify.py、格式文件、轉換腳本）並補測試；對既有待辦重新轉換 reverify block，再重跑 reverify.py，比較轉換前後 manual 的數量；RESOLVED 的項目一律回頭讀原文確認。我們要處理機制而不是直接處理問題；不減少該驗證的前提下簡單化。
