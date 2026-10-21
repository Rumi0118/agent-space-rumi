# local-ai-delegate 三台 PC 公鑰已授權、等實機回報才能結案；agent-workspace 的 synocam 進行中異動本輪未動

## 項目 1：三台 PC 的 NEEDS_AUTH 公鑰已加進 Mac mini，結案等各台重跑結果

- 現象：10401-DT-010、10206-DT-016、10202-DT-005 三台跑 `/framework-install` 都只有 `local-ai-delegate-setup` 回 `NEEDS_AUTH`（其餘項目 OK），這是新機制第一次拿到真實的 NEEDS_AUTH 證據，行為與設計一致（單項拒絕、印出 pubkey、不擋其他項目）。使用者要求後，本 session 已把三把公鑰加進 `snq@10.17.54.20` 的 `~/.ssh/authorized_keys`（現共 4 筆，權限 600），但尚未收到任何一台重跑 `/framework-install` 的結果。NAS 的 `todo-deploy-local-ai-delegate-skill.md` 與 `todo-delegate-claude-md-generalize/item.md` 仍開啟。
  重驗方式：`ssh -i ~/.ssh/id_ed25519_macmini snq@10.17.54.20 "grep -c delegate- ~/.ssh/authorized_keys"` 為 3 即公鑰已在；NAS `grep -n "State Tracker" -A3` 上述兩個 item 看是否已寫入三台實機結果。
- 為什麼 agent 不能直接處理：結案需要各台 PC 實際重跑 `/framework-install` 並回報 `OK`（私鑰與連線只在各台，本機無從代測）；而且 `todo-delegate-*` 兩個 token-saving 項目的結案本來就需使用者裁示（見 `close-check-rumi-item-20261016-170500-3b7e`）。
- 建議下一步：三台各重跑 `/framework-install` 並把 `local-ai-delegate-setup` 的狀態貼回任一 session；收到三個 `OK` 後，把「NEEDS_AUTH→授權→OK」的實機證據寫進 `todo-deploy-local-ai-delegate-skill.md` 並結案，`todo-delegate-claude-md-generalize` 一併依 170500 項的裁示處理。若某台仍是 `NEEDS_AUTH` 或 `UNREACHABLE`，依 setup.sh 印出的原因另查。

## 項目 2：agent-workspace NAS 端 synocam-web-ui-autotest 進行中異動，本輪未 commit

- 現象：NAS `/home/jenkins/agent-workspace` 工作區有 `synocam/synocam-web-ui-autotest/runtime/SCOREBOARD.md`、`runtime/batch-20261016/G6.patch` 修改與未追蹤的 `runtime/round-20261016c/`。`round-20261016c` 的 mtime 是 18:17，與檢查時間 18:18 只差約 1 分鐘，判定為別的 session 仍在寫；HEAD 3a8b0b41 與上游一致。本 session 沒有碰這些檔案。agent-workspace 因此以「有他人 WIP、未完全同步」計。
  重驗方式：`ssh -p 23231 root@rumi725p.synology.me "cd /home/jenkins/agent-workspace && git status --short"` 為空即現象不成立。
- 為什麼 agent 不能直接處理：這些檔案不是本 session 寫的，無法確認內容完整，依收尾規則「他人併發未提交內容一律不碰」。
- 建議下一步：該 autotest session 結束後由它自己 commit；若無人認領，下輪 close-check-rumi 再依 `git log` 與 mtime 判斷歸屬。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
manual: needs ssh
manual: unclear condition
```
