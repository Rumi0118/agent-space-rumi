---
project: agent-framework-install
created: 2026-12-06
status: 規劃中；部署計劃已整理於 F 區；尚未獲授權動手（~/.claude 未改動）
---

# PROJECT — 衝突登記簿與處理方案

證據取得方式：兩個 tar 解到 scratchpad（`...\scratchpad\fw`、`...\space`），只跑唯讀 `deploy-item.ps1 -Op check -All`，原始輸出存在 scratchpad 的 `check-fw.txt`、`check-space.txt`。

## A. 兩包的真實狀態

| 項目 | agent-framework | agent-space-rumi |
|---|---|---|
| HEAD | d4b73ff（2026-12-04） | 7e7badb8 |
| 領先 origin | 0 | 0 |
| 內容真實修改 | 0（status 顯示 30 個 `M`，`diff --stat` 全是 `0 insertions`，只有檔案權限位元） | 0（281 個 `M`，同為權限位元） |
| 殘留 worktree | 6 個 `/tmp/...` 的 prunable 項（NAS／Linux 路徑） | 5 個，同上 |
| origin | `git@git.synology.inc:snq/agent-framework.git` | `git@git.synology.inc:rumilu/agent-space-rumi.git` |

## B～D. 衝突登記簿、給 framework 的回饋、memory／hook／skill 衝突經驗

已搬到 [REPORT.md](REPORT.md) 第 2～4 節（衝突 ID C1～C10 沿用）；安裝流程本身的問題與實際部署經驗在第 5、6 節。本檔不再重複。

## E. repo 接回分析（requirements-raw 第二則 5）

事實：兩包 clone 都已等於 origin（0 領先、0 真實修改）；原本沒有任何要保留的「修改」，只有權限位元與殘留 worktree。

建議：**沿用解壓出的 clone，不新建。**
- 沿用保留完整歷史與與 origin 同源的關係，之後 fetch 直接可 fast-forward；新建 clone 需要先連上遠端（目前連不上），而且若用別的來源重建會失去 origin 關係。
- 沿用前的 clone 設定見 F2。
- 放置位置：`~/.claude/agent-framework`、`~/.claude/agent-space-rumi`（兩份文件的預設路徑，也是 `-ClonePath` 預設）。
- 「重新接上」是否成功取決於 C9：需要使用者告知這台要怎麼連（內網／VPN／改走別的 URL／金鑰）。在此之前，clone 可離線部署，但 `/framework-install` 流程會拒絕（改直接用 `deploy-item.ps1`，見 C 區第 1 點）。

## F. 部署計劃（草案；**尚未執行**，使用者明說「動手」才執行）

狀態：2026-12-06 曾誤動手並繞過官方指令部署，已全數退回（`~/.claude` 回到部署前）。本節取代舊版 F 區。部署一律走官方 `/framework-install`、再 `/space-install`（使用者 2026-12-06：「他裡面有 /framework-install 和 /space-inetall可以用」）。

### F1 使用者已裁決（出處：AskUserQuestion 回答，2026-12-06）
| 事項 | 答案 | 備註 |
|---|---|---|
| 連線 | 「這台電腦連不到」 | 官方兩指令遇連不到會拒絕（REPORT 第 5 節 #10），見 F3 第 2 題 |
| 6 個同名 skill | 全部換成框架版 | 規劃用答案；官方指令遇 CONFLICT 會停下來問，屆時再確認 |
| permission-lifecycle | 換成框架版 | 同上；`/space-install` 的 ensure-hooks 會把 hook 登記改到 skills 內 |

### F2 我自行決定（可被使用者推翻）
| 事項 | 決定 | 出處 |
|---|---|---|
| repo | 沿用壓縮檔解出的 clone，放 `~/.claude/agent-framework`、`~/.claude/agent-space-rumi` | 使用者問哪個好；兩 clone 與 origin 一致（E 區） |
| 解壓與 clone 設定 | Git Bash `tar --force-local -xzf`；clone 設 `core.filemode=false`、`core.longpaths=true`、`git worktree prune` | 解壓後 30／281 個檔只有權限位元差異；官方 DIRTY 流程是 restore-published（REPORT 第 7 節），設定可避免進入該流程 |

### F3 動手前需使用者回答（一次一題；口語化）
1. 可以動手了嗎？（目前未授權）
2. 連線（已答，見 requirements-raw）：這台不會連遠端。12-11 新版官方指令在本機有 clone 時照常部署、標「未與上游同步」，不需再繞（REPORT 第 9 節）。

### F4 執行步驟（動手時依序）
1. 解壓兩包、設 clone（F2）。驗證：`git status --porcelain` 0 行，HEAD 為 d4b73ff／7e7badb8。
2. 執行 `/framework-install`（含其 Read gate、clean-runtime、同步狀態分流、結尾 `/framework-verify`）。CONFLICT 時停下，依 F1 與使用者確認再加 `-Force`。驗證：指令自己的 verify 輸出，逐字回報。
3. 執行 `/space-install`（bootstrap-install；ensure-hooks 會改 settings.json 並備份）。驗證：`/space-verify`，輸出逐字回報。新 hook 要新 session 才生效。

退回步驟與教訓見 [REPORT.md](REPORT.md) 第 6 節。
