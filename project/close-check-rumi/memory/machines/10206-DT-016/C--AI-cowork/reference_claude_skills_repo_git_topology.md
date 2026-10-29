---
name: reference-claude-skills-repo-git-topology
description: "【已退役 2026-10-02】claude-skills repo 已清空、使用者改用新四庫架構（agent-framework/agent-knowledge/agent-workspace/agent-space-rumi）；本檔僅存歷史對照，新四庫是乾淨的 origin/master 直接追蹤，沒有這類轉接拓樸問題"
metadata: 
  node_type: memory
  type: reference
  originSessionId: d1c721a4-86f3-43fc-ba83-647a8f0b3fc5
  modified: 2026-10-02T04:24:42.569Z
---

**2026-10-02 退役註記**：使用者已刪除本機 `claude-skills` clone，改用新架構——`/home/jenkins/agent-framework`、
`agent-knowledge`、`agent-workspace`、`agent-space-rumi` 四個獨立 repo。Jenkins host 上原本的
`/home/jenkins/claude-skills` 已確認清空至只剩 `.git`/`.gitignore`（內容已遷出，這個 repo 本身不再是
任何資產的 source of truth）。本檔下方記錄的「origin 轉接去哪個分支」整段爭議因此**完全失去現實意義**，
保留僅供「這類 git topology 地雷曾經發生過、未來若又遇到類似狀況可以參考排查手法」的歷史案例。

**新四庫的 git topology（2026-10-02 這次安裝時實測確認）**：Windows 本機 clone（`agent-framework`、
`agent-space-rumi`，透過各自的 install 流程建立）的 `origin` **直接**指向
`ssh://root@rumi725p.synology.me:23231/home/jenkins/<repo>`（Jenkins host 自己的工作副本），`master`
乾淨追蹤 `origin/master`，沒有舊 claude-skills 那種「本機分支名跟遠端轉接分支名不一致」或
「disconnected 佔位 `origin/master`」的問題。Jenkins host 這份 clone 本身如何對接 GitLab（`git.synology.inc`）
是另一層、本次未查證的拓樸，需要時另外確認，不要套用本檔舊結論外推。

**下方內容（2026-09-21 以前）維持原文不改，純歷史對照：**

---

**2026-09-21 更新：舊拓樸已失效，此記憶原內容（下方「舊版」段落）不再準確，僅供歷史對照。**

現況（2026-09-21 實測）：`/home/jenkins/claude-skills` 的 git 設定已變為
```
remote.origin.url = git@git.synology.inc:rumilu/claude-skills.git
branch.master.remote = origin
branch.master.merge = refs/heads/master
```
即 local `master` 現在**直接**追蹤、push 到遠端 `origin/master`，不再經由 `Rumi` 分支轉接。`git push origin`（不帶 refspec）即可正確送達。

**發現的矛盾，待使用者確認**：舊別名 URL `git@git.synology.inc:snq/agent-workspace.git`（先前記憶認定與 `rumilu/claude-skills.git` 是「GitLab 重新導向、同一個底層 repo」）用 `git ls-remote` 查詢，仍顯示 `Rumi`（落後正式 origin 2 個 commit）與 `SNQ-AI-Rumi`（本 session 誤建的分支）兩個分支，但這兩個分支完全**沒有**出現在 `rumilu/claude-skills.git` 的 ls-remote 結果中（該處只有 `master`）。這代表兩個 URL **可能已經不是同一個底層 repo**（或至少不再即時同步），先前「重新導向＝同一份資料」的假設需要使用者親自核實，不應再沿用。連帶地，先前交付使用者的「清理誤建 `SNQ-AI-Rumi` 分支」指令（對 `snq/agent-workspace.git` URL 下 `--delete`）是否仍有必要 / 是否打得到正確目標，也待確認。

**正確做法（2026-09-21 起）**：
- 動作前一律先跑 `git remote -v`、`git config --get branch.master.merge` 現查，不要憑本檔案或記憶假設。
- 目前 `git push origin`（不帶參數）即可正確送達 `rumilu/claude-skills.git` 的 `master`。

---

**舊版（2026-09-19，已確認過時，不再適用）**：
```
branch.master.merge = refs/heads/Rumi
remote.origin.push = refs/heads/master:refs/heads/Rumi
```
當時 local `master` 追蹤、push 的對象是遠端 `Rumi` 分支（經由 `snq/agent-workspace.git` 別名），`origin/master` 曾是無關的空殼佔位歷史。此結構已於 2026-09-21 前被改為直接指向 `rumilu/claude-skills.git` 的 `master`（改動時間點不明，非本 session 所為）。

見 [[reference-synology-git-backend-tool]]。
