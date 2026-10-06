---
source: STATE.md
source_heading: "待辦 / 工具化建議（2026-10-06，從 close-check-rumi item 66 執行過程衍生）"
original_date: 2026-10-06
status: todo
---

## 待辦 / 工具化建議（2026-10-06，從 close-check-rumi item 66 執行過程衍生）

- **建議：把「本機 Windows clone 無法直接 push 到 NAS（origin 指向 NAS 自己 checkout 中的 working
  tree，會被拒絕），需手動取出 git 索引正規化內容→scp 上傳到 NAS 對應路徑→SSH 進 NAS 原生
  `git add`+`commit`+`push`→本機 `fetch`+`merge --ff-only` 收斂」這個本 session 連續手動執行 3 次
  （`close-check-rumi` item 66 的 Contract+Plan／Execute／QA+closeout 三個階段，每階段都各走一次
  完整流程）的操作模式，固化成一個小型共用 work-script**（輸入：目標 repo 的 SSH host/port/路徑、
  要落地的本機檔案清單、commit 訊息；輸出：NAS 端 commit hash＋push 結果＋本機已收斂確認），減少
  每次治理類改動（Contract/Plan/Execute/QA 分階段提交）都要重新手動串 `git show :path` /
  `scp -P <port>` / `ssh ... git add+commit+push` / `git fetch+merge --ff-only` 這一長串指令的
  重複勞動與手誤風險（例如漏加某個暫存檔、commit 訊息打錯、忘記先核對本機與遠端 HEAD 是否有
  併發落差）。
  **狀態**：尚未執行，屬於「要不要新增共用資產」的判斷，不自動執行，留待使用者決定是否要做。
  若日後決定要做，背景脈絡與完整手動流程範例見
  `project/close-check-rumi/archive/close-check-rumi-item-66-add-permissions-organize-step.md`
  的 Execute/QA 段落，以及 `commands/close-check-rumi.md` 步驟 2 處理原則第 3 條對這個 push
  topology 限制的既有文字說明（兩者描述的是同一組限制，前者是本次具體執行記錄，後者是既有
  一般性原則）。

### 補記：2026-10-06 第二次復發佐證（`agent-workspace` repo，無本機 clone 變體）

2026-10-06 `/close-check-rumi` 前一段 session（將 `/project-systematize` 的 skill／script 抽取規劃缺口存成
`agent-workspace-maintain` 待辦＋wiki inbox 筆記）對 `agent-workspace` repo 又連續手動走了 3 次同構流程：
`ssh git status --porcelain -- <paths>`（baseline）→ `scp` 上傳 → 再 `git status --porcelain` 核對範圍剛好等於預期 →
`ssh git add -- <paths>` + `git commit -F - -- <paths>`（heredoc 訊息）+ `git push`。對應 commit：`aff753c`（新增 item＋STATE
列）、`6703900`（item 追加 wiki 查證段）、`843d756`（wiki inbox 筆記）。

與本項原描述的差異：這個變體**沒有「本機 clone＋fetch＋merge --ff-only 收斂」那一段**（`agent-workspace` 本機無需收斂時
只走 NAS 端 commit+push），所以固化成 script 時，「本機收斂」應設計成可選尾段，不是必有步驟。baseline／post-upload
status 兩次核對、`commit -- <path>` 帶 pathspec（避免夾帶別人 staged 內容）則是兩個變體共通、最值得固化的機械檢查。
既有 MEMORY `reference_agent_workspace_native_ssh_publish_recipe` 已記載這套 5 步流程，但仍是靠 agent 每次手動展開，
未固化。狀態不變：尚未執行，是否新增共用資產待使用者裁示。
