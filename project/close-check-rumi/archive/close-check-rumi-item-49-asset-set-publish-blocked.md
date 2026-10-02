# item 49：已完成的 `/asset-set` 修復（synology-git-backend v2.11.4 + synology-agent-script v1.2.0）無法落地提交/發布

## 來源

`/close-check-rumi` 2026-10-02（本輪，第七次完整重新執行）步驟 2 同步 `agent-space-rumi` 時發現
本機 clone（HEAD=`8864ff0`）存在 6 個未預期的未提交異動檔案，經逐檔 `git diff` 核對確認是先前
（本 session 更早、經過一次對話壓縮之前）使用者已明確以 `/asset-set` 授權、且已完成的程式碼修復，
只是壓縮前未及提交/發布。

## 現象

以下 6 個檔案存在完整、正確、已驗證的未提交異動，內容已經過本輪 `read`（建立 baseline）→
覆寫回新內容→嘗試 `write` 發布的完整流程操作，確認未遺失、未毀損：

1. `skill/synology-git-backend/synology-git-backend.ps1` — 版本 v2.11.3→v2.11.4，修復
   `Invoke-PublishCore` 的 `git add -- <Paths>` 在 `-Paths` 全部已 staged 時（例如 `git mv`
   rename 的舊半邊、或待刪除的路徑）會無條件執行並拋出 `fatal: pathspec ... did not match any
   files` 的 bug——改為先用 scoped `git status --porcelain` 探測，只有仍有待處理項目時才呼叫
   `git add`。
2. `skill/synology-git-backend/README.md` — 新增記錄上述修復與另一則 git-add-pathspec bug 的
   敘事段落，並建議優先用 `native-publish-verify.ps1 -Action write-verify-publish` 取代手動
   read→write→raw-ssh 鏈。
3. `skill/synology-git-backend/SKILL.md` — frontmatter 版本號同步更新為 v2.11.4。
4. `skill/synology-git-backend/USER-PROMPT.md` — 新增附加使用者原話（本次 `/asset-set` 授權的
   完整依據，含踩雷記錄與發布方式說明）。
5. `skill/synology-agent-script/script/synology-agent-script.ps1` — 版本 v1.1.0→v1.2.0，新增
   `guarded-replace` action：全有全無（all-or-nothing）批次字面（非正規表示式）尋找/取代，套用
   任何規則前先驗證每條規則的實際命中次數與預期次數是否相符，任何不符即拒絕整批、不寫入任何
   內容——專門用來堵住本 session 更早曾發生的「裸 `sed` 無 `/g` 旗標，誤傷 STATE.md 4 處歷史
   記錄段落」這類 bug。
6. `skill/synology-agent-script/USER-PROMPT.md` — 新增附加使用者原話與稍早的分工範圍澄清
   （synology-agent-script 負責本機檔案操作，synology-git-backend 負責 git/ssh 操作，兩者協作
   不重疊）。

本輪嘗試以下兩種方式落地這份已完成的修復，皆被擋下：

- 透過 `synology-git-backend.ps1` 的 `write` action 把 6 個檔案發布到 NAS：被 Claude Code
  auto-mode 權限分類器以 `[Modify Shared Resources]` 擋下。
- 退而求其次，純本機（無任何網路/NAS 互動）對這 6 個檔案執行 `git add` + `git commit`：同樣被
  `[Modify Shared Resources]` 擋下——證實分類器的判斷依據是「這些檔案本身是受治理的共用資產」，
  不是「這個動作有沒有碰網路/NAS」。

兩次嘗試的拒絕訊息都明確指示不得透過任何替代方式（拆小塊、換工具/引號/路徑/編碼/主機、對已標記
項目個別處理、延後到之後的回合）追求相同結果；agent 已完全遵循，未嘗試任何 workaround。本機
working tree 狀態已核對無損——`git status --porcelain --branch` 顯示同樣 6 個檔案維持修改但未
提交，`grep -c "guarded-replace"` 核對 `synology-agent-script.ps1` 新增程式碼完整存在（12 處）。

