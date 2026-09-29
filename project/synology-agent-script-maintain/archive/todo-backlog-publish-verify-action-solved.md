---
source: STATE.md
source_heading: "待辦 (sub-item: lines 304-324)"
original_date: n/a
status: done
---

- [x] **發布驗證封裝成動作：`publish` 自帶第二跳確認，或新增 `verify-published`——已解決（2026-09-04，`07-plans/synology-git-backend-upload-reliability/` Contract）**：三個部署點（03-skills/06-utils/本機 work-script 副本）皆新增獨立的 `verify-published` 動作，在 jenkins host 上直接比對本地 HEAD 與對真上游（`-UpstreamRemote`，預設 `origin`）的 `git ls-remote` 結果，不一致或無法讀取即非零 exit。已用正反兩面真實案例驗證：正常情況下三個部署點皆回報兩跳一致（exit 0）；刻意指向不存在的 remote 名稱模擬第二跳失敗，三處皆正確非零 exit、不再誤報成功。詳見該 Contract 的 Evidence 段落。

  這條 repo 是**兩跳**：本機 clone → `rumi725p:/home/jenkins/claude-skills`（第一跳）→
  `git@git.synology.inc:rumilu/claude-skills.git`（第二跳，真上游）。

  **exit code 兩個方向都不可信**，2026-08-30 雙向各實際踩到一次：

  - `publish` 回 **exit 0** 並印出 commit，但第二跳沒推成功，真上游仍停在舊 tip
    （第一跳 commit 成立、push 那步沒發生）。若信 exit 0，材料會停在中繼機而回報「已發布」。
  - 另一 session 的 `publish` 回 **exit 1**（第一跳 commit 成功，但 `pull --rebase` 被別人的
    未 staged 變更擋住），實際上該 commit 已經成立。若信 exit 1，會重推一次造成重複。

  同理，開發機上的 `git ls-remote origin` **只證明第一跳**——第二跳若失敗，第一跳仍有該 commit、
  `ls-remote` 照樣回同一個 hash，產生假 PASS。

  唯一可信的驗證是在 jenkins host 上跑 `git ls-remote origin master`，或看 backend publish 輸出裡
  `To git.synology.inc:...` 那一行。本輪為此手打同一段 ssh 約 12 次。

  **修法**：`publish` 成功路徑最後自動做第二跳確認並把結果納入 exit code；或新增獨立的
  `verify-published` 動作供事後查核。**判斷完成的方法**：故意讓第二跳失敗（例如暫時斷開
  jenkins host 對 git.synology.inc 的存取），確認 `publish` 不再回 0。
