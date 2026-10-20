# synocam round-20261018c（PROMPT r10）：中途關閉，REPORT 未寫；4 個測項 commit 未 push；殘留 watchdog 與他人 WIP 未動

## 現象

- r10 在 §3、§4 完成後被 `/close-check-rumi` 中斷，`runtime/round-20261018c/REPORT.md` **尚未撰寫**，RESULT-CHECK 項 1/2/7/8、SCOREBOARD 更新、run34 新失敗 5 項歸因、測項 repo push 均未做。完整交接（已完成／待做／需使用者決定）已 commit 並 push 到 `agent-workspace`：`synocam/synocam-web-ui-autotest/runtime/round-20261018c/HANDOFF.md`（checkpoint commit `6853e3f1`）。
- DS `/home/jenkins/SynoCam/source/synocam-web-ui-autotest`（dev）有 4 個本機 commit 未 push：a9af5c1、75ba599、0ea83af、7dfd72a（最後一個未經 CI 驗證）。
- 殘留背景程序 `watchdog.sh`（pid 7224、12597）仍在 NAS 執行，持續寫入 `round-20261017c/watchdog.log` 與 `round-20261018/watchdog.log`，使 agent-workspace 這兩個檔案保持「已修改」；另有 `round-20261018c/__pycache__/`（本 session 產生，rmdir 被 hook 擋）未追蹤。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "ls /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261018c/REPORT.md; git -C /home/jenkins/SynoCam/source/synocam-web-ui-autotest log origin/dev..dev --oneline; ps -eo pid,cmd | grep watchdog.sh | grep -v grep"`（REPORT 不存在、4 行 commit、仍有 watchdog 即成立）。

## 為什麼 agent 不能直接處理

- REPORT 與後續步驟需要新一輪工作（含歸因 run34 新失敗、fresh subagent），本次 command 已要求立即收尾；push 測項 repo 屬對外動作，須在 REPORT 就緒後依 PROMPT 流程進行。
- 硬規則禁止 kill／pkill，不能停掉殘留 watchdog；其歸屬（前幾輪 session 啟動）也不是本 session 可裁定。

## 建議下一步

1. 新 session 讀 HANDOFF.md，依「待做」1~7 順序接續（先 rc_check12，再歸因 run34 新失敗，再 push、寫 REPORT、publish）。
2. 使用者決定：兩份 bug 草稿是否送出；是否每輪前清 `/mnt/sd/core-*`；是否縮小 svs 0007 `delete_all_cameras()` 範圍；是否調整 lib 層 `_ensure_camera_in_svs`／`active_by_svs`。
3. 使用者自行停止殘留 watchdog（pid 7224、12597）後，再 commit 那兩個 log 的最終狀態。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: needs ssh
```
