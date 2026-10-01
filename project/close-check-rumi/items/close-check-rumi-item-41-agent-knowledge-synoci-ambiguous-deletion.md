# close-check-rumi-item-41: agent-knowledge NAS 端 automation-synoci/synoCI 四個檔案來源不明的未暫存刪除

## 現象

2026-10-02 執行步驟 2（四 repo 三層同步）核對 `agent-knowledge` NAS 端（`/home/jenkins/agent-knowledge`）時，`git status --porcelain` 同時出現兩種性質完全不同的條目：

- `??  checklist/source/`（27 個新增未追蹤檔案，內容核對後確認是合法的歷史參考資料，已正常 commit+push，見 commit `87197e3`）
- `D  automation-synoci/synoCI/CHANGELOG.md`、`D  automation-synoci/synoCI/PURPOSE.md`、`D  automation-synoci/synoCI/README.md`、`D  automation-synoci/synoCI/SKILL.md`（4 個已追蹤檔案的**未暫存刪除**，與上面的新增內容無關）

逐一排查這 4 個刪除：
- `git log --oneline -10 -- automation-synoci/synoCI/` 顯示最後一次正常異動是 `c9f5b1f`，之後再無任何 commit 動過這些檔案——代表刪除本身尚未發生在任何 commit 歷史中，是工作區層級的未暫存動作。
- `git show HEAD:automation-synoci/synoCI/README.md` 與 `SKILL.md` 內容本身完整、格式正常，描述的是一般性的 SynoCI 連線/SOP 操作，與同目錄下其他 sibling（如 `synocam-test-env`）內容不重複，看不出是被合併/取代的廢棄內容。
- 對整個 repo 做 `synoCI` 關鍵字全域搜尋，沒有找到任何其他路徑引用或疑似搬移後的新位置——內容不是被 rename 到別處。

## 為什麼 agent 不能直接處理

1. 這 4 個刪除沒有對應的 commit、沒有 commit message、也沒有任何 session 自己的操作記錄可以追溯——無法判斷是（a）某個併發 session 正在進行中、尚未提交完成的刻意清理，（b）某個已中斷/失敗的操作留下的半成品，還是（c）純粹的誤刪。三種可能性都說得通，但無法單靠檔案系統與 git log 二選一。
2. 內容本身「看起來合法」（格式完整、非殘缺檔案）反而讓風險更高：如果就地提交這筆刪除，一旦判斷錯誤，刪掉的是目前仍在生效的治理資產，而且沒有任何 commit 記錄可供事後回溯「為什麼被刪」。
3. 依本專案既有原則（遇到無法確認是否刻意的異動，不自作主張一併提交），這類「看似合理但來源不明」的刪除不屬於可以依現有分類規則機械判斷的情境，需要人工確認才能定案。

## 建議下一步

1. 使用者或知道這次操作意圖的人員確認：這 4 個檔案的刪除是否為刻意行為（例如 `automation-synoci` 這整個 bucket 本身是否正在規劃汰除、或 `synoCI` 這份 SOP 已被其他文件取代）。
2. 若確認是刻意刪除，應重新執行刪除並附上清楚的 commit message 說明原因，而不是讓它停留在未暫存狀態；若確認不是刻意行為，目前現況（已用 `git checkout HEAD -- automation-synoci/synoCI/` 還原）即為正確處置，不需要進一步動作。
3. 本次執行已先行用 `git checkout HEAD -- automation-synoci/synoCI/` 還原這 4 個檔案，確保在裁決出爐前不會遺失內容；`agent-knowledge` 最終已確認 `git status` 乾淨、`87197e3` 已推送至上游，本項目不影響步驟 2 的完成判定。

## 關聯

- 本次 `checklist/source/` 27 個新增檔案的合法性判斷，與本項目屬同一輪次掃描但彼此獨立，無因果關係，已分開處理。
