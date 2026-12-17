# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-09-09 · 建立六檔骨架，記錄 NAS 落後事故

**使用者要求**：「在 `project/repeatable/asset-maintain` 裡面建一個專案叫做 `backup-maintain`，把 NAS 的狀況記錄進去」。

**背景**：同一 session 稍早處理使用者回報「刪除 `sikulix-game-automation` 資料夾後又跑回來」：
1. 查證發現資料夾刪除本身、以及既有的 `plans/dismantle-sikulix-game-automation/` 拆解計畫裡規劃好的死連結修復，都只在檔案系統層級生效、從未 commit
2. 用 `workflow-backup-git.ps1 -Files ...` 一次 commit（`d14018d`）定案，push 到 `origin` 成功，push 到 `nas` 被 `CONTRACT.md` I-1 規則 1 的 pre-receive hook 拒絕——原因是新 plan `game-wait-click-fail-reduction` 的 `## Contract` 檔跟它的 `evidence/` 檔綁在同一個 commit
3. 使用者一度同意 force-push 修復，但重新 fetch 發現另一個 session（`Pokecard`，處理 `pokecard-f10-fix-audit`）已經在 `d14018d` 之上疊了 7 個新 commit，風險升級後使用者收回同意，改口「你只處理你動到的檔案」
4. 確認過那個 session 目前沒有並行動作後，使用者同意繼續，於是：用非互動手法把 `d14018d` 拆成兩個 commit（先 Contract、後 Evidence+修復），把後續 7 個 commit 原樣 cherry-pick 接上，逐步用 `git diff --quiet` 驗證樹狀內容跟原本完全一致，準備好三行 force-push 指令
5. 執行 force-push 那一步被 `permission-lifecycle` 分類器擋下，規定要使用者自己手動執行，即使先前已經口頭同意
6. 使用者反應「太複雜了」「NAS 不是 SMB 直接覆蓋嗎」——才發現使用者原本以為 NAS 同步是單純檔案複製，不知道 `nas` remote 是有 hook 檢查歷史結構的 git bare repo。解釋落差來源後，使用者選擇「今天先不管 NAS」

**做了什麼（本次，建立本專案）**

1. 讀 root `TAXONOMY.md`，確認 `asset-maintain` 領域已存在（2026-09-08 建立，目前只有 `claude-fail-count` 這個帳本例外結構）；`backup-maintain` 屬於「一般可續作專案」（有明確下一步、需要 session 間接續進度），套用標準六檔骨架，不比照 `claude-fail-count` 的帳本例外
2. 讀 `home-assistant-maintain` 專案（同樣是 `<domain>-maintain` 命名模式）的六檔內容作為格式模板
3. 重新 `git fetch origin`／`git fetch nas` 現場查證當下的落後狀態（origin `54db8c5`、nas `5a6e986`、落後 8 個 commit），不沿用稍早對話裡可能已過時的數字
4. 建立 `INDEX.md`／`requirements-raw.md`／`agent/AGENT.md`／`agent/PROJECT.md`／`runtime/RESUME.md`／本檔六份文件，把上述事故的起因、修復嘗試、中途風險升級、使用者最終決策，連同已經準備好可直接接續的 `tmp-split`／`backup-pre-split-54db8c5` 兩個本地分支現況，一併寫入

**沒有做的事**

- 沒有嘗試修復 NAS 落後本身——使用者明確決定「今天先不管」
- 沒有清掉 `tmp-split`／`backup-pre-split-54db8c5` 兩個本地分支——保留給之後接續用，避免重算
- 沒有更新 root `TAXONOMY.md` 登記新 topic（`backup-maintain` 是在既有 `asset-maintain` 領域下新增 topic，不是新增領域，依 TAXONOMY 規則不需要像新增領域那樣登記）
- 尚未 commit 本次新增的六個檔案

---

## 2026-09-10 · session `claudecode-a3` · 獨立發現同一事故（未先讀本專案）+ 部署另一個 I-1-1 bug 的修復

**背景**：本 session 稍早（compaction 前）收到跨 session 訊息，來自 `GF2`，回報「NAS push 被 I-1 規則 1 擋下」。**當時未 Glob 這個專案**，直接動手獨立查證（讀 `hooks/update` 原始碼、比對真實 commit `ea495eb`、寫隔離測試 harness），找到並確認 `EARLIER=$(git rev-list "$OLDREV".."$COMMIT" -- "$PLAN_MD" | tail -n +2)` 在「此 commit 不碰 `PLAN_MD`」情況下會誤刪唯一一行早期 Contract commit、造成假陽性 REFUSE——這跟本專案記錄的 `d14018d`（真違規）是**同一條規則、不同的 bug**。

