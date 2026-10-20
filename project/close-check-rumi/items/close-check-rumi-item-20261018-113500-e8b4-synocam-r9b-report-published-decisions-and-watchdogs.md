# synocam round-20261018b（PROMPT r9b）：REPORT 已發布，17 項待使用者決定；殘留 watchdog 與他人 WIP 未動

## 現象

- r9b 完成：`agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261018b/REPORT.md` 已發布（agent-workspace commit `f1e6c9f6`、`a024513b`，已 push）。內容含 run33 事實、歸因表、兩份 bug 草稿（`bugs/DC400-civetweb-worker.md`、`bugs/FC600-nvtd.md`，未送出）、結果檢查、SCOREBOARD 更新、三輪穩定失敗 18 項逐項清單。
- REPORT §6 列 17 項待使用者決定，主要為：FC600 telnet core 取回缺陷、18 項穩定失敗是否各自調查（BC800Z G4 斷言不放寬、FC600 WEB 0023 CAM-1963、DC400 WEB 0057/0058 是否送 bug 與追 core）、row 110／155 文件與程式不符、row 49／51 口徑、兩份 bug 草稿是否送出。
- 資料與任務敘述不一致：FC600 nvtd 任務寫 3/4，資料為 4/5（run29–32 有 core、run33 無），REPORT 以資料為準，待使用者確認。
- DC400 launch 的 `--device_version 1.3.0-0931` 與實機 1.3.0-01040 不一致，未驗證影響。
- REPORT §6 第 11 項寫「C10～C13 未 push」，發布當下為真；本次收尾重驗時 DS 測試碼 repo 已有 `origin/dev` 含 `e33b833`、`4a1faa9`（別的 session 或使用者推的），該項已過期。
- 殘留 watchdog：pid 7224、12597（以及外層 bash pid 7222）仍存活，仍持續附加 `round-20261017c/watchdog.log`、`round-20261018/watchdog.log`（最後寫入 2026-10-18 10:38），NAS agent-workspace 因此有未提交異動。另有他人未提交 `runtime/ENV.md` 修改與未追蹤 `runtime/round-20261018c/`（另一 session 進行中），本次均未動。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "ps -eo pid,cmd | grep '[w]atchdog.sh'; cd /home/jenkins/agent-workspace && git status --short; git -C /home/jenkins/SynoCam/source/synocam-web-ui-autotest branch -r --contains 4a1faa9"`

## 為什麼 agent 不能直接處理

- 17 項皆為價值裁示（修不修、送不送 bug、改文件或改測項、是否放寬斷言），且硬規則禁止改 lib／測試碼、動試算表、AI commit synocam 原始碼 repo。
- kill／pkill 被硬規則禁止；watchdog 是否有他 session 依賴無法確認。
- 他人 WIP（ENV.md、round-20261018c、watchdog.log）歸屬不明或仍在寫入，依「他人併發未提交內容一律不碰」。

## 建議下一步

1. 讀 REPORT §5（穩定失敗 18 項）與 §6，逐項裁示；先確認 FC600 nvtd 為 4/5 或 3/4。
2. 使用者自行結束 pid 7224、12597 前先確認 `round-20261018c` session 不依賴；之後由所屬 session 提交最終 watchdog.log。
3. `runtime/ENV.md` 的 FC600 IP（寫 10.17.52.77、實際 10.17.52.13）若 `round-20261018c` session 已在改，等其提交後核對。

相關：[[close-check-rumi-item-20261018-100500-c9a3-synocam-r9-run33-done-report-unfinished]]、[[close-check-rumi-item-20261018-095500-c8e3-synocam-r8-leftover-watchdogs-and-decisions]]

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: needs ssh
```
