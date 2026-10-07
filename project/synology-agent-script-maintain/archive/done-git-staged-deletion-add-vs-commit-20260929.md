# 待辦 — synology-git-backend 對「已 staged 的刪除」pathspec 處理應自動判斷 add-vs-commit

> 來源：project-run 執行 `asset-set-related-asset-sync-check`（2026-09-24）收尾階段，舊路徑
> `02-project/repeatable/asset-maintain/asset-maintenance/items/todo-asset-set-related-asset-sync-check.md`
> 因先前一次 `-Paths` 範圍排除舊路徑，導致該檔案在 index 裡已經是「staged deletion」（相對 HEAD 已無條目）。

## 現象

對一個已經是 staged deletion 的路徑執行 `git add <path>` 或（先 add 再）`git commit -F ... -- <path>`，
兩者皆會回報：

```
fatal: pathspec '<path>' did not match any files
```

這不是 bug，是 git 的正確行為——staged deletion 定義上代表 index 裡已經沒有該路徑的條目，
`git add` 找不到東西可以「加」。但這個語意對呼叫端（含 synology-git-backend 的 `publish`/`move`
一類 action）不直覺，容易被誤判為錯誤而卡住，或誤以為需要 `git rm` 才能修正。

## 正確做法

跳過 `git add` 這一步，直接對該路徑執行 `git commit -m "..." -- <path>`——index 既有狀態已經
反映「此路徑應被刪除」的意圖，`commit -- <path>` 可以直接成功。

## 建議的腳本層修法

`synology-git-backend.ps1` 的 `publish`（以及任何內部含「add 再 commit」邏輯的 action，例如
`move`）在對一個 pathspec 執行 `git add` 前，先用 `git status --porcelain -- <path>` 或
`git diff --cached --name-status -- <path>` 判斷該路徑是否已是 staged deletion／已無 working-tree
及 index 條目；若是，自動略過 `git add` 直接進 `git commit -- <path>`，不要求呼叫端自己知道
這個語意差異。這是純機械式判斷（根據 git 回報的 index 狀態決定是否呼叫 add），不需要每次
由 agent 人工判斷是撞到這個情境還是真正的錯誤。

## 影響範圍

`asset-set-related-asset-sync-check` project-run 執行時撞到過一次（`git mv` 分次 commit 情境下，
`-Paths` 範圍排除了舊路徑的另一半），最終改用「跳過 add、直接 commit -- <path>」手動繞過，
commit `2ae1fb65`。這個情境在「先 `git mv`、再分批用 `-Paths` scope 分次 commit」的操作模式下
容易重演，值得收斂進工具本身而非每次靠 agent 記得。

## 2026-10-04 corroboration（第三、四次重現）

來源：`project-running-maintain` 執行 `/project-run` Item B（33 筆已完成項目遷移至 `archive/`）
及其收尾（Item B 自己的 `todo-migrate-done-items-to-archive.md` 單檔 rename）。

1. 第一次（批次 33 筆）：`-Action move` 對 33 組 `items/<name>` → `archive/<name>` 逐一
   `git mv`（staged 但不 commit），再用 `-Action publish -Paths <33個目的地路徑+STATE.md>`
   合併成一個 commit。commit 本身落地成功，但 41 筆（25 檔案＋8 資料夾×2 巢狀檔案）舊
   `items/` 路徑的刪除半邊從未出現在 `-Paths` 清單裡，未被該次 commit 吃進去，導致隨後自動
   接的 `git pull --rebase origin` 以「Your index contains uncommitted changes」失敗。
2. 第二次（單一檔案）：即使只有一個 `git mv`，同樣問題原封不動重現——`-Paths` 只列新路徑時，
   舊路徑的刪除半邊同樣留在 index 未提交，同樣擋住 `git pull --rebase`。

