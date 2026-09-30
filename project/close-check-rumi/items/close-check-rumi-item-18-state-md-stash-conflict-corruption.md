# item 18：`project/close-check-rumi/STATE.md` 已 commit 的內容裡混入未解決的 git stash 衝突標記，且併發 session 的即時 git 操作會直接覆寫本 session 尚未 commit 的編輯

## 現象

本輪執行中，先對 `STATE.md` 索引表（頂部「待辦」表格，約第 31 行）用 `sed -i` 插入 item 16 的
新列，插入後立即用 `sed -n` 回讀確認內容已寫入。但緊接著（尚未 `git add`/`commit`）在做其他確認時
再次 `grep -c 'item-16' STATE.md`，回報 0 筆——剛剛插入的內容整個消失，`git status --short` 也顯示
`STATE.md` 完全無異動（working tree 與 HEAD 逐位元組相同）。追查後發現：此刻的 `STATE.md` HEAD
版本（commit `a5f1a08`，訊息為「close-check-rumi: record 10th execution」，明顯是另一個同樣自稱
「第十次執行」的併發 session 留下的 commit）內容本身就混雜著**未解決的 git 衝突標記**：
第 308 行是 `=======`、第 344 行是 `>>>>>>> Stashed changes`，但**完全沒有對應的 `<<<<<<<` 開頭
標記**——結構不完整，無法用標準三方合併規則判斷哪一段是「應保留的內容」。標記前後兩段（約
270-308 行、309-344 行）分別是兩個不同 session 各自撰寫的「第九次/第十次執行」敘事記錄，內容不同
但看起來都是真實、有意義的工作記錄，並非重複內容。

推斷成因：這是共用的 NAS working tree，多個 session 同時對同一份 `STATE.md` 做未經協調的即時 git
操作（`git stash`/`git stash pop`/`git reset --hard` 等）。某個 session 執行 `git stash pop` 時
遇到衝突，未正確完成三方標記解決流程就直接 `git add -A && git commit` 把帶有殘留衝突標記的內容
提交並推送上去——這個受污染的版本後來成為 HEAD，我自己在它之上做的（尚未提交的）索引列插入，
也在後續某個時間點被另一個 session 的即時 git 操作（很可能是另一次 `reset --hard`/`stash`/
`checkout --`）直接覆寫消失，且沒有任何錯誤或警告。

## 為什麼 agent 不能直接處理

- **已提交、已推送到共用上游的內容損毀**：不是本地未提交的暫存狀態，是 `git log` 可查、其他
  session 已經 `fetch` 過的正式歷史記錄，貿然自行「猜測哪段該留、刪掉標記」屬於單方面竄改共用
  治理資產內容，且會產生一個新 commit 覆蓋掉原作者（另一併發 session）的原始意圖，而非單純
  「解決我自己造成的衝突」。
- **結構不完整、無法用標準規則判斷**：正常 git 衝突標記三件套（`<<<<<<<`/`=======`/`>>>>>>>`）
  只剩後兩件，代表已經有人手動改過一部分（例如手動刪掉 `<<<<<<<` 那一行和它前面的重複內容），
  但沒有做完整個解決流程——無法確定「已經被手動刪掉的那段」原本內容是什麼、是否本來就該保留，
  單靠現有殘骸無法百分之百還原原始意圖。
- **多 session 同時對同一份共用檔案做即時 git 操作，本身就是持續進行中的競態**：這不是單次事件，
  是結構性問題（多個 `/close-check-rumi` session 同時在跑，各自對同一 NAS working tree 做
  `reset --hard`/`stash`/`commit`/`push`），任何時候重新編輯這份檔案都可能再次被覆寫，agent
  無法靠自己的操作順序保證安全，需要使用者對「這份 STATE.md 的併發存取模式本身」做治理層決策
  （例如：改成每個 session 各自的暫存區、或加鎖機制、或改成 append-only 格式降低衝突機率）。

## 建議下一步

1. 使用者親自檢視 `project/close-check-rumi/STATE.md` 第 290-344 行附近的內容，確認
   `=======` 和 `>>>>>>> Stashed changes` 兩行標記本身可以直接刪除（保留標記前後兩段敘事內容，
   不遺失任何一方的記錄）——若確認判斷正確，之後可授權 agent 或使用者自行執行這個純刪除標記
   （不刪除敘事內容本身）的最小修正 commit。
2. 長期治理層面：`STATE.md` 目前的「多 session 共用同一份索引表、允許任何 session 隨時
   `reset --hard`/`stash` 這個共用工作樹」的模式，本身容易造成這類資料損毀與編輯遺失，建議使用者
   評估是否要改變 `/close-check-rumi` 步驟 2 或 `synology-git-backend` 的操作慣例（例如：對
   `STATE.md`／`items/` 這類高頻併發寫入目標，避免用 `reset --hard`/`stash` 這類會整份覆寫
   working tree 的操作，改成更細粒度的 patch/append 方式）。

與 [[close-check-rumi-item-15-fe8c65b-bundled-commit]] 相關但不是同一項：item 15 是「commit 未帶
pathspec 意外夾帶別人 staged 內容」，本項是「stash 衝突未解決就被 commit，且工作樹層級的即時 git
操作會覆寫其他 session 尚未提交的編輯」，兩者都屬於「多 session 共用同一份 NAS working tree」這個
結構性風險的不同具體表現形式，但觸發操作與後果不同，需分開追蹤。
