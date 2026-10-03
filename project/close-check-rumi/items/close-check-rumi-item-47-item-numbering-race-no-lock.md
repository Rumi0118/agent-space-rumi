# item 47：多 session 併發下 close-check-rumi 待辦項目編號/去重機制缺乏鎖定

## 來源

`/close-check-rumi` 2026-10-02（`C:\Users\User\...` 這台機器，第六次完整重新執行，接續步驟4
本機 clone 落後+假性 dirty 問題排除）過程中發現並修復了一個具體實例，依步驟5規則記錄為本項，
描述機制本身的結構性風險（而非單一實例）。

## 現象

`project/close-check-rumi/items/` 的編號分配與 `STATE.md` 索引更新完全依賴「agent 當下讀到的
STATE.md 內容 + 對話/context 記得的下一個可用編號」，沒有任何鎖定或原子性保證。本輪實際發生的
具體事故鏈（`git log --oneline` 可查）：

- `db7be92`（新增 item 45 內容）→ `0c10e74` → `da78f30`（疑似重複新增）→ `e45a2b8`（移除重複）
  → `ed9b256`（再次移除重複，commit message 載明「peer session 已發布相同內容到 STATE.md 索引
  指向的檔名」）→ `422ac79`（修正重複/索引連結）→ `68f9aca`（restore 遺失的 item-45 檔案，但
  用了舊的、已被前述修正淘汰的檔名，而非 STATE.md 索引當時實際指向的正確檔名）。
- 結果是 `STATE.md` 索引列指向 `close-check-rumi-item-45-agent-workspace-synocam-uncommitted-noise.md`
  （不存在於磁碟 = DANGLING），而實際存在的檔案是
  `close-check-rumi-item-45-agent-workspace-synocam-noise-step2-exception.md`（未被任何索引列
  引用 = ORPHANED），兩者內容經比對完全是同一個概念性項目。
- 本輪我自己（另一個時段/session）也再度撞上同類問題：開始處理時沿用舊 context 記得的「下一個
  可用編號 45」新建了檔案，稍後對 NAS 版 STATE.md 執行 `read` 取得 baseline 時才發現編號已被
  更早的「第五次」輪次推進到 46，當場造成另一次編號碰撞，當下手動 rename 修正。

## 為什麼 agent 不能直接處理

這是**機制設計層級**的風險，不是單一次的內容錯誤：

1. 沒有任何 lock/transaction 保護「讀取現有最大編號→分配新編號→寫回索引」這個 read-modify-write
   序列，多個併發 session（這台機器同時段的另一個對話、或另一台機器的 session）各自讀到舊版
   STATE.md 時，無法感知對方正在進行中的編號分配，天然會碰撞。
2. 即使碰撞後能透過「發布前重新核對」人工補救（本輪即是如此），去重過程本身（決定哪個 commit
   是最終正確版本、哪個檔名才是「對的」）需要跨多個 commit 比對 commit message 與檔案內容，容易
   在補救過程中再次出錯（`68f9aca` 本身就是一次補救卻補錯檔名的案例），單靠 agent 當下的上下文
   判斷無法保證不會再發生。
3 需要的是治理層級的機制調整（例如：改用 `project-run` 已有的
   `check-state-items-consistency.ps1` 把 DANGLING/ORPHANED 偵測排進 `/close-check-rumi` 步驟1或
   步驟5的固定檢查項、或改變編號分配方式本身），這屬於跨 session 共用規範的設計決策，不是單一
   session 能單方面決定並生效的事。

## 建議下一步

1. 評估是否在 `/close-check-rumi` 步驟5（或步驟1的唯讀掃描）固定加一道
   `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath
   agent-space-rumi/project/close-check-rumi` 呼叫，把 DANGLING/ORPHANED 偵測機械化、每輪都跑，
   而不是像本次一樣靠人工 `grep`+`diff`+`Read` 碰巧發現。
2. 評估是否需要在「分配新編號」這個動作前，強制先對 NAS 端 STATE.md 做一次 `read`/`rev-parse`
   取得最新內容再決定編號，而不是信任 context 裡記得的數字——本輪與上一輪（item 46 碰撞）都是
   同一個根因重複發作，顯示光靠「記得查一下」的提醒不足以防止，需要流程本身的強制點。
3. 若使用者認為目前「發布前人工核對」的補救成本可接受、不值得改流程，也請明確裁示維持現狀，
   本項記錄即可轉為「已裁示維持現狀」結案，不需要進一步動作。

