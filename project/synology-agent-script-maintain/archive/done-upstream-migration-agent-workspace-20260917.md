---
source: STATE.md
source_heading: "2026-09-17 上游遷移：`claude-skills` 真上游從 `rumilu/claude-skills.git` 改為 `snq/agent-workspace.git` 的 `Rumi` branch"
original_date: 2026-09-17
status: done
---

## 2026-09-17 上游遷移：`claude-skills` 真上游從 `rumilu/claude-skills.git` 改為 `snq/agent-workspace.git` 的 `Rumi` branch

**來源**：使用者直接指示（非 `/project-run`）：「`/home/jenkins/claude-skills` 這一個我想要把它的內容改更新到 `git@git.synology.inc:snq/agent-workspace.git` 的 Rumi branch」，經多輪 `AskUserQuestion` 釐清後確認為**一次性、單向的完整遷移**——使用者原話：「移轉過去，往後會在 agent-workspace 處理，claude-skill 應該就不更新了」；執行地點選定「在 Jenkins 中介主機上（伺服器端）」；並要求「一併更新所有下游參考」。

**架構背景（本次確認的兩跳鏈）**：

```
各機器 clone → origin = ssh://root@rumi725p.synology.me:23231/home/jenkins/claude-skills   [hop 1，本次不變]
Jenkins 主機工作副本 /home/jenkins/claude-skills → origin = git@git.synology.inc:...        [hop 2，本次遷移對象]
```

各機器只碰 hop 1（路徑、host、port 皆不變），本次遷移**只動 hop 2**——Jenkins 主機那份工作副本自己的 `origin` remote 設定。已確認 `synology-git-backend.ps1` 的 `git pull --rebase origin`／`git push origin` 呼叫皆無 hardcode branch 名稱，因此不需要改一行 script 程式碼，各機器端也零改動。

**實際執行步驟與結果**（皆在 `/home/jenkins/claude-skills` 上以原生 ssh 執行，唯讀確認後才動手）：

1. 遷移前 `origin` = `git@git.synology.inc:rumilu/claude-skills.git`，本地 `HEAD` = `6fc89073e112a1b3cd3f18bc2729a9f373ca78c1`（工作樹乾淨）。
2. 新增暫時 remote `agent-workspace-migrate` → `git@git.synology.inc:snq/agent-workspace.git`，執行 `git push agent-workspace-migrate master:Rumi`——GitLab 回報 `* [new branch] master -> Rumi`（全新分支，帶完整既有歷史）。
3. `git ls-remote agent-workspace-migrate refs/heads/Rumi` 核對 SHA 為 `6fc89073e112a1b3cd3f18bc2729a9f373ca78c1`，與本地 `HEAD` 完全一致。
4. 移除暫時 remote；`git remote set-url origin git@git.synology.inc:snq/agent-workspace.git`；設定 `git config branch.master.merge refs/heads/Rumi`、`git config remote.origin.push refs/heads/master:refs/heads/Rumi`——讓既有的、不帶參數的 `git pull --rebase origin`／`git push origin` 呼叫自動對應到 `Rumi`，不動 `push.default` 全域設定，也不改本地 branch 名稱（本地仍叫 `master`，只有這個 repo 的設定知道遠端對應的是 `Rumi`）。
5. 遷移後 `git remote -v` 確認 `origin` 已完全指向 `git@git.synology.inc:snq/agent-workspace.git`（fetch/push 皆是）。

**下游參照更新範圍**（本則記錄本身即是一例端到端驗證：透過 `synology-git-backend.ps1 -Action write`+`publish` 寫入本檔案，若 push 成功且落地在 `Rumi` branch，即證明既有工具鏈在遷移後仍正常運作）：
- 更新對象：現行操作指引類文件（`01-intro/01-git-setup/README.md`、`06-utils/desktop-tools/skill-sync/USER-PROMPT.md`、`03-skills/execution/asset-set/USER-PROMPT.md`、`project-running-maintain/STATE.md` 存取工具說明、`synocam-web-ui-autotest` 的 PROJECT.md／outline.md）與本機記憶 `reference_synology_git_connection.md`。
- 明確不動：所有 `07-plans/*`、`00-SNQ-wiki-Rumi/inbox/*`／`wiki/summary/*`、`02-project/one-shot/(done)*` 與 `local-only/` 凍結快照——這些是 Contract 稽核軌跡，記載的是遷移前的歷史事實，改了會破壞可追溯性。
- 已識別但本次不處理：`permission-lifecycle` hook 對 `rumilu/claude-skills` 的專屬豁免規則（`SKILL.md`／`CHANGELOG.md`／hook script）——遷移後這條規則不會再被觸發，屬良性死代碼，列為後續待辦，不在本次範圍內修改。

**disposition**：**已完成**。

- Jenkins 主機端 remote 遷移：完成，本則記錄第一次 publish（commit `33b7bee`）即為端到端驗證，成功推上 `snq/agent-workspace.git` 的 `Rumi` branch。
- 下游文件更新（commit `1f443f7`）：`01-intro/01-git-setup/README.md`、`02-project/repeatable/asset-maintain/project-running-maintain/STATE.md`、`synocam-web-ui-autotest/agent/PROJECT.md`、`synocam-web-ui-autotest/plan/outline.md` 四份現行指引文件已更新；本機記憶 `reference_synology_git_connection.md` 已同步更新。
- **執行中發現並修正的規劃誤判**：原計畫誤把 `06-utils/desktop-tools/skill-sync/USER-PROMPT.md`、`03-skills/execution/asset-set/USER-PROMPT.md` 兩份檔案列為「現行指引」而打算更新——實際確認後，這兩份是「使用者逐字語錄，新到舊」的歷史引用記錄（`USER-PROMPT.md` 命名慣例本身即代表逐字保留使用者原話），修改會竄改歷史真實性，性質上等同 `07-plans`/wiki 歷史記錄，**已撤回編輯、維持原樣不動**。
- `permission-lifecycle` hook 對 `rumilu/claude-skills` 的專屬豁免規則：已識別但本次不處理，遷移後屬良性死代碼，列為後續待辦。
- 最終驗證（遷移完成後）：Jenkins 主機本地 `HEAD` = `git ls-remote origin refs/heads/Rumi` = `1f443f79d982adce7748cd904d34f3f3ca83d221`，工作樹乾淨；`git ls-remote git@git.synology.inc:rumilu/claude-skills.git refs/heads/master` 仍停留在遷移前的 `6fc89073e112a1b3cd3f18bc2729a9f373ca78c1`，確認舊 repo 未再被更新。

**Priority**：High（影響全體開發機器共用的 git 上游基礎設施，且為使用者明確要求的單向、不可逆的作業切換）。

---

