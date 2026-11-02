# agent-framework 的 local-ai-delegate v0.10.0 改動被收進本機 wip 分支，NAS 工作樹同時有他人的 v0.9.7 未提交改動，兩份都未發布

## 現象

2026-11-03 02:13 執行 `/close-check-rumi`（接續 `/framework-install` 被 DIRTY 拒絕的 session）：

- 本機 clone `C:\Users\Synology\.claude\agent-framework` 已乾淨：HEAD=`07b8c8e`、與 NAS 及上游一致，`sync-status.ps1` 回 `OK`，`/framework-verify` 部署層 45/45 `OK`。`/framework-install` 本輪沒有需要補的部署項目。
- 原本 6 個未發布的 `skills/local-ai-delegate/` 修改（README.md、SKILL.md、USER-PROMPT.md、config/defaults.env、script/setup.sh、tests/lib/setup-offline.sh；v0.10.0 草稿：setup smoke 改用 `runner: ollama`、`DELEGATE_MODELS` 只列 opencode 免費模型）已不在工作區，內容保存在**本機未推送**的分支 `wip/local-ai-delegate-v0100-20261103`（2026-11-03 01:53 建立）。上游 master 仍是 v0.9.6，`defaults.env` 的 `DELEGATE_MODELS=opencode/big-pickle`。
- NAS 工作樹 `/home/jenkins/agent-framework`（HEAD=`07b8c8e`）有另一個 session 於 02:08 寫入的 3 個未提交改動：`SKILL.md`（version v0.9.6→v0.9.7、`DELEGATE_MODELS` 說明）、`USER-PROMPT.md`（加 2026-10-30、2026-11-03 使用者原話）、`config/defaults.env`（改 `DELEGATE_MODELS`）。mtime 距本次檢查僅 5 分鐘，視為仍在進行中的他人 WIP，本輪未碰。
- 本 session 先前的「備份 patch → 還原 → ff-pull」與「強制發布會覆蓋上游 v0.9.6」兩條路線，因 clone 已被整理乾淨而不需再執行；也沒有任何東西被 force 發布。

```reverify
check: nas git -C /home/jenkins/agent-framework log origin/master --oneline -S"version: v0.9.7" -- skills/local-ai-delegate/SKILL.md
still-true-if: empty
```

## 為什麼 agent 不能直接處理

- NAS 工作樹的 v0.9.7 改動屬於另一個進行中的 session（`git-fix` 與收尾規則：他人併發未提交內容一律不碰，判不準視為還在寫）；現在去提交或備份會與它撞車。
- local-ai-delegate 是受治理資產，改動要走 `/asset-set` + `/execute-division`，不能由收尾流程直接 commit／發布 wip 分支內容。
- wip 分支內容（v0.10.0）與 NAS 上的 v0.9.7 是同一主題的兩份不同草稿，先採哪一份、版本號怎麼排（v0.9.7 或 v0.10.0）是需要價值裁示的取捨。

## 建議下一步

1. 等 NAS 上 v0.9.7 的 session 結束（`git -C /home/jenkins/agent-framework status --porcelain` 乾淨，或該 session 已提交），先看它是否已把改動發布到上游；已發布則上面的 reverify 變成不成立，可封存本 item 與 `0514`、`f7a3`、`1d03` 三個同主題舊 item。
2. 若上游仍是 v0.9.6，比對 `git -C C:/Users/Synology/.claude/agent-framework diff master..wip/local-ai-delegate-v0100-20261103 -- skills/local-ai-delegate` 與 NAS 上的 v0.9.7 改動，決定保留哪份（建議以較新的 v0.9.7 為主，只補 wip 分支多出的 setup.sh／README／tests 部分），走 `/asset-set` + `/execute-division` 發布。
3. 發布後本機 clone `pull --ff-only`，重跑 `/framework-verify` 回 `OK`，再刪除本機 `wip/local-ai-delegate-v0100-20261103` 分支。

相關：`[[close-check-rumi-item-20261030-112928-0514-local-ai-delegate-v0100-unpublished-framework-clone-dirty]]`、`[[close-check-rumi-item-20261031-135200-f7a3-fw-local-clone-dirty-local-ai-delegate-v0100-uncommitted]]`、`[[close-check-rumi-item-20261103-002001-1d03-f7a3-reverify-resolved-but-local-ai-delegate-patch-unpublished]]`
