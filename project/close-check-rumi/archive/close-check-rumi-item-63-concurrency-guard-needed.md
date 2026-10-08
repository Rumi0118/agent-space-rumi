# item 63：`/close-check-rumi` 本身需要輕量併發防護機制（鎖檔案／執行前偵測），避免多 session 同時執行造成索引列重複／編號碰撞【高優先權】

**優先權**：高

來源：`/close-check-rumi` 本輪（2026-10-05，`C:\ClaudeCode` 機器）步驟 5 執行期間，使用者對 item 59 建議下一步第 3 點明確要求獨立列為高優先權待辦，不再只是附帶建議。

## 現象

本輪單一次 `/close-check-rumi` 執行期間（步驟 2～步驟 5 區間），`agent-space-rumi/project/close-check-rumi` 這個共用專案被**至少 4 個不同的併發 session**同時寫入，具體證據：

1. item 57／58：另一 session 的未提交工作（第三、四度 `agent-space-rumi` DIVERGED 事件），全程未提交，與本 session 平行存在。
2. item 59：本 session 新增，commit `b674a29`。
3. item 60／61：另兩個 session 各自新增並 commit（`e2cf05d` 等），本 session 核對時發現其 **ORPHANED**（檔案已存在並 commit，但 STATE.md 索引表當下缺列），已於 commit `47bebf9` 補上。
4. item 62：又一個不同 session（`C:\Users\Synology` 機器）新增，記錄「本機 clone 在測試合併/NAS 同步過程中被另一併發 session 即時搶進一個進行中的 `git merge`」——同一時間點仍是未提交狀態，且其寫入動作連帶把整份 `STATE.md` 的行尾字元從 LF 轉成 CRLF（推測是該機器的文字編輯/寫入方式所致），造成 `git diff` 一度顯示「全檔異動」的假性大改動，需额外用 `--ignore-all-space` 排查才能確認是行尾問題而非內容問題。
5. `archive/close-check-rumi-item-47-item-numbering-race-no-lock.md`（已結案項目）同一時間窗口內被另一個併發 session 自行追加一段文字，明確記載他們**也撞見了 item 60/61 的 ORPHANED＋短暫重複索引列**，並自行手動清掉重複——這代表「兩個 session 各自為同一組目標檔案新增一次索引列，造成暫時重複」這個具體症狀本輪**確實發生過至少一次**，只是被該 session 手動修掉，沒有留下可供事後稽核的「重複發生過」痕跡（因為修正本身也是直接覆寫，沒有另外記錄次數）。

這些都發生在**沒有任何鎖定或執行前偵測機制**的情況下：每個 session 各自读取當下的 `STATE.md`／`items/` 目錄、決定下一個可用的 item 編號、寫入、commit、push，彼此之間唯一的協調機制是「盡量讀最新內容再動筆」與「push 時自然會因 non-fast-forward 被擋下、需要重新 fetch+merge」這種被動式 git 層級保護——這對「編號本身是否衝突」「索引列是否重複新增同一個目標」完全沒有防護，純粹依賴每個 session 自己手動核對（本輪即是如此：靠步驟 5 規定的機械化核對才抓到 item 60/61 的 ORPHANED，而非系統性防止重複發生）。

## 為什麼 agent 不能直接處理

1. 這是對 `/close-check-rumi` command 本體（`04-commands/close-check-rumi.md` 或其委派對象）的流程設計變更，不是本次執行範圍內「記錄待辦」就能完成的動作——屬於 `asset-set` 治理的共用資產異動，需要走正式修改流程與使用者同意，不能由單次收尾執行順手修掉。
2. 設計方案本身有多種取捨，需要使用者裁示方向，例如：
   - **鎖檔案**：在 NAS working tree 建立一個執行中旗標檔（例如 `.close-check-rumi.lock`），執行前檢查是否已有其他 session 持有鎖、逾時或異常結束如何釋放鎖、是否要允許強制搶鎖等——這涉及可靠性與使用者體感（鎖卡死時如何自救）的權衡。
   - **執行前偵測**：執行前先比對 `git log` 近期 commit 時間戳記／`git status` 是否有其他 session 的未提交內容，偵測到疑似併發時提示使用者或自動延後——這不保證完全避免碰撞（偵測與實際寫入之間仍有競爭窗口），只能降低機率。
   - 兩者也可以並存，或改用更輕量的「寫入前重新讀取＋重試」策略（樂觀鎖），設計細節與可接受的複雜度需要使用者定奪。
