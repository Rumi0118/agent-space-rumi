# 2026-10-18 收尾：synocam round-20261017c 待使用者裁示事項、watchdog 殘留程序、他 session 的 round-20261018 WIP 被跳過

## 現象

1. **watchdog 殘留**：本 session（synocam-web-ui-autotest r7，round-20261017c）啟動的 `watchdog.sh` 背景 shell 沒有自己結束，仍每 10 分鐘附加一筆到 `agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261017c/watchdog.log`；run31 結束後會持續出現 `ALERT_NO_NEW_LOG_*` 假警報（已確認是已跑完的機器，不是卡死）。本 session 因硬規則「不得 kill／pkill」未終止它，所以該 `watchdog.log` 會反覆變 dirty。
2. **他 session WIP 被跳過**：NAS `agent-workspace` 的 `synocam/synocam-web-ui-autotest/runtime/round-20261018/watchdog.log` 為另一個 session 進行中寫入的未提交檔，依「他人併發未提交內容一律不碰」未 commit，該 repo 本輪以「有他人 WIP，未完全同步」計。
3. **round-20261017c REPORT §10 待使用者裁示**（報告在 `agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261017c/REPORT.md`）：
   - row 108（test_0035）language 步驟：`set_date_time()` 沒有 language 參數、lib 不准改，未實作；要不要動 lib／怎麼設 language 欄位。
   - row 90（test_0031）還原後比對斷言位於外層 `finally` 之後，測項提早 fail 時不會跑；是否改位置。row 90 K／L 缺備份／還原／正確帳密步驟對照，是否補文件。
   - row 110（test_0037＋0054）K／L 與 test_0037 實際行為不對應：改文件還是改測項。
   - row 155（SVS 0008）L 寫「不斷言例外型別」，程式斷言 error code 400：改 L 還是改程式。
   - `runtime/ENV.md` 的 FC600 IP 寫 10.17.52.77，`synocam_conf` 實際為 10.17.52.13，文件過期。
   - DC400 0058 core（`/mnt/sd/core-civetweb-worker`，mtime 18:47:41）要不要追；FC600 core-nvtd 單獨重現失敗（30 次 ls 皆無 core）後，是否改用 CI 同序列（0057 之前的測項）重現。
   - run31 新出現失敗（BC500 WEB 0057、BC800Z WEB 0021、FC600 SVS 0001／WEB 0037／0038／0039）是否各自查（未看詳細例外訊息）。

   重驗方式：(1) `ssh -p 23231 root@rumi725p.synology.me "ps aux | grep '[w]atchdog.sh'"` 有輸出且 `tail -2 .../round-20261017c/watchdog.log` 時間持續更新即第 1 點成立；(2) `ssh ... "cd /home/jenkins/agent-workspace && git status --short"` 仍列出 `round-20261018/watchdog.log` 即第 2 點成立；(3) 讀 REPORT §10，逐項看 `runtime/items/` 或 REPORT 後續更新是否已有裁示；`grep -n "10.17.52" runtime/ENV.md` 仍為 .77 即 ENV 項成立。

## 為什麼 agent 不能直接處理

- 第 1 點：本 session 受硬規則禁止 kill／pkill，且該程序與其他 session 的 runner 在同一台機器，單憑 `ps` 無法 100% 確認不會誤傷。
- 第 2 點：檔案屬別的 session，歸屬與是否寫完無法判定，沿用「判不準視為可能還在寫」。
- 第 3 點：每項都需價值裁示（動 lib、改測項或改文件、是否擴大調查），且 lib 與試算表屬硬規則禁區（lib 不改、試算表唯讀、AI 不得 commit python-synocamlib／synowebapi／synodeploy）。

## 建議下一步

1. 使用者自行結束 `watchdog.sh`（NAS 端 `pkill -f watchdog.sh` 前先 `ps` 確認 pid 屬 round-20261017c），再 commit 最後一版 `round-20261017c/watchdog.log`。
2. 等 round-20261018 的 session 結束後，由其作者 session 提交 `round-20261018/watchdog.log`。
3. 依 REPORT §10 逐項裁示；ENV.md 的 FC600 IP 為低風險事實修正，可優先改為 10.17.52.13。

相關：[[close-check-rumi-item-20261018-021900-b6d2-synocam-round-20261018-wip-skipped-and-local-aw-diverged]]、[[close-check-rumi-item-20261017-140500-a7f2-synocam-round-20261017b-deviations-password-history-core-bug-decision]]

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
manual: needs ssh
manual: command not allowed
manual: local path not portable
```
