# 本機 agent-framework clone 有 peer session 的 project-run-local 未提交改動、NAS space-rumi 有 reverify pyc 未追蹤檔

## 現象
1. 本機 `C:\Users\Synology\.claude\agent-framework` 執行 `/framework-verify` 的同步層回報 `DIRTY`（HEAD 與 origin 同為 e910364，沒有落後）。未提交項目：`commands/project-run-local.md`、`skills/project-run-local/README.md`、`skills/project-run-local/SKILL.md`（version v0.4.0 改 v0.5.0，新增「Independent final check」段）、`skills/project-run-local/USER-PROMPT.md`（追加 2026-10-21 使用者原話）為已追蹤檔的修改；`skills/project-run-local/tests/self/test-16-independent-final-check.ps1`、`skills/token-saving-check/script/__pycache__/` 為未追蹤。最後修改時間 2026-10-21 10:04～10:06，執行本步驟時為 10:09，判斷依據：USER-PROMPT 追加的內容指明是 token-saving item `todo-project-run-local-command` 的 2026-10-21 補記，用 /asset-set + /execute-division 替 /project-run-local 補 SPEC 第 7 步，歸屬另一個正在進行的 session。依規則一律不碰，所以本輪未執行 `/framework-install`（DIRTY 時 install 也會拒絕）；deploy 層未檢查（同步層非 OK 時短路）；本輪開頭 SessionStart 已顯示 `project-run-command:MISMATCH`，應與這批改動有關。
2. NAS `/home/jenkins/agent-space-rumi` 有一個未追蹤檔 `skill/close-check-rumi-scan/script/__pycache__/reverify.cpython-311.pyc`（2026-10-21 10:00 產生），來源是有人在 NAS 上直接跑 reverify.py。不是本 session 產生，不在版控，本機 `/space-verify` 同步層（本機 clone）判 OK，不受影響；但之後 NAS 端 publish 帶 `-Paths` 時可能被 noise guard 擋下。
3. 重驗方式見下方 block。

## 為什麼 agent 不能直接處理
1. 第 1 項是另一個 session 還在寫的治理資產（SKILL.md／README.md／USER-PROMPT.md），commit、stash、checkout、reset 都可能破壞它的工作，也不能確認內容完整。
2. 第 2 項是來源不明的建置副產物，刪除遞迴目錄會被 hook 擋，而且無法確認是否有程序仍在使用。

## 建議下一步
- 等 project-run-local v0.5.0 那個 session 完成並發布後，再跑 `/framework-verify`，若落後就 `/framework-install`；確認 `skills/token-saving-check/script/__pycache__/` 是否該加進 `.gitignore`。
- NAS 的 pyc 在無人使用時移到 NAS 端 trash，或把 `__pycache__/` 加進 agent-space-rumi 的 `.gitignore`（需走治理流程）。相關：[[dropped-close-check-rumi-item-20261021-014500-b3d9-aw-wip-skipped-and-prl-work-tasks1-locked]]。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework status --porcelain
still-true-if: nonempty
manual: confirm the peer session that edits project-run-local has finished
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 實測：`C:\Users\Synology\.claude\agent-framework` `git status -sb` 為 `## master...origin/master` 無異動、無 stash；NAS agent-space-rumi 無未追蹤 pyc（status 乾淨）。兩個現象皆已消失。
