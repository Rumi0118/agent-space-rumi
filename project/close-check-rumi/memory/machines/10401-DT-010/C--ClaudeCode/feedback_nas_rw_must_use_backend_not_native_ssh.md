---
name: feedback-nas-rw-must-use-backend-not-native-ssh
description: NAS 讀寫一律走 synology-git-backend（本機檔案操作走 synology-agent-script），wrapper 出錯或缺功能要停下回報缺口，不可自行改走原生 ssh/scp/git
metadata:
  node_type: memory
  type: feedback
  originSessionId: eea20f41-a299-462f-8bed-91d69a72aa0e
  modified: 2026-10-20T15:41:35.161Z
---

讀寫 NAS（含 commit／push）一律先用 `synology-git-backend`；一般本機檔案操作用 `synology-agent-script`。遇到 wrapper 做不到或出錯（例如 MSYS 路徑轉譯、`-Paths` 型別差異、write 前需先 `-LocalFile` read 登記 baseline），就停下回報那個缺口，或另記成 item，不要自己改走原生 `ssh`/`scp`/`git`。

**Why**：2026-10-14 一個旁支對話整段用原生 ssh/scp/git 讀寫 NAS 並推了 commit `fcabb8d9`、`61d2453e`、`8dded01f`（內容無誤但管道錯）。根因是舊記憶 [[reference-agent-workspace-native-ssh-publish-recipe]] 被當成預設做法，加上多則 wrapper 坑記憶讓人偏向「直接 ssh 比較不會出錯」。使用者的常態授權原話是「有要求 commit push 可以自動允許走 synology-git-backend 完成」，授權綁定該工具；用 ssh 直接 commit／push 超出同意範圍。讀取也一樣，直接 ssh grep/sed 讀取不會登記 baseline，自己用 md5 防覆蓋不是使用者預期的機制。另見 [[feedback-wrapper-must-cover-agent-needs]]：繞過 wrapper 破壞單一入口，缺口應回報而非繞過。

**How to apply**：
- 看到 wrapper 坑類記憶時，把它們當「要小心用 wrapper」的提示，不是「改用 ssh」的理由。
- 不要主動問使用者「要不要允許原生 ssh」——2026-10-20 使用者明確不滿：「沒有完成的事情要好好把它完成 / 有問題的流程要把它改正好 / 待辦事項要存成 ITEM / 而不是慫恿使用者允許違規」。
- wrapper 失敗或缺功能時：把缺口記成 item → 能在本 session 補 wrapper 就補（例：2026-10-20 補 `rebase-continue` v2.18.0/v2.18.1）並用它完成原本的事 → 補不了就以 BLOCKED 收尾並寫明等哪一項。不以 AskUserQuestion 提供違規選項。
