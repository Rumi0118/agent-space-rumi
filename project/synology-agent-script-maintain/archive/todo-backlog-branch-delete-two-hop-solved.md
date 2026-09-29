---
source: STATE.md
source_heading: "待辦 (sub-item: lines 326-342)"
original_date: n/a
status: done
---

- [x] **分支刪除也是兩跳，`push origin --delete` 只清第二跳——已解決（2026-09-04，`07-plans/synology-git-backend-upload-reliability/` Contract）**：`03-skills/tools/synology-git-backend/` 與 `06-utils/claude-tools/` 兩個 git 管控部署點新增 `delete-branch` 動作，一次呼叫依序執行 `git push -UpstreamRemote --delete <branch>`（第二跳）與 `git branch -d <branch>`（第一跳，未合併會失敗），並印出提醒要求呼叫端自己的開發機另跑 `git fetch --prune`。本機非 git 管控的 work-script 副本刻意不補這個動作（該副本範圍限定在 publish 可靠度相關能力，delete-branch 非其消費場景）。詳見該 Contract 的 Evidence 段落。

  與上一條同源。2026-08-30 實際踩到：`handoff/agent-install-20260829` 合回 master 後，在 jenkins host
  上跑 `git push origin --delete <branch>` 刪掉了 **git.synology.inc** 上的分支，但 **jenkins host
  自己的本地分支還在**。而開發機的 `origin` 指的正是 jenkins host，所以下次 `git fetch` 又把它
  拉回來，看起來像「刪不掉」。

  正確做法是兩跳各刪一次：

  ```
  ssh jenkins 'cd <repo> && git push origin --delete <branch>'   # 第二跳
  ssh jenkins 'cd <repo> && git branch -d <branch>'              # 第一跳（-d 會檢查已合併）
  git fetch origin --prune                                        # 開發機清 remote-tracking ref
  ```

  **修法**：backend 補一個 `delete-branch` 動作，一次處理兩跳並在刪前用 `git branch --merged`
  檢查；或至少寫進 SKILL.md 的操作慣例。
