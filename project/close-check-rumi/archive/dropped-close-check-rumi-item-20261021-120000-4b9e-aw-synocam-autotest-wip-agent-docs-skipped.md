# agent-workspace 有 synocam-web-ui-autotest 他人 WIP（17 檔）未同步

## 現象
NAS 端 `/home/jenkins/agent-workspace` 本輪（2026-10-21）`nas-rev-sync` 回報 dirty，17 筆未提交異動全在 `synocam/synocam-web-ui-autotest/`：`agent/AGENT.md`、`agent/DECISION.md`、`agent/LESSONS.md`、`agent/PROJECT.md` 等 agent 文件的修改，以及 `runtime/round-20261017c/watchdog.log` 等 runtime 檔。HEAD `d027bf16` 與上游一致（ahead 0／behind 0），其餘三個 repo 三層一致且乾淨。本 session 只發布了自己的 3 個路徑（token-saving 案），未動這批檔案。本輪無法取得這些檔案的 mtime（backend 無對應 action），歸屬判斷只能靠 git log 與 item 對照：此為先前多輪相同模式（見 [[dropped-close-check-rumi-item-20261021-014500-b3d9-aw-wip-skipped-and-prl-work-tasks1-locked]]）。

## 為什麼 agent 不能直接處理
agent/*.md 屬 synocam 測試 runner 自己維護的決策與教訓文件，是否為完整寫入、是否還在被 runner 修改無法從本 session 判斷；依「他人併發未提交內容一律不碰」，commit／stash／checkout 都可能破壞其資料。

## 建議下一步
- synocam runner 結束後由該 session 自行 commit 這批檔案（agent/*.md 內容需由作者確認），或判定 runtime 檔為可丟棄再處理。
- 下輪 close-check-rumi 先看 `git status` 是否仍有這批檔案；若已消失本 item 可封存。

```reverify
manual: human judgement
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 實測 NAS `/home/jenkins/agent-workspace`、`/home/jenkins/agent-space-rumi` 的 `git status -sb` 皆為 `## master...origin/master`，無未提交異動、無未推 commit，item 記載的 NAS 他人 WIP／未推 commit／落後現象已不存在。
