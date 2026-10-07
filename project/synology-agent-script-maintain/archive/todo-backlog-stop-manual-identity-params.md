---
source: STATE.md
source_heading: "待辦 (sub-item: lines 104-132)"
original_date: n/a
status: todo
---

- [ ] **停止手打 identity 參數，改用 `synology-git-tools` 的封裝**：`%APPDATA%\synology-git-tools\config.json`
  已內建 `remoteHost` / `port` / `sshKey` / `remoteRoot`，並提供 `git-read|git-write|git-list|git-status|git-publish`。
  2026-08-30 有 session 整輪用 raw `synology-git-backend.ps1` 手打 5 個 identity 參數約 8 次。
  附帶踩雷：用**陣列** splat 傳 identity（`@('-RemoteHost','host','-Port',...)`）會把 hostname 綁到 `-Port`，
  報 `Cannot convert value "rumi725p.synology.me" to type "System.Int32"`；要用 **hashtable** splat。

  **追記（2026-09-11，另一台機器的 session，同一問題第三度重現）**：本次同一 session 內對
  `synology-git-backend.ps1` 連續呼叫 6 次，每次都手打完整的 `-RemoteHost/-Port/-SshKey/-SshUser/
  -RemoteRoot` 五個固定參數，屬於 `/close-session-check` 掃描時明確點名的 token 浪費 consolidation
  candidate。**本條目原本提出的解法（改用 `synology-git-tools` 封裝）現已不適用**：`synology-git-tools`
  已於 2026-09-04 依上方「架構決策」正式封存，其後繼者 `synology-agent-workspace` **刻意不吸收
  `git-*` action 群組**（見上方「架構決策」段落「不再有 `git-*` action 群組」——這 6 個 action 對
  backend 是 1:1 passthrough、零加值，已決定直接刪除，agent 要做原始 git I/O 一律直接呼叫
  `synology-git-backend`，不透過中間層轉一手）。也就是說，目前**沒有任何既有封裝**可以解決「重複
  手打 identity 參數」這個問題，需要另外設計。

  **待辦（更新後的正確方向）**：
  1. 在呼叫端（本機，非 remote governed asset）新增一個帶預設值的輕量 wrapper——可以是 PowerShell
     shell function（`$PROFILE` 或 `~/.claude` 底下的 helper script，`. `source 後即可用短名呼叫）
     或帶預設參數的 `.ps1` 包裝檔，把 `-RemoteHost rumi725p.synology.me -Port 23231
     -SshKey C:\Users\User\.ss...`（下略）五個固定值內建為預設值，只留 `-Action`/`-RemotePath`/
     `-LocalFile`/`-Message` 等實際會變動的參數需要每次填。
  2. **不要**把這個 wrapper 塞進 `synology-agent-workspace`——上方架構決策已明確排除 git-* passthrough，
     再加一層等同走回頭路、重新製造「該資產到底管不管 git I/O」的邊界混亂（本檔案已有大量因為邊界
     混亂而被使用者裁示「只要本地一個、線上一個兩包」的教訓，見上方架構決策段落）。這個 wrapper
     應該是**純呼叫端便利工具**，不改變 `synology-git-backend` 是「唯一 remote git I/O 入口」這件事。
  3. 判斷完成的方法：同一台機器上，對 5 個以上不同 `-Action`（至少涵蓋 read/write/list/publish/status）
     用新 wrapper 呼叫且不重複輸入 identity 參數皆成功，並確認舊的 raw 呼叫方式仍可並存使用（wrapper
     是額外選項，不是取代 `synology-git-backend.ps1` 本身的呼叫介面）。

  **追記（2026-10-02，`/close-check-rumi` 執行過程中再次復發）**：本次 identity 參數（`RemoteHost`/
  `Port`/`SshUser`/`SshKey`）散落在兩個不同 Claude Code project 的 MEMORY（`C--ClaudeCode` 與
  `C--Users-Synology`）及 `execute-targets` baseline 快照檔（`identity.local.json`）三處，查找耗費
  多輪跨 project 翻找才拼齊完整一組可用值。這跟本條目已知的「重複手打」是同一個根因的另一種表現形式——
  不只是「打起來煩」，而是「值本身要去哪裡找」都缺乏單一可信來源，待下方 wrapper 設計時一併納入：
  wrapper 的預設值來源本身也該收斂成單一檔案，而非仰賴呼叫者自己先跨多處拼湊。

**結案註記（2026-10-08）**：已由 `items/todo-identity-params-wrapper-20260907/` 的方案取代落地——`synology-git-backend` v2.16.0 起省略連線參數時由 backend 自己的 %APPDATA%\synology-git-backend\config.json 補齊（顯式參數優先、`-RemoteRoot` 不補）。本項歸檔。
