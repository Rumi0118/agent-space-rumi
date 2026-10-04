# close-check-rumi item 39：4 個本機 symlink 懸空，正本內容在 agent-framework／agent-knowledge／agent-workspace／agent-space-rumi 四個 repo 中均遍尋不到

## 現象

本機 `~/.claude/skills/` 底下另有 4 個 symlink，同樣指向已不存在的舊 monorepo 路徑
（`/c/Users/User/.claude/claude-skills/03-skills/{behaviors,tools}/...`）：

- `delegation-enhance` -> `.../03-skills/behaviors/delegation-enhance`
- `delegation-maintenance` -> `.../03-skills/behaviors/delegation-maintenance`
- `smb-install-folder` -> `.../03-skills/behaviors/smb-install-folder`
- `synology-agent-workspace` -> `.../03-skills/tools/synology-agent-workspace`

本輪已用 `synology-git-backend -Action find` 對這 4 個名稱（含精簡關鍵字 `delegation`／
`smb-install`／`synology-agent-workspace`）逐一在 `agent-workspace`、`agent-knowledge`、
`agent-framework`、`agent-space-rumi` 四個 repo 全文路徑搜尋過，**全數零命中**——find 動作本身
已用已知存在的檔名（`README.md`）驗證過語法與連線正常（有正確回傳多筆結果），所以這 4 個零命中
不是呼叫方式錯誤，而是真的在這四個治理中 repo 裡都找不到任何同名或同路徑片段的檔案／目錄。

與 [[close-check-rumi-item-38-close-session-check-manifest-gap]] 的 `close-session-check`
不同——`close-session-check` 的正本確定還在（只是沒進 manifest），這 4 個 skill 則是連正本
都定位不到，不確定是：(a) 2026-09-29 三 repo 拆分過程中被遺漏、內容遺失；(b) 刻意在拆分時
退役、但本機 symlink 清理沒有同步跟上；(c) 內容其實還在，只是用了與 symlink 名稱不同的新名字
（例如改名後未同步更新 symlink），搜尋關鍵字沒抓到。

## 為什麼 agent 不能直接處理

三種可能成因（內容遺失 / 刻意退役未清理 / 改名後未更新 symlink）分別對應完全不同的處理方式
（遺失需要人工決定是否要從更早的備份或歷史 commit 救回；退役應該直接移除 symlink；改名則需要
先確認新名字再重新連結），而且都涉及治理資產的去留判斷，不是單純的路徑機械修復，agent 不應該
自行猜測並擅自刪除或重連這 4 個 symlink。

## 建議下一步

- 人工確認這 4 個 skill 在 2026-09-29 三 repo 拆分時的實際去向（可能需要翻查拆分當時的
  commit/PR 記錄，或詢問當時執行拆分的 session 留下的記錄）。
- 若確認已退役：直接移除本機這 4 個懸空 symlink（非 `rm -rf`，單純 symlink 可用一般 `rm`
  移除，不受本 session 遇到的 `rm -rf` hook 限制）。
- 若確認內容仍在只是改名：找到新名稱後，比照本輪 `qa-execution-mode` 的修復方式，透過
  `deploy-item.ps1 -Op create`（若已納入對應 repo 的 manifest）或手動 `New-Item -ItemType
  Junction` 重新建立 symlink。
- 與 item 38 同屬「三 repo 拆分後本機 symlink 未隨遷移同步更新」根因下的不同子案例，建議排入
  同一次維護處理。

## 補充（2026-10-04，唯讀核對：symlink 現況）

重新核對本機 `~/.claude/skills/` 下這 4 個名稱，發現全部 4 個 symlink 本身都已不存在（`ls` 回報
`No such file or directory`，不是「懸空但存在」而是連 symlink 條目都消失了）——與 item 38 的
`close-session-check` symlink 在 2026-10-03 核對時已自行消失是同一種模式。消失的確切原因與經過
不明（非本次操作所致）。這只改變了「懸空 symlink」這個症狀本身的現狀，不影響本項真正要解決的
根因（這 4 個 skill 的正本在三 repo 拆分過程中究竟是遺失／刻意退役／改名未同步，四選一現象的
後兩種可能仍需人工翻查拆分當時紀錄才能定案），本項維持在 `items/`，待使用者裁示。

## 結案（2026-10-04）

使用者裁示：三選一確認為「故意退役了，只是忘記清掉本機 symlink」。重新核對本機
`~/.claude/skills/` 下 `delegation-enhance`／`delegation-maintenance`／`smb-install-folder`／
`synology-agent-workspace` 這 4 個名稱，確認皆已不存在（與 2026-10-04 稍早的唯讀核對結果一致）
——退役後遺留的懸空 symlink 本身已自行消失，沒有殘留物需要再手動 `rm`。根因已由使用者定案
（刻意退役），無需再追查拆分當時的 commit/PR 記錄，本項正式結案，歸檔至 `archive/`。
