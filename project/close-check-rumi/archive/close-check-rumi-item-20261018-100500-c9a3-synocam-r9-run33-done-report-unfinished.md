# synocam round-20261018b（PROMPT r9）：run33 已跑完，但歸因／bug 草稿／成果檢查／REPORT 尚未做；C12/C13 在 DS 本地 commit 未 push

## 現象

- 本 session 依 PROMPT 版本 `2026-10-18-r9` 做到 §3 啟動並跑完 run33，之後使用者呼叫 `/close-check-rumi` 收尾，後續步驟沒做。輸出目錄 `agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261018b/`（已 publish，agent-workspace commit `10b4dcc4`）目前只有：C12.diff、C13.diff、PREFLIGHT.txt（PASS、exit 0）、launch.sh、watchdog.sh／watchdog.log、synoci_run33.log、httpd_residual.txt；`bugs/` 是空目錄（git 不追蹤）。**沒有 REPORT.md**。
- 測試碼在 DS `/home/jenkins/SynoCam/source/synocam-web-ui-autotest`（dev）有兩個本地 commit、未 push（硬規則禁止 push）：C12 `e33b833` `test(0058): stop temp httpd after core retrieval; robust core name parsing`、C13 `4a1faa9` `test: B1-A assertions rows 6/12/49`。C12 驗證：py_compile 通過、`git diff cafeac1 | grep -E '^-.*assert'` 無輸出。
- run33：2026-10-18 03:29:52 啟動，04:39:52 watchdog 自行結束；log 目錄 `/home/jenkins/SynoCam/CIENVS/logs/synocam-web-ui-autotest/basic_20261018-0329/`，四台都有「End to handle test result」（BC500、BC800Z、DC400、FC600）。**結果內容本 session 一行都還沒讀**。
- `httpd_residual.txt` 結論是「無法判定」：用 DS 對 `synocam_conf.py` 內 4 個 `"ip"`（10.17.158.235／.241、10.17.51.105／.106）做 `curl -m5 :18081`，前兩個 timeout、後兩個 No route to host，不是預期的 connection refused。這 4 個 IP 很可能不是本輪四台攝影機（攝影機 IP 與 MAC／機型對應沒查到），所以不能說 httpd 已清掉，也不能說沒清掉。
- row 49 的「刪除後」斷言沒做：需要新增 PUT 步驟（測項本身只做增加），依 PROMPT §2 停下，列為待使用者決定。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "ls /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261018b/REPORT.md"` 不存在即仍成立；`cd /home/jenkins/SynoCam/source/synocam-web-ui-autotest && git log --oneline -3` 看到 4a1faa9／e33b833 且 `git status -sb` 顯示 ahead 即本地 commit 仍未 push。

## 為什麼 agent 不能直接處理

- 使用者在 run33 結束後以 `/close-check-rumi` 收尾、不會回覆，本 session 不續做 §3 記錄之後的工作。
- 「是否 push C12/C13」「row 49 刪除後是否新增測試步驟」「httpd 殘留要對哪些 IP 驗證」都需要使用者決定；硬規則禁止 AI push、禁止修改 lib 或放寬斷言。

## 建議下一步

1. 先確認四台攝影機真實 IP（從 `basic_20261018-0329/*.log` 或 test_ds.json／conf 的 MAC 對應），再補做 `httpd_residual.txt`（DS 唯讀 `curl -m5 http://<cam_ip>:18081/`，預期 connection refused）；CI 已結束，不再受「CI 期間不得連攝影機」限制。
2. 讀 `basic_20261018-0329/` 四台 log，依 PROMPT r9 §3 記錄：C12 每台取回結果（檔名、md5 是否一致、httpd pid 是否 GONE）、C13 新斷言（row 6/12/49）在四台的 PASS／FAIL／沒跑到、G6 第 5 次樣本。row 6 斷言假設 reset 後登入回 423，若某機型 FAIL 歸入「新斷言抓到的問題」，不得放寬。
3. 做 §4（修正規則：候選測項結束時間 ≤ 失敗測項開始時間且 60 秒內；run30～33 歸因表；例外分群；run31～33 穩定度表）、§5（`bugs/FC600-nvtd.md`、`bugs/DC400-civetweb-worker.md`，只寫檔不送出）、§6（rc_check12.py＋fresh subagent 檢查 rows 6、12、49、8、50、51、56＋SCOREBOARD）、§7（REPORT.md，第一行 `2026-10-18-r9`，用 synology-git-backend publish）。工作基準：`runtime/round-20261018/b1/B1-classify-r8.md`；工具檔在 `runtime/round-20261018/`（parse_run32.py、attrib.py、core_dump.py、g6.py、reb.py）。
4. §0 結論要寫進報告：pid 7224、12597（兩支舊 `watchdog.sh`）截至 2026-10-18 09:50 仍存活，依規則不 publish `round-20261017c/watchdog.log`、`round-20261018/watchdog.log`，也不 kill。

## 重驗補註（2026-10-18 close-check 步驟 5，r9b 後）

- 現象已部分不成立：run33 歸因／bug 草稿／成果檢查／REPORT 已由 r9b 完成並發布（見 [[close-check-rumi-item-20261018-113500-e8b4-synocam-r9b-report-published-decisions-and-watchdogs]]）；`httpd_residual` 已用真實 IP 重跑（四台 000／rc 7）；C12/C13 已在 `origin/dev`。
- 仍成立：row 49 刪除後斷言需新增 PUT 步驟的決定、其餘價值裁示，已併入 e8b4 的 REPORT §6。因含價值裁示，本 item 保留不封存。
