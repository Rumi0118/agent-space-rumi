# 本機兩個 Windows clone（agent-framework／agent-space-rumi）的 git 落差需要人工檢視才能處理

## 現象

`/framework-verify`、`/space-verify` 這次執行都回報 `DIRTY`：

- `C:\Users\Synology\.claude\agent-framework`：落後 origin 數個 commit，且有 staged 未 commit 的 wiki-save 全面重寫（見
  [[close-check-rumi-item-3-wiki-save-version-mismatch]]，同一批改動）。
- `C:\Users\Synology\.claude\agent-space-rumi`：與 origin **真分歧**（ahead/behind 雙向都有），
  另有未提交的 `commands/close-check-rumi.md` 局部修改（即本指令自己正在調整的內容）。

## 已排除的項目

- `skill/permission-lifecycle/hook-pretooluse-block.ps1` 原本在本機 clone 顯示為刪除（git status `D`），
  經比對 jenkins host 端同一 repo 確認該檔案在遠端完整存在、未被刪除，且實際部署生效的副本
  （`C:\Users\Synology\.claude\hooks\permission-lifecycle\hook-pretooluse-block.ps1`）從未受影響——
  這只是本機 git 來源樹單獨掉檔，不是 junction 連動、也不影響任何實際運作。已直接用
  `git checkout -- skill/permission-lifecycle/hook-pretooluse-block.ps1` 復原，不需要使用者處理，
  也不歸類進待辦。

## 為什麼 Claude 不能直接處理（剩餘部分）

1. `agent-framework` 落後數個 commit 且本地有 staged 未 commit 內容——單純 `git pull` 可能與
   staged 內容衝突，且該 staged 內容是否完整可用尚待人工確認（見 item 3），不能貿然先 pull
   再處理。
2. `agent-space-rumi` 是真分歧（雙向都有獨有 commit），需要理解雙邊各自的實際內容才能決定合併
   策略（rebase / merge / 挑選其中一邊為準），這是需要人工判斷的合併衝突情境，貿然自動
   rebase/merge 有覆蓋掉一邊工作的風險。本地未提交的 `commands/close-check-rumi.md` 修改
   意圖明確（本次指令調整內容，已透過 asset-set + execute-division 走治理流程發布到遠端，
   本機工作區本身故意留著未 commit，因本機與 origin 已分歧，不走本機一般 push）。
3. **具體核對過 `agent-space-rumi` 落後的 21 個 commit 內容，發現其中包含**
   `6075b6a permission-lifecycle: remove git reset --hard / git clean -f / git push --force
   hard-deny rules, drop dead git-clean-gitignored-only whitelist entry, sync SKILL.md/README.md,
   bump v1.12.0 -> v1.14.0` 與 `e36c989 permission-lifecycle: close TODO for permission-lifecycle
   git-force/reset-hard/clean-f hard-deny removal, archive item, update STATE.md index counts`
   （另有 `98cfc0b`/`bbb61be` restructuring）。這代表：本 session 稍早遇到的「`git reset --hard`
   等破壞性指令無白名單、無法透過對話授權解除」這條硬擋，其實是使用者已經決議移除、且已合併到
   origin 的**舊政策**——本機實際部署生效中的
   `C:\Users\Synology\.claude\hooks\permission-lifecycle\hook-pretooluse-block.ps1` 只是還沒跟著
   本機 clone 落後的 21 個 commit 一起更新，不是仍然有效的長期政策。這個發現本身也是決定合併
   策略時的重要依據（至少這一段落後內容沒有跟本機獨有的 6 個 commit 衝突，可以放心採納）。
4. 另發現未提交、未追蹤的 `project/space-install/` 目錄，與 origin 的 `c70383c`/`cb8c334`
   （space-install 專案的新增/紀錄 commit）關係尚未核對清楚，是否為同一份內容的本機殘留副本、
   或本機獨有的另一份草稿，需要一併納入人工檢視範圍，不建議在合併策略確定前單獨處理。

## 建議下一步

使用者親自檢視兩邊 log（`git log origin/master..master` 與反向），決定合併策略；上述第 3 點的
發現（落後內容包含使用者自己已決議的政策移除）可作為「這批落後 commit 大致可以安心採納」的
參考依據，但仍建議先確認第 4 點的 `project/space-install/` 目錄歸屬，再執行合併。


## 補充（2026-09-30，同日第七次執行 `/close-check-rumi`，六步版本首次執行）