**做了什麼**：
1. 使用者授權「好 部屬」後，比照 2026-08-30 precedent 部署修好的 hook：備份現行版到 NAS 同目錄 `update.bak-20260909` + 版控 `settings/nas-hooks-backup/update.bak-20260909`；部署修補版；`sh -n` + 內容 diff 驗證部署後與驗證過的 patched 檔案 byte-identical；commit（`307547e`，含 `X-Claude-Session` trailer，先用 `git commit-tree`+`update-ref` 補回漏掉的 trailer）；回報 GF2 部署完成。
2. 隔天 GF2 又回報另一個被擋案例，本 session **再次未先讀本專案**，獨立用 `git show --stat`／`git diff-tree --name-status` 核對，發現正是本專案已經記錄過的 `d14018d`——是真違規（Contract 檔與其 `evidence/` 檔同一 commit 新增，無先後關係可言），不是誤判。用 `AskUserQuestion` 問使用者三個處理選項（hook 加一次性 hash 白名單／改寫歷史強推／先擱置），**使用者選擇不回答，直接說要關閉 session**。
3. 使用者要求「把進度存到專案」時，才 Glob 到本專案已存在且完整記錄同一事故、2026-09-09 已有使用者「今天先不管」的決定、且已準備好 `tmp-split`／`backup-pre-split-54db8c5` 兩個本地分支的修復方案——本次的 `AskUserQuestion` 其實是重複發問。
4. 重新 `git fetch origin`／`git fetch nas` 現場查證：`origin/main` 從專案記錄的 `12afd5a` 前進到 `58649cd`（+16 commit，`307547e` 也在其中，已確認是 `54db8c5` 的祖先，即先於 `d14018d` 事故鏈存在，跟 `d14018d` 本身無因果關係）；`nas/main` 仍是 `5a6e986` 未變；`tmp-split` 分支現已落後 `origin/main` 16 個 commit，需要重新接上才能用。確認現行 NAS live hook 確實仍是 `307547e` 部署的修補版（`grep PARENT= hooks/update` 命中）。
5. 更新本檔 `runtime/RESUME.md`：現況數字改為現場查證值、新增「跟 I-1-1 的另一個 bug 是兩回事」與「本次 session 的獨立發現」兩節，把兩個 bug 的關係與本次重複發問的教訓寫清楚，避免下次又搞混。

**關鍵教訓**：**兩次都應該先 Glob 這個專案再動手，卻兩次都沒有**——`INDEX.md` 開宗明義寫「這是專案存在的目的」，`AGENT.md` 步驟 0 也明講「先讀 `RESUME.md`」，但本 session 是被跨 session 訊息（GF2）帶進這個問題的，直接順著訊息內容去查證，跳過了「這類問題應該先查哪個專案」的判斷步驟。教訓對應既有 memory `feedback_load_domain_index_before_diagnosing`（先讀領域入口 skill/文件再動手，即使已經對問題有一定熟悉度）——這次的落差是「入口不是 skill 而是一個 project/repeatable 目錄」，同一條紀律要延伸到 project 文件，不是只套用在 skill 上。

**沒有做的事**：
- 未執行 `d14018d` 的 force-push 修復——使用者未回應「今天先不管」以外的新決定，維持現狀。
- 未清掉已過時的 `tmp-split`／`backup-pre-split-54db8c5` 分支——留給下次真正要修的時候一併重建。
- 未 push 本次任何 commit（`307547e` 已隨其他 session 的常態 push 進了 origin，不是本 session 自己主動 push 的）。

**額外觀察（同一輪，commit 本檔更新時實測到）**：`workflow-backup-git.ps1 -Action commit-push` 內部 `git pull --rebase --autostash` 曾把當下工作區裡**其他 session 的未提交 WIP**（`gf2`／`pokecard` 的 `RESUME.md`、`home-assistant-maintain`、`home-life/home-devices` 待搬移刪除、`game-log-query`）整個 autostash 掉，且第一次自動回放**衝突失敗**（訊息「applying them resulted in conflicts」），只留在 `stash@{0}` 沒有回到工作區——`git status` 一度顯示這些檔案完全乾淨（等同那些 WIP 暫時消失於工作區）。手動 `git stash pop stash@{0}` 後成功回放（僅 1 個檔案自動合併，其餘乾淨套用），確認沒有真的遺失內容——`gf2/runtime/RESUME.md` 那筆之所以套用後看起來「沒有變化」，核對後是 GF2 自己的 session 在同一時間已經把同樣的內容 commit 上 origin（`8f7e35c`），不是遺失。**這次沒有造成實際損失，但過程證明了風險存在**：多 session 高並發環境下，`--autostash` 這一步理論上可能在回放失敗時把別人的 WIP 卡在 stash 里不回工作區，若剛好那個 session 這時候去看自己的檔案，會誤以為工作被清空。這個觀察值得回報給 `claude-backup`／wrapper 腳本維護方向參考，本次未在 session 內修改腳本本身（不在授權範圍內，且使用者要關閉 session）。
