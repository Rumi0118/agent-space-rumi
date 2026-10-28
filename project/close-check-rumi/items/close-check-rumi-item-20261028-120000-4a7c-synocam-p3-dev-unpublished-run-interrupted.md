# synocam-web-ui-autotest 第 3 階段 project-run 中斷：NAS 測試 repo dev 的 42 個 commit 未推上游、svs 0005 修法尚未經 CI 驗證

## 現象
- 2026-10-28 `/project-run` 處理 `synocam/synocam-web-ui-autotest/runtime/items/todo-phase3-fix-failing.md` 時被 `/close-check-rumi` 打斷，item 未 closeout（rename todo→done、封存都還沒做）。
- NAS `/home/jenkins/SynoCam/source/synocam-web-ui-autotest` 的 `dev` 分支 HEAD 為 `bd34eb7`，領先 `origin/dev` 42 個 commit，未推上游；本 session 的 `8a7c0e6`、`ad63133`、`bd34eb7` 都在其中。
- `bd34eb7` 改 `SynoTest/subsuite/test_camera_svs.py` 的 svs 0005 `finally` 區塊（比對時排除裝置自動補回的 runner 來源 IP，斷言本身未放寬），只做過 `py_compile`，尚未跑 CI；`[diag 0061]` 診斷也還沒有 CI 輸出。
- `8a7c0e6` 內的 `_wait_api_ready` 是已宣告的 workaround（非根因修復）；函式庫 `wait_bootup` 只檢查 TCP 443、不檢查 API 就緒，這個缺口要寫進該 item 的 `## Handoff for user commit`，尚未寫。
- 尚未完成的契約項目：Disposition 表、`## CI results`、diff／通用性掃描、13 個相關 item 對照、test_0001 SSLEOF 章節、工作表修復（RESULT-CHECK 第 4～8 項）、dev 併回 master、fresh subagent 重判、REPORT.md、`/gate-qa`、closeout。
- 其他：FC600 test_0058 出現 nvtd core dump（產品問題，已對應既有 runtime item）；DC400 test_0038／0039 沒有對應的既有 item，需新開。

```reverify
manual: 需對 NAS 測試 repo 的 git 狀態與 CI 結果做判讀，且該 repo 非 items 目錄內檔案，無法以白名單唯讀指令重驗
```

## 為什麼 agent 不能直接處理
- 本次 session 被收尾流程打斷，context 已用盡；CI 驗證需要在 DS725+ 上以 `tools/launch_ci.sh` 起一輪（約數小時，D015 規定不得手動觸發 Jenkins），不能在收尾步驟裡完成。
- 把 dev 推上游與併回 master 要等 CI 驗證通過（契約驗收條件）才能做；未驗證不得推。
- 公司規定 AI 不得 commit python-synocamlib／python-synowebapi／python-synodeploy，lib 的就緒檢查缺口只能寫成交接給使用者自行提交。

## 建議下一步
1. 新 session 再跑一次 `/project-run`，指向同一個 item；先讀 item 的 State Tracker 與 `runtime/round-20261027a/`，從「用 `tools/launch_ci.sh` 起新一輪 CI」接續。
2. 該輪 CI 4 機（BC500／FC600／BC800Z／DC400）全部跑完後，核對 svs 0005 與 `[diag 0061]`；其餘依契約逐項完成，最後才做 dev→master 併回與 closeout。
3. DC400 test_0038／0039 另開 runtime item；lib 就緒缺口與 `_wait_api_ready` workaround 寫進 `## Handoff for user commit`。
