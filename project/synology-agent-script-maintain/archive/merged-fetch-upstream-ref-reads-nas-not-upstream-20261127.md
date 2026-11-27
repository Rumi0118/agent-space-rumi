# fetch-upstream-ref 在 origin 指向 NAS 的 clone 上取到的是 NAS 主樹，不是上游 git.synology.inc，名稱誤導、導致誤判「發布被覆蓋」

## 現象

- 2026-11-27 /close-check-rumi 收尾時，要確認 agent-workspace 的發布 commit 924967b1 還在不在上游。
- 做法是對暫存 clone `~/.claude/tmp/apr-ts-20261127` 跑 `synology-git-backend -Action fetch-upstream-ref -LocalRepo <clone> -BranchName master`。
  - 得到 `refs/sgb/upstream/origin/master` = 0b418e54。
  - 0b418e54 不含 924967b1，因此判定「上游被其他 session 從舊 base 覆蓋、924967b1 遺失」。
  - 接著花了 31 次 `read -Ref` 讀回檔案準備重發布。
- 實際上，該 clone 的 `origin` 是 NAS 主樹（`ssh://root@rumi725p.synology.me:23231/...`）。
  - 0b418e54 是 NAS 主樹 HEAD。
  - 真正的上游 tip 是 36781893，`verify-published -Commit 924967b1` 回報它在 origin/master。
- 當時 NAS 主樹與上游互相分歧，ahead 4／behind 4。`fetch-upstream-ref` 的名稱與輸出都寫「upstream」，但取的是 clone 的 origin。
- 機械判斷「某 commit 是否在上游」，正確動作是 `verify-published -Commit <sha>`。
  - 它會同時印出 `Main tree (jenkins host) HEAD` 與 `upstream (origin) tip`。

```reverify
manual: 需讀 synology-git-backend 的 fetch-upstream-ref 實作，確認是否已改為抓 git.synology.inc，或輸出已標明來源層（NAS／上游）
```

## 為什麼 agent 不能直接處理

- 修改 `fetch-upstream-ref` 的行為或輸出文字，屬 synology-git-backend 的版本變更。
- 要走本專案的 SPEC／測試流程，收尾時不能順手改。
- 收尾規則明定「加入待辦」與「動手解決」是兩件事，後者需使用者另外裁示。

## 建議下一步

- 二選一：
  - 讓 `fetch-upstream-ref` 的輸出標明實際來源的 URL 與層級（NAS 主樹或上游）。
  - 或新增選項，經 NAS 直接取 git.synology.inc 的 tip。
- 在 SKILL.md 的 Action selection 表加一列：「判斷某 commit 是否在上游」→ `verify-published -Commit`，不用 `fetch-upstream-ref`。
- 補一個測試：clone 的 origin 為 NAS、NAS 與上游分歧時，輸出要能區分兩者。

## 合併（2026-11-27，/auto-project-run review-7）

- merged：併入 [items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md](../items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)；理由：同一個根因：把 NAS 主工作樹（origin）當成真正上游 git.synology.inc。
- 使用者 2026-11-27 AskUserQuestion 回答「合併成一項
並且可以參考 /git-fix 做修復方向」。
