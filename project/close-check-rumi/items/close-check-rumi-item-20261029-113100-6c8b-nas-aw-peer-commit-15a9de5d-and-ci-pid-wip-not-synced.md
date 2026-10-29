# NAS 端 agent-workspace 比上游多 1 個他 session 的 commit，且有 synocam 未追蹤 WIP，本輪未同步

## 現象

2026-10-29 /close-check-rumi 步驟 2：NAS `/home/jenkins/agent-workspace` 的 `git status -sb` 顯示 ahead 1（commit `15a9de5d`，屬於另一個併發 session），工作區另有 synocam `runtime/round-*/ci.pid` 等未追蹤檔案。這兩者都不是本 session 寫的，歸屬他 session 且可能仍在寫入，依「他人併發未提交內容一律不碰」本輪不 commit、不 push、不 pull --rebase。該 repo 本輪以「有他人 WIP，未完全同步」計。

相關既有待辦：[[close-check-rumi-item-20261029-094500-a8c2-aw-nas-7-ci-pid-untracked-no-process-running]]（同一批 ci.pid 檔案）。

```reverify
check: nas git -C /home/jenkins/agent-workspace status -sb
still-true-if: contains ahead
```

## 為什麼 agent 不能直接處理

15a9de5d 與未追蹤檔案的作者 session 是否已結束無法從 git log 判定；半寫入的 WIP 若被 commit 或 push 會把不完整內容發布到上游。

## 建議下一步

確認作者 session 已結束後，在 NAS 端用 `git commit --only -- <路徑>` 只提交確認完整的檔案並 push 15a9de5d；`ci.pid` 這類執行期檔案若沒有對應程序，依 a8c2 處理（加入忽略或清除）。