## 補充（本輪 `3ec8bac`→`8864ff0` 的無損實例）

本輪（同一天第七次執行）再次遇到同類現象，但這次是無損的良性案例，記錄下來作為本項風險的
進一步佐證：本機 `agent-space-rumi` clone 在本輪開始時 HEAD 為 `3ec8bac`，執行 `fetch` 後發現
NAS 端已前進到 `8864ff0`，中間夾帶另一個並發 session 的 25 筆封存項目與 2 筆新項目。核對
`git log 3ec8bac..8864ff0 --stat` 確認這是一個乾淨的純前進（fast-forward），沒有與本機任何
未提交內容衝突，`git merge --ff-only` 直接成功，無需人工介入或編號調整。

這與本項「現象」段落記錄的 `db7be92`→`ed9b256` 那次編號碰撞事故形成對比：同一個「多 session
併發寫入同一個 STATE.md／items/ 目錄」根因，這次剛好沒有編號/內容衝突、純屬運氣，而非機制本身
提供了保護。維持本項「建議下一步」不變——沒有鎖定機制的情況下，乾淨的 fast-forward 和實際碰撞
都可能發生，差別只在於併發的另一方當下有沒有剛好動到同一個編號區段。

## 2026-10-03 補充（這台機器 `C:\Users\User\...`，即時撞號實例）

本輪步驟 5 寫入 item 52（`close-check-rumi-item-52-gitbash-mv-quoted-backslash-destination-
lost.md`，已 commit `2add95c` 並推送上游）後，`git status` 發現工作目錄另有一個**未提交**的
`close-check-rumi-item-52-raw-ssh-readonly-find-blocked-by-classifier.md`——顯然是另一個並發
session 在同一時間也把下一個號碼判斷為 52，但尚未走到 commit 這一步。

依既有「不碰其他 session 正在進行的內容」原則，本輪未重新命名或移動對方這份未提交檔案；
等對方 session 之後嘗試 commit 時，會自行遇到編號衝突（屆時需自行重新查核當下最新號碼並
改編號，例如改成 53 或之後）。本次是本項目記載以來第一次**當場親眼撞見**兩個 session
同時搶到同一號碼、且其中一邊尚未落地 commit 的即時案例（過去多筆補充段落記載的是事後複查
才發現的撞號後果），可作為本項目「缺乏鎖定機制」結論的直接佐證，不改變既有「待使用者裁示
是否要建立鎖定/序號分配機制」的建議下一步。

## 2026-10-03 補充（`/project-run` 執行，該撞號實例後續結果）

核對發現對方 session 確實已自行發現衝突並改號：`close-check-rumi-item-53-raw-ssh-readonly-
find-blocked-by-classifier.md` 已存在，內容與當初卡在 52 號的未提交草稿逐字相同（僅標題行
編號不同），對應 `STATE.md` 索引列也已正確指向 53 號檔名——對方 session 的補救完全正確。

但遺留問題：原本卡在 52 號的未提交草稿 `close-check-rumi-item-52-raw-ssh-readonly-find-
blocked-by-classifier.md` 本身並未被對方刪除，核對 NAS 端 `git status` 確認其仍以**未追蹤檔案**
的狀態殘留在共用 working tree 中（`?? project/close-check-rumi/items/close-check-rumi-item-52-
raw-ssh-readonly-find-blocked-by-classifier.md`）——對方改號時只是另外新建 53 號檔案，沒有清掉
原本 52 號那份草稿。由於內容已完整保留於 53 號（逐字核對一致），且該檔案從未進入任何 commit、
也不被 STATE.md 任何索引列引用，判定為純粹的殘留垃圾，已用
`synology-git-backend.ps1 -Action remove` 直接清除，`git status` 核對 NAS working tree 恢復
乾淨。這是本項目「缺乏鎖定機制」風險第一次完整走完「碰撞→補救→殘留垃圾未清→事後清理」全流程
的實例，佐證建議下一步第 1 點（機械化 DANGLING/ORPHANED 偵測）若當時已啟用，這次殘留垃圾會在
下一輪掃描時被自動抓出，不需要仰賴人工比對發現。

維持本項「待使用者裁示」狀態不變——本次補充只處理了具體殘留物，未改變是否要投資鎖定/序號分配
機制本身的裁決。
