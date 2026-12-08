---
original_date: 2026-12-08
---

# 新 session 一再「讀不到 git.synology.inc 的 repo」，也不知道要改用 synology-git-backend

## 目標

在 `/space-install` 階段解決，讓任何一台機器、任何一個新 session 都不再先試本機 clone git.synology.inc 而失敗，也不再繞過 synology-git-backend 手動 ssh push。

## 觀察到的現象（2026-12-08，agent-workspace `release/domotz_7-2-2` 建專案的 session）

1. 使用者給 `https://git.synology.inc/dpq/3rd-party-pkg-check`，session 在本機 Windows `git clone git@git.synology.inc:dpq/...`，失敗：`Host key verification failed`。最後改在 NAS clone 到 `/tmp/3rdcheck-ro` 才讀到。使用者表示「只要開啟新 session 就會犯」。
2. 本機補上 host key（`ssh -o StrictHostKeyChecking=accept-new -T git@git.synology.inc`）後，換成 `Permission denied (publickey)`：本機 `~/.ssh/id_ed25519` 沒註冊在 git.synology.inc。能直連 git.synology.inc 的只有 NAS（rumi725p，jenkins host）。backend 本來就是「本機 → NAS working tree → git.synology.inc」兩跳。
3. 同一個 session 對 agent-workspace 推了三次，都是在 NAS 上用 ssh 手動 `git pull --rebase && git push`，沒走 backend。這違反 backend SKILL.md「Do not work around a failed pull with a manual ssh git push」，也違反 memory 的「push 走 synology-git-backend」。內容事後用 `verify-published` 確認已在上游，沒有遺失。
4. session 查 backend 動作時用的是 memory 記的舊路徑 `~/.claude/scripts/synology-git-backend/`（v1.6.0，已退役不存在）。本機有 4 個 memory 還指向它（本機已於 2026-12-08 更正，其他機器未查）。
5. **已部署的 `skill/synology-git-backend/SKILL.md` frontmatter 壞掉**：檔案第 1、2 行是混進來的指令輸出，`---` 被擠到第 3 行：
   ```
   Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
    2 files changed, 41 insertions(+), 23 deletions(-)
   ---
   name: synology-git-backend
   ```
   上游 `origin/master`（`a0802f7`）也是這樣，由 `7710fac6`（2026-12-03，`fix(sgb): restore SKILL.md clobbered by dcd0365 ...`）帶入，推測是還原時把 ssh/git 的 stderr、stdout 一起寫進了檔案。結果是 Claude Code 的 skill 清單中，這個 skill 的描述變成 `Warning: Permanently added 'git.synology.inc' ...`，新 session 從描述看不出它能讀寫 NAS／git.synology.inc 的 repo，也就不會想到要載入它。
6. 次要：用 bash heredoc 寫 `-FileMapFile` 的 JSON 時，`C:\...` 的反斜線讓 backend 拒收（`not valid JSON`）。改用正斜線 `C:/...` 就通過。

## 機制缺口

- 第 5 點：space-verify／space-install 只檢查 junction 是否對應 manifest，不檢查部署出去的 `SKILL.md` frontmatter 是否完整，壞掉也是綠的。
- 第 1、2 點：「git.synology.inc 上的其他 repo 一律在 NAS clone、再用 backend `list`／`read`／`grep`／`log` 讀」這條規則只寫在本機的 auto-memory（`feedback_read_git_synology_inc_via_nas.md`）。memory 只存在單一機器，另外三台機器與 backend skill 本身都沒有記載。
- 第 4 點：多台機器的 memory 不會跟著 skill 升版，舊路徑一直留著。
- backend 沒有「把 git.synology.inc 的外部 repo 唯讀 clone 到 NAS」的動作，這一步只能手動 ssh。

## 讓問題不再出現的方向

1. 修掉 `skill/synology-git-backend/SKILL.md` 前兩行污染，讓檔案從 `---` 開始；走 backend 發布。
2. space-verify／space-install 加一項檢查：manifest 內每個 `type: skill` 的部署目標 `SKILL.md`，第 1 行必須是 `---`，frontmatter 必須有 `name`、`description`，而且 description 不可以是 `Warning:` 這類指令輸出。不符就判紅並列出檔名。
3. 把「本機不直連 git.synology.inc；外部 repo 先在 NAS clone、再用 backend 讀」寫進 backend `SKILL.md`（description 或 Capabilities），讓它跟著 space-install 部署到每台機器，不只靠單機 memory。
4. 在 backend `SKILL.md` 寫明 `-FileMapFile` 的 JSON 路徑要用正斜線（或寫成跳脫後的反斜線）。

## 待裁決

- 方向 3 寫進 backend 的 SKILL.md 還是 README.md？backend 的 SPEC（`Synology-git-backend-SPEC.md`）是否也要一起補？已試：本機 memory 已補，只對本機有效；出處：使用者 2026-12-08「目標是讓這個問題不要在發生」。
- 要不要替 backend 新增「外部 repo 唯讀 clone 到 NAS `/tmp`」的動作（含清理），取代手動 ssh？這屬於 backend 本身的改版，可能要轉 backend 的維護專案。
- 其他三台機器 memory 裡的 `~/.claude/scripts/synology-git-backend/` 舊路徑，是交給 `/memory-consolidate` 處理，還是由 space-install 檢查？

## State Tracker

| 日期 | 狀態 | 說明 |
|---|---|---|
| 2026-12-08 | pending | 使用者指示記錄到 space-install，在 space-install 時解決；本機 memory 已補 `feedback_read_git_synology_inc_via_nas.md`，並更正 4 個舊路徑 memory |

## 驗收

1. 上游 `skill/synology-git-backend/SKILL.md` 第 1 行是 `---`；新 session 的 skill 清單中，synology-git-backend 的描述是正常文字，不是 `Warning: ...`。
2. 故意讓某個部署的 `SKILL.md` 第 1 行不是 `---`，`/space-verify` 判紅並指出該檔；改回後轉綠。
3. backend 的 SKILL.md（或裁決後的位置）寫有「外部 repo 經 NAS 讀」的做法。在沒有該 memory 的機器上開新 session、給一個 git.synology.inc 網址，session 直接走 NAS＋backend，不先試本機 clone。
