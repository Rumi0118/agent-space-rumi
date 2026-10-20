# synocam r15 已發布、需使用者裁示的口徑與 agent-workspace 他人 WIP 仍略過

## 現象
1. synocam-web-ui-autotest r15（PROMPT 2026-10-20-r15，REPORT 路徑 `agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261020b/REPORT.md`）已完成：run38 四台跑完、N 欄與 run38 逐格一致、成果檢查第 1～8 項已重判、Push 計畫已列。本輪收尾已將 `runtime/round-20261020b/` 與 `runtime/ENV.md`（DS 改為 10.17.53.13、舊 IP 標過時）以 NAS 端原生 `git commit --only` 發布到 agent-workspace（commit 3bb38d35）。
2. 需使用者日後裁示的口徑（詳見 REPORT §5）：(a) N 欄 `ERROR` 狀態字 RESULT-CHECK 未規定；(b) 項 5 K 整步標「本測項不做」從嚴判 FAIL（row 108、112、113、114、117）；(c) 項 4 J 比 C 多出的還原步驟（row 78）；(d) 項 6 B 類 27 列／44 點與 todo 檔 26 點的切分口徑；(e) 項 4 row 6 維持 todo 等裁示。
3. 測項 repo（DS725+ `/home/jenkins/SynoCam/source/synocam-web-ui-autotest`）dev 領先 origin/dev 18 個 commit（HEAD 82a6f99），未 push；push 計畫為先反向 revert 8 個 diag commit 再推 10 個功能 commit，需使用者同意與自行提交（AI 不 commit／push 該 repo）。python-synocamlib 的 `system.py` 改動（max_wait 900＋poll log）只在 working tree、未 commit（使用者已說明 CI 本地跑不需 commit）。
4. agent-workspace NAS 工作樹本輪仍略過、未碰的內容（歸屬不明，且 `round-20261020c` 有另一 session 的 run39 正在跑）：`M …/round-20261017c/watchdog.log`、`M …/round-20261018/watchdog.log`、`?? …/round-20261018c/__pycache__/`、`?? …/round-20261019/{__pycache__,ci.pid,watchdog.log}`、`?? …/round-20261019b/rc/`、`?? …/round-20261019c/{ci.pid,synoci_run36.log,watchdog.log}`、`?? …/round-20261020c/`（共 11 項）。
5. 其他未歸因現象（只記錄，未修）：FC600 在 0012 後 web 服務連續無回應（`round-20261020b/items/todo-fc600-web-service-unresponsive-after-test0012.md`）；0044／0045 的 403 與 DS 授權額度（key_used=2）相關為推測；DC400 加入 SVS wizard 回 412。
6. `runtime/ENV.md` 舊 IP 列的備註內仍原文保留舊密碼 `Syno1234`，已隨 commit 發布；是否要從備註移除需使用者決定。

```reverify
manual: 口徑裁示與 push 計畫需使用者決定；agent-workspace 工作樹狀態須 ssh 查（白名單無 ssh）
```

## 為什麼 agent 不能直接處理
口徑與 row 6 屬使用者裁示；測項 repo 的 commit／push 依公司規定禁止 AI 執行；他人 WIP 與正在執行的 run39 不可碰；ENV.md 的備註內容涉及是否保留既有紀錄，屬取捨。

## 建議下一步
1. 使用者讀 REPORT §5 對五項口徑逐項裁示，下一輪（r16）才能補斷言與改 K／L。
2. 使用者審 `rc/push-plan.md` 後自行在 DS725+ 提交；先在拋棄式 clone 演練 revert 與備案 cherry-pick。
3. run39 結束後再逐檔確認 agent-workspace 其餘 11 項歸屬，決定提交或清除。
4. 決定 ENV.md 舊列是否移除舊密碼。