兩次都驗證「跳過 add、對殘留的 staged deletion 路徑直接原生 `ssh git commit -- <path>` 補一個
後續 commit」有效且安全（殘留內容必然是自己這次 `move` 的刪除半邊，不會誤吃別人的東西，因為
`git mv` 的刪除與新增是同一個 rename 操作的兩半）。確認這不是單次意外，而是可重現的系統性
行為：任何 `-Action move` 產生的 rename，只要「舊路徑」沒被明確列進後續 `publish` 的 `-Paths`，
其刪除半邊就一定不會被該次 commit 吃進去，批次或單檔都一樣。與此檔案建議的腳本層修法（判斷
staged deletion 後自動略過 `add` 直接 `commit -- <path>`）是同一個根因，再次佐證應收斂進
`synology-git-backend.ps1` 本身而非每次靠 agent 記得。

另見 `[[feedback_synology_git_backend_publish_paths_rename_two_halves]]`（個人 LLM wiki 筆記，
已記載此行為並给出「做法 (b)：publish 只處理新路徑，commit 後用 `ssh git status --porcelain`
檢查殘留 `D ` 行，有則原生 ssh 補 commit」的操作流程）。


## 2026-10-04 corroboration（第五、六次重現，不經 wrapper 的純 raw git 版本）

來源：`agent-workspace-maintain` 專案 `/project-run` 執行 `todo-claude-skills-insert-command.md`
結案（§12 folder-conversion + archive/ 收尾），操作全程直接在 NAS 端用原生 `git mv`／
`git add -- <paths>`／`git commit -F - -- <paths>`，完全沒有經過 `synology-git-backend.ps1`
的 `move`/`publish` action。

1. folder-conversion commit（`git mv` 單一 flat 檔案轉資料夾形式）：`git add -- <folder下兩個新檔案>`
   後 commit，舊 flat 檔案路徑的刪除半邊未列入，留在 index，補一個後續 commit 吃掉。
2. 收尾 commit（`git mv items/todo-X archive/done-X`）：同樣只對新路徑 `git commit`，舊資料夾
   兩個檔案的刪除半邊留在 index；此次舊路徑在磁碟上已不存在（`git mv` 已經搬移），`git add`
   補救失敗（`fatal: pathspec ... did not match any files`，因為已是 staged deletion），改用
   直接 `git commit -- <舊路徑>`（不先 add）解決。

兩次重現確認：**這個缺口與是否經由 `synology-git-backend.ps1` wrapper 完全無關**，是 git
`commit -- <pathspec>` 本身對 rename 的固有語意（pathspec 只命中列出的路徑，rename 的另一半
不會被捎帶），純手動原生 git 操作一樣會踩到。這進一步支持本檔案建議的腳本層修法應該視為
「任何呼叫端（含 agent 自己手動下的 git 指令）都該有的通用防呆」，而不只是 wrapper 內部
一個 action 的局部修正——若要徹底收斂，可考慮做成一支共用的 post-rename-commit 檢查 script
（`git status --porcelain` 掃描殘留 `D ` 開頭行、自動補 commit），而不只是改 `synology-git-
backend.ps1` 自己的 `move`/`publish` 邏輯。

## 2026-10-04 corroboration（第七次重現，project-running-maintain）

來源：`project-running-maintain` 執行 `/project-run` 處理待辦項目「軌1/軌2 review 機制門檻
檢查」（`todo-track1-track2-review-collector`）的收尾階段。

操作模式與第五、六次重現一致：`-Action move` 把 `items/todo-track1-track2-review-collector/`
搬到 `archive/done-track1-track2-review-collector/`（staged、未 commit），接著
`-Action publish -Paths` 只列新路徑（`archive/...` 兩個檔案＋`STATE.md`）成功 commit
（`c4ccadb`），舊路徑（`items/todo-track1-track2-review-collector/item.md` 與其
`execution/.gitkeep`）的刪除半邊留在 index，隨之而來的自動 `git pull --rebase origin` 以
「Your index contains uncommitted changes」失敗。確認後改用原生 ssh 直接
`git commit -m "..." -- <兩個舊路徑>`（不先 `git add`）成功補上第二個 commit（`2dcedb2`）
後再 `git push`。與既有記錄的根因、修法完全一致，純屬第七次 corroboration，不含新資訊——
再次佐證此缺口持續發生頻率高，值得優先收斂進工具層。
