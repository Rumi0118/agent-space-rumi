# agent-workspace／agent-knowledge 的 commit/push 路徑沒有預設好，session 做完專案文件修改會卡在「怎麼發布」

來源：2026-12-02 DP#7623／DP#7624 驗證內容確認 session。要把作法記進 `agent-workspace/svs/surveillance-device-pack-camera-verify`（README／SPEC／USER-PROMPT）與 `agent-knowledge/synology-office/synoagentcli`（SKILL／USER-PROMPT）後，session 不知道該用 `synology-git-backend` 的哪個 action 發布，也不確定 agent-knowledge 該怎麼發布，只能回頭問使用者。

使用者原話（2026-12-02）：
> 這個問題要記錄到 /home/jenkins/agent-space-rumi/project/space-install 或者 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain 這邊處理 應該要用 synology-git-backend 處理，機制應該在 space-install 就處理好不要害你踩雷

現象：`synology-git-backend.ps1 -Action describe` 沒有列出 commit/push 的用法；`Synology-git-backend-SPEC.md` §4 有 action 選擇表（單檔 `write-commit`、多檔 `push-files`、NAS 既有變更 `publish -Paths`），但 session 載入的 SKILL／describe 沒帶這張表，新 session 看不到。

要做：讓「專案文件改完後怎麼發布」成為 install 後 session 直接可得的預設動作，不必詢問使用者：(a) `describe` 或 SKILL 開頭帶出 SPEC §4 的 action 選擇表；(b) `space-install` 部署時確保 agent-workspace／agent-knowledge 的發布路徑（action 與 `-BaseCommit` 用法）可被 session 讀到；(c) 確認 agent-knowledge 是否同樣走 backend，並寫明。
驗收：另開一個全新 session，只給「把這段改進 agent-workspace 某專案並發布」，不需詢問即可選對 action 完成 push。

範圍外：不新增限制 agent 的 hook 或攔截（動機是「找不到路」，不是「故意違規」）。

## 2026-12-02 補充（實際踩到的雷）

本機 `~/.claude/scripts/synology-git-backend/synology-git-backend.ps1` 是 v1.6.0（SPEC 已是 v2.x，沒有 `push-files`／`write-commit`／`nas-commit-native`）。在 Git Bash 呼叫時，`-RemoteRoot /home/jenkins/...` 會被轉成 `C:/Program Files/Git/home/...`，失敗訊息是 `cd: too many arguments`；呼叫前 `export MSYS_NO_PATHCONV=1` 即可。已用 `-Action publish -Paths <逗號分隔> -Message <msg> -RemoteHost rumi725p.synology.me -Port 23231 -SshKey ~/.ssh/id_ed25519 -RemoteRoot /home/jenkins/<repo>` 成功發布 agent-workspace 與 agent-space-rumi。agent-knowledge 的發布方式仍未確認，尚未發布。
