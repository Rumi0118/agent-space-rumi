# item 85：`self-test-check-state-items-consistency-core.ps1` 缺 `-Case` 參數，無法以參數單獨執行個案

來源：`/close-check-rumi` 2026-10-07 步驟 5，承接同 session `/project-run` QA 階段觀察。

## 現象

agent-framework `skills/project-run` 的 `self-test-check-state-items-consistency-core.ps1` 不接受 `-Case` 參數，其他自測腳本約定可用此參數單跑個案；呼叫時報參數不存在。此狀況在基準 `4106c13` 就已如此，非本 session 的變更造成。

## 為什麼 agent 不能直接處理

該檔屬 agent-framework 共用治理資產（project-run 的自測），修改須走 `/asset-set` 流程並由使用者裁示範圍；且不在 cov-tests item 的 Contract 範圍內（擴張範圍屬 §6 要先問的情境）。

## 建議下一步

另開 `project-running-maintain` item：先確認其他自測腳本是否普遍有 `-Case` 約定，再補參數與回歸測試（RED-first）；走 `/asset-set` 流程。