本輪先將 `commands/close-check-rumi.md` 更新為六步版本（新增步驟 6：待辦分類記錄，無條件執行）
並發布落地（rumi725p 直接 SSH commit `b0da822`「fix intro line to say six steps, align item-6
file naming with existing item-N-<slug> convention」，隨即因 scp 從 Windows 傳輸引入 CRLF，另補一個
新 commit `a044ef6`「normalize line endings to LF」訂正），再重新執行步驟 3/4 驗證。

重新核對本機（`C:\Users\Synology\.claude\...`）兩個 clone 現況，與本項原記載相比皆持續惡化：

- `agent-framework`：`sync-status.ps1` 回報 `DIRTY`，`git rev-list --left-right --count` 查證為
  `0 ahead / 8 behind` origin/master（較 [[close-check-rumi-item-3-wiki-save-version-mismatch]]
  先前提及的「落後 5 個 commit」又退步 3 個）。三個 `AD`（已刪除、未提交）檔案不變：
  `commands/wiki-save.md`、`skills/wiki-save/README.md`、`skills/wiki-save/USER-PROMPT.md`。
- `agent-space-rumi`：`6 ahead / 24 behind` origin/master（先前查證為 23-24 behind，本輪多了一個
  新 commit，證實本項「真分歧」現況持續在雙邊各自累積、未隨時間自動收斂）。本機工作區的
  `commands/close-check-rumi.md` 未提交差異，本輪確認就是六步版本這批內容——已如上述透過 rumi725p
  直接 SSH commit 發布到 origin，本機這份未提交差異依本項既有處置方式維持故意不 commit（本機與
  origin 仍分歧，直接 push 會失敗），不需要新增處置。

依 `/framework-install`／`/space-install` 契約，兩者對 `DIRTY` 狀態一律直接拒絕、不嘗試任何自動
pull/merge，本輪步驟 3、4 因此在呼叫 install 前即可預期為「拒絕執行、僅回報現況」，已如此執行，
未對任一 repo 做任何自動調諧嘗試。

**disposition**：現況持續惡化但屬本項既有結論涵蓋範圍（人工合併判斷、無新變因），不需另立新項目；
建議下一步不變（使用者親自檢視兩邊 log 決定合併策略）。

## 補充（2026-10-01，六步版本步驟 2 首次執行「主動三層同步」）

本輪步驟 2 改為主動同步（不再只回報），對本機（`C:\Users\Synology\.claude\...`）兩個 clone 分別處理：

- **`agent-space-rumi`：本項該半部現已完全解決。** NAS 端（`/home/jenkins/agent-space-rumi`）
  當下僅有 1 筆未提交的未追蹤檔（`project/close-check-rumi/items/close-check-rumi-item-23-...md`，
  他人同日稍早留下的新項目），依步驟 2 規則 A 直接在 NAS 端 `git add && git commit && git push`
  （commit `6c2ceb5`，`pull --rebase` 因當下有另一併發 session 正在編輯
  `project/synology-agent-script-maintain/items/todo-permission-lifecycle-audit-merged-source-20260925.md`
  而失敗，但 `push` 本身為快轉、不受影響，已成功推送到
  `git@git.synology.inc:rumilu/agent-space-rumi.git`）。本機 clone 原本就工作區乾淨、無未提交
  內容，`git fetch` 後確認純落後（`0 ahead / 5 behind`，本項原記載「6 ahead」的那批本機獨有內容
  經核對已包含在 NAS 當下 HEAD 內，並非仍獨有），依規則 2 直接 `git merge --ff-only` 收斂成功。
  三層（本機／NAS／上游）現已完全一致，`sync-status.ps1`（已改用共用腳本 + `-IgnorePatterns`，
  本輪確認 agent-space-rumi 自有的 `install/script/sync-status.ps1` 副本已被他人於
  commit `dd7bf6b` 移除，與 [[close-check-rumi-item-9-agent-framework-local-dirty-wip]] 記載的
  `LOCAL_AHEAD`/`DIVERGED` 擴充是同一件事的一體兩面）回報 `OK`，manifest 6 個項目
  `deploy-item.ps1 -Op check` 逐一 `OK`。NAS 端在我推送後又短暫多出上述那筆併發 session 的
  修改，依既有準則（其他 session 的併發改動不影響本任務則不代為處理）刻意不處理，不歸類進
  本項或任何待辦。
