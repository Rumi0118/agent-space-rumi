# r16（round-20261020c）留給使用者的裁示項：B 類判定標準、test_0027 SRTP、DC400 ONVIF 400 等未歸因失敗

## 現象

round-20261020c（prompt 2026-10-20-r16）已完成並發布到 agent-workspace（`synocam/synocam-web-ui-autotest/runtime/round-20261020c/REPORT.md`）。以下項目 agent 無權或無法定案，只記錄在 REPORT：
1. RESULT-CHECK 項 6 的 B 類判定點：唯一來源 `items/todo-b-class-criteria-review.md` 為 26 點／15 列，但本輪 P8 子代理判得 48 點，兩套標準不一致，需使用者定採哪套。
2. `test_0027` 的 SRTP 與工作副本 J/C 衝突，需使用者決定以哪邊為準。
3. 未歸因失敗（只有現象，原因未確認、未修）：DC400 0044 與 SVS 0007 的 ONVIF 加入回 400（DS 授權有空位）、DC400 0057 後 login Connection refused、DC400 SVS 0005 allow list 未還原、DC400 core-civetweb-worker 與 FC600 core-nvtd（0058 FAIL）、FC600 SVS 0001/0008 與 BC500 SVS 0008 連線錯誤、BC800Z 0021/0023/0062–0064。
4. python-synocamlib 工作樹的未提交變更（base.py +60 s 等待、network.py retry 18→40、maintenance.py reset timeout 等）使 CI 實際吃含變更的 lib，需使用者決定 commit 或還原（AI 不得 commit lib）。
5. 測試 repo 本地 commit `2cea268`、`c3d7b1d`、`4b6bc27`、`1be31a0` 未 push（見 [[synocam-autotest-test-repo-local-commits-not-pushed]]）。

```reverify
manual: 讀 agent-workspace 的 synocam-web-ui-autotest 最新 round REPORT.md，若已有使用者對 B 類標準與 test_0027 的裁示記錄，即已處理
```

## 為什麼 agent 不能直接處理

標準取捨與 J/C 衝突屬使用者價值裁示；lib 的 commit 公司規定禁止 AI 代做；未歸因失敗依硬規則「原因未確認前不修，先加 log」，需再有重現與 DIAG 證據才能動手。

## 建議下一步

1. 使用者先裁示 B 類標準與 test_0027。
2. 使用者處理 lib 未提交變更與 push。
3. 之後輪次針對未歸因失敗補 log、取得證據再修，優先 DC400 ONVIF 400 與 FC600 連線類。
