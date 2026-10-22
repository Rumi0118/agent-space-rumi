# 2026-10-22 14:45 收尾：synocam agent 觸發 Jenkins build #2（違反新準則 D015）、NAS agent-workspace 仍有 synocam 他人 WIP

## 現象
本輪 `/close-check-rumi`（synocam-web-ui-autotest 主控 session 收尾）實測：
- 使用者 2026-10-22 裁示環境準則：「你的修改和試驗都在 725+，jenkins 那邊是正式環境，不是給你嘗試的地方」。本 session 已寫入 PROJ（`/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest`）`agent/DECISION.md` D015、`agent/LESSONS.md` §19、`agent/AGENT.md` Rules，發布為 agent-workspace `aa96aa07`（只 commit 這三處；DECISION.md 內他人寫的 D014 與 D013 補註未納入，仍在工作樹）。
- 準則寫入前，主控規劃的 prompt 2026-10-22-p2c 已被 Sonnet session 執行：
  - 測試 repo（DS725+ `/home/jenkins/SynoCam/source/synocam-web-ui-autotest`）master 推到 `eca2ad9`（upgrade_firmware 加重試，D014 workaround），另開 `release/p2-20261022`，cherry-pick 回 dev 為 `c1e602d`。這版程式碼 push 前已在 DS725+ 驗證（`runtime/round-20261022b/rc/run48-result.txt`：test_0001 四台 PASS，test_0009_stream_h264_svs 第 1 台 ERROR，屬既有 test_0009 item）。
  - **Jenkins job `SynoCam_web_ui_autotest` build #2 由 agent 以 rumilu token 觸發**（違反 D015 第 2 點），14:46 唯讀查詢仍 `building:true`；build #3 由同事 shouhung 觸發，同樣 `building:true`（實際等 SynoCam-CI 唯一 executor）。agent 未中止、未改任何 Jenkins 設定。
- NAS agent-workspace 工作樹仍有 synocam 他人 WIP（最後修改 13:43～14:09，與 [[close-check-rumi-item-20261022-143800-9a2d-local-space-clone-dirty-29-behind-and-aw-nas-peer-wip]] 列的同一批，外加 DECISION.md 剩下的 D014／D013 補註 hunk）：`synocam/synocam-web-ui-autotest/agent/DECISION.md`、`.../runtime/items/test_0009-2026-0916-cross-device-svs-stream-onvif-synocamapierror.md`、`.../runtime/round-20261022a/rc/p2-design.md`、`.../rc/p3-SynoCam_web_ui_autotest.config.xml`、`.../rc/p3-diff.patch`、`test-environment-maintain/jenkins-maintain/runtime/RESUME.md`（M），未追蹤 `.../round-20261022a/REPORT.md`、`.../round-20261022b/`。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
manual: Jenkins build #2 是否中止與其結果是否採用需使用者裁示；Jenkins 查詢需 token，不放進重驗命令
```

## 為什麼 agent 不能直接處理
- Jenkins 是正式環境（D015），agent 只能唯讀：中止 build #2、或決定 build #2 結果要不要當作第 2 階段證據，都只能由使用者決定；build #3 是同事觸發的，更不能動。
- agent-workspace 的 WIP 屬 synocam Sonnet session（D014、round-b REPORT 等），內容是否寫完無法確認，判不準視為可能還在寫，依規則不 commit、不 stash、不 pull --rebase。

## 建議下一步
1. 使用者決定 build #2：讓它跑完（只讀結果，當作參考）或在 Jenkins 網頁中止。
2. 下一個 synocam 主控 prompt 要依 D015 改寫：驗證只用 DS725+ launch_ci；刪掉任何「觸發 Jenkins build」的步驟；第 2 階段收尾（stale 紀錄修正、CAM_VERSION 郵件主旨檢查、REPORT、RESULT-CHECK、item 標完成、STATE 轉第 3 階段）照常進行。
3. 由 synocam Sonnet session 自行 commit／push 其 WIP（含 DECISION.md 的 D014 與 D013 補註）；之後收尾時 NAS agent-workspace 工作樹乾淨即可視為已同步。