- **`agent-framework`：本項原記載的舊狀態（AD 3 檔、落後 8 commit）已被取代，但本機再次進入
  新的、不同內容的 `DIRTY`。** `git fetch` 後本機 HEAD 與 origin/master 一致（不再落後），但工作區
  有 2 個未提交項目：
  - `M skills/framework-lifecycle/script/deploy-item.ps1`：新增 `Get-HookRegistrationState`
    函式（掃描 `settings.json` 的 `hooks.<Event>` 陣列判斷某個 hook marker 是否已註冊，回傳
    `REGISTERED`/`UNREGISTERED`）以及一個 `Get-JunctionState` 輔助函式，內容連貫、看得出完整意圖
    （為 deploy-item 將來要處理 hook 類型部署項目鋪路），非殘缺片段。
  - `?? skills/framework-lifecycle/tests/self/item-ghrs.ps1`：對應上述新函式的自測腳本（dot-source
    `deploy-item.ps1` 後針對 5 種 `settings.json` fixture 形狀斷言 `REGISTERED`/`UNREGISTERED`
    分類正確），與上面的功能改動成對出現，同樣看起來完整可執行、不是半成品。

  依本項既有理由（`agent-framework` 是共用治理資產庫，是否要在此刻定案 commit/push 屬治理層決策，
  agent 不能自行代為判斷「這批 WIP 已完整可收尾」），本輪同樣只回報現況、不代為 commit，也不嘗試
  任何 pull/merge（HEAD 已與 origin 一致，沒有落後需要收斂，唯一阻塞點是這 2 個未提交檔案本身）。
  依 `/framework-install` 契約，`DIRTY` 一律直接拒絕、不嘗試自動調諧，步驟 3 已如此執行。

**disposition（更新）**：`agent-space-rumi` 半部本項結論正式結案（三層已同步、manifest 全線 `OK`，
不需再追蹤）；`agent-framework` 半部維持待人工裁示狀態，但具體內容已從「AD 3 檔+落後 8」更新為
「HEAD 已追上 origin，僅剩 2 個未提交檔案（`deploy-item.ps1` 功能改動＋對應自測）」，建議下一步：
使用者到 `C:\Users\Synology\.claude\agent-framework` 執行 `git diff -- skills/framework-lifecycle/script/deploy-item.ps1`
確認 `Get-HookRegistrationState` 這批改動是否已完整可用，二選一直接 `commit && push`，或指示
agent 代為執行（需當次明確指示，不可視為本記錄已預先授權）。


## 補充（2026-10-01，步驟 2 執行尾聲再次核對）

`agent-framework` 本機 WIP 在本輪執行過程中持續擴大，確認是本機有其他進行中工作（非殘留）：
`deploy-item.ps1` diff 從原本記載的規模增長為 `112 insertions(+), 30 deletions(-)`，未追蹤的自測
腳本從 1 支增加為 4 支（新增 `item-hookmatcher-null-shape.ps1`、`item-register-hook-idempotent.ps1`、
`item-settings-path-param.ps1`，皆對應同一支 `deploy-item.ps1` 的擴充功能）。HEAD 仍與 origin/master
一致（0 ahead/0 behind），disposition 不變：僅回報現況持續增長中，不代為 commit，建議下一步不變。

## 補充（2026-10-01，本機 `C:\Users\User\...` 核對結果）

本機（與上方記載 WIP 持續擴大的 `C:\Users\Synology\...` 不同機器）本輪於步驟 2 開始前與
`bootstrap-install.ps1` 帶回 peer commit `b3308b8` 之後，皆各自重新 `git fetch` + 檢查
`git status --porcelain=2 --branch` 確認：本機 `agent-framework` clone 持續維持
`ab +0 -0`、工作區全乾淨，未出現上方記載的 `deploy-item.ps1`/自測腳本 WIP。確認該 `DIRTY` 狀態
僅存在於 `C:\Users\Synology\...` 那台機器，本機未受影響、無需任何動作，亦未觸碰該機器的
未提交內容。

## 已解決（2026-10-03，`agent-framework` 半部結案）

重新核對 `C:\Users\Synology\.claude\agent-framework`：`git status --porcelain=v1 --branch` 顯示
`## master...origin/master`（0 ahead/0 behind，工作區完全乾淨），先前記載的 `deploy-item.ps1`
功能改動＋自測腳本 WIP 已不再是未提交狀態。核對 commit 歷史，確認該批內容已透過正式 commit 落地
（含 `d51046b`「framework-lifecycle: hermetic hook-registration tests + UNREGISTERED check state」
等與 `Get-HookRegistrationState`/hook 註冊檢測相關的提交），非被捨棄。本項兩半（`agent-space-rumi`
與 `agent-framework`）皆已結案，移至 `archive/`。
