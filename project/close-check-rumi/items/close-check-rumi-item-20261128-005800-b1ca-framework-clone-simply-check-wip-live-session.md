# agent-framework 本機 clone 有進行中 session 的 simply-check WIP，落後上游 2 個 commit，本輪未對齊

## 現象

2026-11-28 00:50～00:58 /close-check-rumi 步驟 3～4（電腦 10202-DT-007）：

- `~/.claude/agent-framework` 在 master，HEAD `79d1c5e`，對 origin/master（`ecbb3e7`）behind 2（上游 `14c76d4`「simply-check v1.3.0: add direction "guide instead of one more block"」、`ecbb3e7`）。
- 未提交修改：`skills/simply-check/README.md`、`SKILL.md`、`USER-PROMPT.md`、`tests/self/cov-simply-0.ps1`；未追蹤：`skills/simply-check/tests/self/cov-simply-1.ps1`～`cov-simply-6.ps1`。
- 這些檔案屬於執行中的 session「Block direction guide check」（`local_1ef81385-dcb6-41e3-ac94-510277a3cda8`，model sonnet）；該 session 在 00:49、00:55 都還在動作（正在跑 Bash），處理的是 agent-workspace item e92d2fa0（simply-check「以引導取代封堵」）。
- `git-sync-branches` agent-framework：`mismatch_count 1`，master `clone-checked-out-behind-nas`（clone 79d1c5e，NAS／上游 ecbb3e7）。
- `/framework-verify`：sync=`DIRTY`、upstream=`UPSTREAM_OK behind=0`；因 DIRTY，部署項目逐項檢查依規則略過。
- 另：clone 有兩個舊 stash（`stash@{0}` local-queue v0.4.1、`stash@{1}` local-queue v0.4.0），非本輪產生。
- NAS 與上游兩層已一致（ecbb3e7），只有本機 clone 一層未對齊。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework status --porcelain -- skills/simply-check
still-true-if: contains simply-check
```

## 為什麼 agent 不能直接處理

git-fix 對本機 WIP 的做法是 `git-snapshot-backup -Align`（備份到 `backup/pre-sync-*-clone` 後清空工作樹再 ff）。該 session 在本輪檢查的同一分鐘內仍在寫這些檔案，對齊會把它正在編輯的工作樹抽走，使它之後在舊基底上繼續寫或重建檔案，造成衝突或重工；判斷它何時寫完、WIP 是否已經發布成 14c76d4，需要等該 session 結束後才能確定。同類前例見 [[close-check-rumi-item-20261126-153001-4a1c-framework-clone-held-by-live-session]]。

## 建議下一步

1. 確認 session `local_1ef81385-dcb6-41e3-ac94-510277a3cda8` 已結束（`get_session` 的 isRunning 為 false，或其最後回報已發布 simply-check）。
2. 比對 clone WIP 與 origin/master：`git -C ~/.claude/agent-framework diff origin/master -- skills/simply-check`；未追蹤檔用 `git show origin/master:<path>` 比對。內容已在上游 → 移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\` 後 `git-sync-ff`；有上游沒有的內容 → `git-snapshot-backup -Align`，再 `git-sync-ff`，把備份分支名與檔案清單補記到本 item。
3. 跑 `git-sync-branches -RepoName agent-framework ... -PruneStale`，確認 missing_count、mismatch_count 皆為 0；再跑 `/framework-verify` 確認 sync=OK、部署項目全 OK。
4. 兩個舊 stash 另行判斷內容是否已在上游（local-queue v0.4.x 已發布則可捨棄）。
