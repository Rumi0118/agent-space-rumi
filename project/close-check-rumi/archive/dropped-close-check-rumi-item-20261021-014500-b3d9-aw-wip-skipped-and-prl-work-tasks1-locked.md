# agent-workspace 有他人 WIP 未同步，以及本機 prl-work/tasks1 被鎖無法移走

## 現象
1. NAS 端 `/home/jenkins/agent-workspace` 本輪 `git status --short` 有 11 筆未提交異動，全在 `synocam/synocam-web-ui-autotest/runtime/`（`round-20261017c/watchdog.log`、`round-20261018/watchdog.log` 為已追蹤檔的修改；`round-20261018c`、`round-20261019*`、`round-20261020c` 下的 `__pycache__`、`ci.pid`、`watchdog.log`、`synoci_run36.log`、`rc/` 為未追蹤）。歸屬為 synocam 自動測試 runner，判斷依據：路徑與 watchdog／ci.pid 檔名，且既有 item 記載該 runner 長期在跑。依規則一律不碰；本輪僅以 `git merge --ff-only origin/master` 快轉 NAS 工作樹至 78adc6bf（該 diff 不含這些路徑），三層 HEAD 一致，但該 repo 以「有他人 WIP，未完全同步」計。
2. 本機 `C:\ClaudeCode\prl-work\tasks1` 無法移動或刪除（mv 回 Permission denied，疑似有程序仍持有該目錄 handle，本輪 `prl.sh run` 的背景程序可能殘留），其餘 43 個檔案已移入 `C:\ClaudeCode\tmp\.trash\20261021\prl-work\`。整個 prl-work 的內容（含 gen2.py／check2.sh／asm.py 等轉換腳本與 prl 證據）已封存為 `agent-space-rumi/archived/reverify-convert-prl-work-archived-20261021.tar.gz`（commit 已發布），所以殘留目錄無保留價值。
3. 重驗方式見下方 block。

## 為什麼 agent 不能直接處理
1. 他人 runner 還在寫的檔案，commit／stash／checkout 都可能破壞其資料；是否已結束需看 runner 自己的狀態。
2. 目錄被鎖，hook 也擋遞迴強制刪除；本機不可確認是哪個程序持有。

## 建議下一步
- 確認 synocam runner 結束後，由該 session 自己 commit 這批 runtime 檔，或判定為可丟棄後處理。相關：[[dropped-close-check-rumi-item-20261019-173000-b2e5-agent-workspace-synocam-wip-skipped-and-nas-tree-lag]]。
- 重開機或結束殘留程序後，把 `C:\ClaudeCode\prl-work` 移入 `.trash`，並在 2026-10-28 後清 `.trash\20261021`。

```reverify
check: ls C:/ClaudeCode/prl-work/tasks1
still-true-if: exit0
manual: human judgement
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 實測 NAS `/home/jenkins/agent-workspace`、`/home/jenkins/agent-space-rumi` 的 `git status -sb` 皆為 `## master...origin/master`，無未提交異動、無未推 commit，item 記載的 NAS 他人 WIP／未推 commit／落後現象已不存在；`C:\ClaudeCode\prl-work` 已不存在（2026-10-25 `ls C:\ClaudeCode` 只剩 assets、tmp、work-script），tasks1 被鎖的現象已消失。