3. 是否值得投入（相對於目前「靠步驟 5 機械化核對事後抓漏」這個已經在運作、且本輪證實有效的補救機制）也是優先序判斷，需要使用者衡量頻率（本輪單次執行就撞見至少 4 個併發 session）與修復成本。

## 建議下一步

1. 使用者裁示是否要替 `/close-check-rumi` 加上鎖檔案機制、執行前偵測機制，或維持現狀（僅依賴步驟 5 的事後機械化核對 + git push 的被動保護）。
2. 若決定要做，依既有慣例走 `asset-set` 正式異動流程（記錄候選項目 → 取得同意 → 修改 → 必要時 QA），不得由單次 `/close-check-rumi` 執行直接修改 command 本體。
3. 可一併評估是否要把「本輪撞見的重複索引列／ORPHANED 事件」固化成步驟 5 機械化核對的常態選項之一（例如核對時順便偵測「同一個目標檔案路徑出現超過一次」並自動報告，而不只是現行的 ORPHANED/DANGLING 兩種檢查）。

## 關聯

- [[close-check-rumi-item-59-concurrent-session-and-ignorenoise-recurrence]]（本待辦最初以建議下一步第 3 點的形式提出，本項目將其獨立列為高優先權正式待辦）
- [[close-check-rumi-item-47-item-numbering-race-no-lock]]（既有結構性問題，本項目是其具體解法待辦化）
- [[close-check-rumi-item-60-agent-space-rumi-native-commit-blocked-by-classifier]]／[[close-check-rumi-item-61-agent-workspace-native-commit-blocked-by-classifier]]（本輪實際撞見的 ORPHANED／重複列具體案例）
- [[close-check-rumi-item-62-local-clone-live-mid-merge-collision-with-concurrent-session]]（同一時間窗口內的另一併發碰撞案例，連帶造成行尾字元格式異動）

## 2026-10-06 補充：又一次實際碰撞，這次是「push 前偵測到位」的對照案例（成功而非事後補救）

來源：本輪（`C:\Users\Synology` 機器）七步版本 `/close-check-rumi` 步驟 1／5 執行期間。

本次撞見的併發 session（commit 訊息自稱「Co-Authored-By: Claude Sonnet 5」）同時新增了 item 67
（`close-check-rumi-item-67-executions-execute-targets-tmp-scratch-debris-cleanup-policy.md`）
並修正了 `STATE.md` 的行尾字元慣例（統一為 CRLF，其 commit message 明確寫出「to avoid a spurious
whole-file diff for the concurrently active session also editing this file」——代表對方session
當下已經偵測到本 session 的存在）。本 session 的因應方式：

1. push 前固定執行的 `git fetch`+`rev-parse` 比對（本 command 既有習慣，非新機制）即時發現本機
   落後 2 筆 commit。
2. 因本機尚有未 commit 的目標檔案異動（`STATE.md` 一行＋`item-58` 補述），`git merge --ff-only`
   依 git 原生保護機制正確拒絕（偵測到本機未提交異動會被覆寫），而非靜默覆寫或衝突。
3. 用 `git restore` 捨棄尚未提交的 `STATE.md` 異動（內容單純、可零成本重打），保留無衝突風險的
   `item-58` 檔案異動，完成 fast-forward 合併。
4. 針對 `STATE.md` 重新讀取合併後最新內容、重新套用同一筆異動（目標列內容未被對方觸及，無衝突），
   重新核對 diff 乾淨後才上傳＋commit+push。

本次全程**沒有真正的內容衝突或資料遺失**，純粹是「兩個 session 同時想 commit 同一份高流量索引檔」
的時序碰撞，靠「push 前必查 fetch」＋「遇阻就捨棄未提交異動重做」這個手動反應流程全身而退——但
也完整印證本項第 17 行所述「純粹依賴每個 session 自己手動核對」的脆弱性：這次能全身而退是因為
本 session 剛好在每次 commit 前都習慣性 `git fetch` 核對，換一個沒有這個習慣的執行脈絡，同樣的
時序碰撞就會直接變成 §17 描述的「靜默覆寫」事故。不改變本項既有優先權判斷，僅作為第 5 個併發
碰撞實例補充佐證。

## 結案（2026-10-08）

使用者裁示結案：由 [[close-check-rumi-item-94-prevention-concurrent-peer-wip-and-numbering]] 取代（步驟 2 live-peer 30 分鐘跳過規則、時間戳加短 hash 編號、腳本冪等補索引列）。僅剩「兩個 session 同一秒動手」的極小窗口，不另建鎖；若再出現實際碰撞即重開。
