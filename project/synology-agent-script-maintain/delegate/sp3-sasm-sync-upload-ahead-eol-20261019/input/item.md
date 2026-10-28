## `sync-upload-ahead` 不處理行尾：本機 `core.autocrlf=true` 時，上傳的檔案以 CRLF 進 NAS 倉庫，整檔變成差異

**現象**：2026-10-19 發布 agent-framework 的 asset-set 變更時，本機工作 clone 因 `core.autocrlf=true` 把檔案轉成 CRLF，`sync-upload-ahead` 用 scp 原樣上傳，NAS 端 commit `601ca62` 讓 `skills/asset-set/SKILL.md` 顯示 823 行差異（實際只改 13 行）。倉庫的 blob 慣例是 LF（`USER-PROMPT.md` 例外，原本就是 CRLF）。事後靠手動把檔案轉回 LF 再各發一次修正（`04de450`、`bd2cd93`），歷史多了兩個修正 commit。腳本沒有任何警告。

重驗方式：`ssh -p 23231 root@rumi725p.synology.me 'cd /home/jenkins/agent-framework && git show --stat 601ca62 | tail -8'` 仍顯示 `SKILL.md` 數百行差異；以及 `grep -n -i 'crlf\|eol\|line ending' ~/.claude/skills/synology-git-backend/script/synology-git-backend.ps1` 仍找不到 `sync-upload-ahead` 路徑上的行尾檢查。

**為什麼 agent 不能直接處理**：要改的是 `synology-git-backend` 的行為（上傳前比對遠端 blob 的行尾、或在行尾與遠端慣例不同時拒絕或警告）。這是共用治理工具，改它有取捨：自動轉行尾可能破壞刻意使用 CRLF 的檔案（如 `USER-PROMPT.md`），所以要使用者決定是「警告」、「拒絕」還是「自動依遠端現有行尾轉換」。

**建議下一步**：在 `sync-upload-ahead` 的 baseline 預檢階段，對每個既有檔案比較「遠端 blob 是否含 CR」與「本機檔案是否含 CR」，不一致時先拒絕並列出檔案（零副作用，與現有預檢一致）；新檔案沿用同目錄檔案的慣例或警告。先加預檢拒絕，不做自動轉換。

## 合併（2026-10-28，/auto-project-run 第 15 輪）

以下 item 與本項為同一機制缺口，修好本項就一起解決，併入本項處理：

- [merged-aw-local-clone-autocrlf-pushes-crlf-into-lf-files](../archive/merged-aw-local-clone-autocrlf-pushes-crlf-into-lf-files.md)：agent-workspace 本機 clone autocrlf 把 CRLF 推進 LF 檔：sync-upload-ahead 比對上游 blob 行尾，拒絕或正規化
- [merged-backlog-backend-roundtrip-breaks-newline](../archive/merged-backlog-backend-roundtrip-breaks-newline.md)：backend 讀改寫來回破壞換行：同一行尾比對處理，不另開 read-edit-write 動作

