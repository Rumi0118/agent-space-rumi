# item 21：個人 LLM wiki（00-SNQ-wiki）同時存在於 agent-workspace 與 agent-knowledge 兩個 repo，且兩邊都是活躍寫入中

**【2026-10-01 進度】**：使用者裁示 canonical 位置為 `/home/jenkins/agent-workspace/00-SNQ-wiki/inbox`。
比對兩邊 `inbox/` 實際內容：`agent-workspace` 側 270+ 檔案、`agent-knowledge` 側僅 5 個檔案（皆為
2026-09-30 產生），檔名無重疊，確認是 agent-knowledge 獨有、尚未併入 agent-workspace 的筆記（非鏡像
同步，是真正的分裂內容）。已將其中 4 個逐字搬移合併進 `agent-workspace/00-SNQ-wiki/inbox/`（commit
`baeb7ac`）：
- `session-20260930-181135-close-check-rumi-run.md`
- `session-20260930-204646-agent-space-rumi-bootstrap.md`
- `session-20260930-222306-close-check-rumi-11th-run-fe8c65b-incident.md`
- `session-20260930-231547-close-check-rumi-15th-run-wiki-split-heredoc-corruption.md`

第 5 個檔案 `session-20260930-181807-close-check-rumi-sync-status-divergence.md` 的 write 呼叫
（因 baseline sidecar 誤判需要 `-Force`）起初被 Claude Code auto mode 分類器以 `[Safety Bypass Flag]`
理由擋下；經使用者明確授權（「允許，把第5個檔案也合併過去」）後重試 `-Force` write 成功，commit
`d50f4bb`。**5/5 全部合併完成。**

**【已解決】**：使用者裁示移除 `agent-knowledge` 側 `00-SNQ-wiki/inbox`（「/home/jenkins/agent-knowledge/00-SNQ-wiki/inbox 這個移除就行了」）。
移除前重新核對該目錄內容仍為原本那 5 個檔案、無新增，確認皆已合併進 canonical 位置後，以
`remove-commit` 一次性刪除並提交，commit `5a4fce1`。本項全部處理完成，無剩餘待裁示問題。
（使用者裁示僅及於 `inbox/`，`agent-knowledge/00-SNQ-wiki` 下 `index.md`／`log.md`／`wiki/` 等其他
內容未被要求處理，維持原樣。）

## 現象

2026-09-30（本輪執行）為了核對使用者全域 `CLAUDE.md` 所述「個人 wiki 存放於 claude-skills repo：
`00-SNQ-wiki/`」是否已因三 repo 拆分（見 `reference_agent_workspace_three_repo_split`）過期，
直接 SSH 查證 `/home/jenkins/` 下的實際目錄結構，發現：

- `/home/jenkins/agent-knowledge/00-SNQ-wiki/`：`index.md`（29389 bytes）、`log.md`（45872 bytes）、
  `inbox/`、`wiki/`——本專案 STATE.md 過去多輪執行（第四、六、十四次等）記載的 `/wiki-save`
  寫入目標一路都是這裡的 `inbox/`，是目前各 session 實際在用的 wiki-save 落點。
- `/home/jenkins/agent-workspace/00-SNQ-wiki/`：同時也存在，且不是空殼或早期遺留——`inbox/`
  底下有 277 個檔案、總大小 1.8M，最新一筆 git log 顯示該路徑本身在今天 22:53 才有過 commit
  （`f8f7dfb`），可見這個副本近期仍有人（或其他 session）在寫入，並非單純三 repo 拆分後沒清乾淨
  的靜態殘骸。

兩邊 `inbox/` 檔名快速比對（檔名格式一致、日期跨度都涵蓋 08-19 到今天）看起來是各自累積、非同一份
內容的鏡像同步——即兩條獨立成長中的分支，而非「一邊是唯讀複本」的單純冗餘。

## 為什麼 agent 不能直接處理

無法單靠檔案系統資訊判斷：(a) 這是刻意維持的雙寫（例如某些 session 的 wiki-save 目標設定成
`agent-workspace`、另一批設成 `agent-knowledge`，出於未知理由），還是 (b) 三 repo 拆分時應該
搬移但漏搬、之後又被其他 session 誤當成合法目標繼續寫入而演變成的意外分裂；也不確定哪一邊才是
「正確」的 canonical 位置——`agent-knowledge` 的目錄命名與其 repo 定位（知識庫）語意上更貼合，
但 `agent-workspace` 那份的活躍寫入時間點（今天）代表現在仍有 session 把它當真正目標在用。
合併或棄用其中一邊涉及可能的內容遺失風險（若貿然刪除活躍寫入中的那一邊，可能弄丟其他 session
剛寫入還沒被任何人讀過的筆記），依疊加規則 3「只刪零價值本地檔」與既有 item 5/18 對「不可由
agent 單方面猜測合併」共用治理內容的節制原則，需要使用者確認哪一份是 canonical、另一份如何處置
（棄用前汲取內容合併，或兩邊本來就有不同定位需要並存並各自標明用途）。

## 建議下一步

1. 使用者確認：這兩份 `00-SNQ-wiki` 究竟是刻意雙寫，還是拆分後的意外分裂。
2. 若為意外分裂：比對兩邊 `inbox/` 檔名交集/差集，找出彼此獨有的筆記，合併到判定為 canonical
   的那一邊，再棄用另一邊（比照 item 5/18 的「先核對內容再決定」原則，不可逕自刪除）。
3. 若確認 canonical 位置，同步訂正使用者全域 `CLAUDE.md` 裡「個人 wiki 存放於 claude-skills repo」
   這句已知過期的路徑描述（該檔案是使用者私人設定檔，非本專案治理資產，訂正需使用者自己動手或
   明確口頭授權後才能代為修改）。

## 來源

2026-09-30 `/close-check-rumi`（本輪執行）核對個人 wiki 現行位置時，透過原生 `ssh`／`find`／
`git log` 直接查證 NAS 端目錄結構發現。