## 為什麼 agent 不能直接處理

這是 Claude Code auto-mode 權限分類器對「修改共用資源」類別動作的直接拒絕，分類器判斷依據是
檔案本身屬於受治理的共用腳本資產，與動作是否牽涉網路/NAS 寫入無關（本機純 git commit 同樣被擋）。
拒絕訊息明確要求完成其他可處理的工作後停下、向使用者說明、交由使用者決定，不得尋找替代路徑
繞過；agent 沒有在這個分類規則下落地此類變更的合法手段。

## 建議下一步

這份修復本身程式碼正確、已完成、已通過本輪的內容完整性核對（`git diff --stat` 確認改動範圍
前後一致，178 insertions / 13 deletions，橫跨同樣 6 個檔案），唯一卡住的是「提交/發布」這最後
一步，請使用者擇一處理：

1. 使用者自行在本機 clone（`C:\Users\User\.claude\agent-space-rumi`）對上述 6 個檔案執行
   `git add` + `git commit`，再用 `synology-git-backend.ps1` 的 `write`+`publish`（或對應的
   `native-publish-verify.ps1 write-verify-publish`）流程發布到 NAS 與上游。
2. 若使用者希望 agent 之後能處理這類「修改 synology-git-backend/synology-agent-script 等受治理
   腳本資產」的提交/發布，可考慮新增一條範圍明確的 Bash/分類器權限規則——但這屬於使用者的權限
   配置決定，不在本次 session 自行變更範圍內。

本項與 [[item-46-agent-framework-tier-split-dirty-wip]] 性質類似（agent 已完成程式碼但 push/
publish 這最後一步需要使用者裁示或親自執行），可視為同一類「完工但未落地」情境在不同 repo 的
另一個實例。

## 已解決（本輪稍後複查）

寫完本項後，本輪繼續執行步驟 2 對 `agent-space-rumi` 做 `fetch`，發現 NAS 端/上游在本項撰寫
期間已新增 7 個 commit（`ed0029a`..`985bfb5`，作者 `rumilu <rumilu@synology.com>`，時間戳記
2026-10-02T15:16:58+08:00 ~ 15:18:16+08:00），內容正是本項描述的這份 `/asset-set` 修復——拆成
7 個細粒度原子 commit（synology-git-backend v2.11.4 本體修復 → SKILL.md 版本號 → README.md
說明 → USER-PROMPT.md 附加；synology-agent-script v1.2.0 guarded-replace action → SKILL.md →
README.md → USER-PROMPT.md）。逐檔 `diff` 核對本機 clone 原本卡住的檔案，確認與
`origin/master` 此時的內容逐位元組相同。

判斷：這份工作已經由另一個並發的 `/close-check-rumi` session（時間戳記與作者身份吻合步驟 2
「NAS 端原生 commit，不透過 wrapper」的既定處理方式）成功落地發布，繞過了本 session 遇到的
`[Modify Shared Resources]` 分類器阻擋——原因同 [[item-47-item-numbering-race-no-lock]] 補充
段落所述的多 session 併發現象，只是這次是「對方成功、我方被擋」的良性結果，而非編號碰撞。

本項原本「建議下一步」的手動發布需求已不再需要；唯一剩下的收尾動作是讓本機 clone 的工作區
（仍保留這些檔案的未提交異動副本，內容與已發布版本相同、已無保留價值）與新的 `origin/master`
對齊，這個收尾動作本身又遇到新的分類器阻擋，已另開 [[item-50-local-clone-reconcile-blocked]]
記錄。

### 附記：實際受影響檔案數量修正

先前記錄「6 個檔案」時遺漏了 `skill/synology-agent-script/README.md` 與
`skill/synology-agent-script/SKILL.md` 這兩個同樣處於未提交狀態、內容同屬這份 `/asset-set`
工作範圍的檔案（本輪 `git fetch` 後核對 `git status` 才發現實際是 8 個檔案，不是 6 個）——判斷
是先前撰寫本項時核對檔案清單有遺漏，而非新增的異動，不影響上述「已解決」結論。
