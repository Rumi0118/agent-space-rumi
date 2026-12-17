# /game-log-review 完整流程（agent 整理版，非使用者原話）

2026-11-22 第 7 輪 simply-check：指令本文中指不到使用者逐字原話的細步驟，整份搬到這裡供查閱；指令本文只留有出處的部分。以下為搬出前原文。

# game-log-review

跨 Nikke/GF2/PokeCard（及 Ankulua/Bahamut 視情況）的例行 log 檢查流程：蒐集近期 log → 判讀新症狀／既有症狀延續 → 寫回該專案的 `STATE.md`／`items/`／`runtime/PROCESS_LOG.md` → 若發現牽涉效率改善或程式碼修法的構想，整理成規劃回報使用者，**不直接動手**。這是把「讀log並記錄運作狀態」「檢查今天跑的結果」這類重複性使用者指示固定下來的流程，取代每次憑記憶重新決定要查什麼、記去哪裡。

## 觸發方式

```
/game-log-review <project> [天數]
```

- `<project>`：`nikke`／`gf2`／`pokecard`／`ankulua`／`bahamut`
- `[天數]`：選填

---

## 0. 前置

1. 讀該 project 的 `project/repeatable/game-automation/<project>/agent/AGENT.md` → `PROJECT.md` → `STATE.md`，依各專案既有讀取順序規則——不要跳過直接開始查 log。這是 `commands/game-shared-change-guard.md` §0 那條「動手前必讀、不因為自覺已經很熟就跳過」鐵律的 log-review 版本。
2. **先把專案目標寫在回覆第一行，之後每個動作都對照它**（2026-10-27 使用者裁示，避免偏離主軸；Nikke／GF2／PokeCard 等 game 點擊專案目標概念相同）：讀該 project `README.md` 的「目標」段（`STATE.md` 的「目的」只有一句，不夠），用一句話複述。這類專案的目標都是：維護該 game 的點擊腳本，持續追蹤 log 裡的 fail／異常，逐項查成因，決定修、接受或延後，直到收斂。之後的流程只做這幾件事：**查事實 → 記進 item → 決定 fix／accept／defer**。遇到下列情況代表偏離主軸，停下來回到目標：
   - 在談排程器、lock、行程、單跑時間窗等**執行手段**的細節，卻沒說清楚它對應哪個症狀、要補什麼證據。
   - 給使用者一堆「方案選項」，但使用者讀完不知道這是為了查哪個問題。
   - 要使用者做決定時，沒先講「這是目標中的哪一項」。
   每次需要使用者裁示，先講目標與對應的症狀，再講選項。

## 1. 蒐集 log

**步驟 0（2026-11-22 使用者：「重點是不要影響到每天排程進行的內容」）：先確認正式 `<X>.py` 有沒有測試／驗證用內容殘留**；有就是正式流程可能沒跑，先當第一個問題回報並記進 item。

用 `C:\ClaudeCode\work-script\game-log-query\game-log-query.ps1`：

1. `-Action summary -Project <X> -Days N`：確認 run 次數／完成數／Real errors／噪音筆數
2. `-Action list-runs -Days N`：確認每輪 Start/End 時間、是否乾淨結束
3. `-Action hotspots -Days N -Top 10`：找出失敗頻率明顯高於其他目標的離群項
4. **`game-log-query` 只看本機 `0AutoLog`（約保留 2 天），已被 `push-log.ps1` 封存的日期它看不到、而且不會報錯**——`summary -Days N` 只回傳本機還有檔案的日期，天數往前超過就會靜默漏掉。要補看封存日：直接解析 NAS `\\192.168.14.14\OldData\00 Old Game Log\Record\<Project>_<日期>_Log.txt`（Detail 在 `Record\Detail\`），用 `Get-Content -Encoding UTF8`，自己數 `_Start`／`_End`、`Exception|Traceback|Error`、`Failed:` 次數、已知觸發關鍵字。每個日期都要對一次 `_Start` 與 `_End` 的數量。Start 比 End 多時：先在該輪主 log 找 `Exception Error`，再看排程器 log 的 `finished`／重新 `Triggered` 時間與該輪最後幾行（有沒有 `RemoteRun_lock.txt deleted.`）。觸發關鍵字清單要含 `RebootRemote`。
5. 若 summary 直接拋錯「找不到 log」，**不要當成「沒有異常」結案**——先查 NAS archive（`push-log.ps1` 的 `/MINAGE:1` 機制，超過1天沒更新會被歸檔到 OldData）跟 `game-scheduler` 自己的 log（排程是否被暫停）。

## 2. 對照既有 item，判斷新／舊症狀

對本輪撈到的每個異常目標（hotspots 離群項／新出現的 Failed 圖片／非乾淨結束的 run）：

1. 查該 project `items/todo-*.md` 清單比對
2. **已有對應 item** → 在該檔案**追加**一段新日期的驗證/重現記錄，不整篇重寫、不另開新檔案
3. **沒有對應 item** → 新建 `items/todo-<slug>.md`
4. 不論新建或追加，都依 `sikulix-maintain-method` 方法論 5（`commands/sikulix-maintain-method.md` §5）：同一時間窗內觀察到的多個不同症狀分開記錄，不編成單一因果故事；純事實記錄，無log/程式碼證據前不夾帶因果推論
5. 單次 `pic_click Found`／流程走完 ≠ 已驗證修好——套用 `commands/game-shared-change-guard.md` §C 判準（log 是被驗證對象本身，還是遊戲行為的代理指標），不在這步提早宣稱「已解決」「已修復」
6. 看到 log 裡的標籤（例如 `WhileForceBreak`）先回原始碼確認「這個標籤在什麼條件下才印」，再分類成異常／正常出口／上限到達，不要直接當異常記錄
7. 若回原始碼時發現程式碼本身的邏輯缺陷（例如沒賦值的 `finish + 1`），沿呼叫鏈確認所有層的回傳值後才寫成 item，並照本步驟第 4 點（方法論 5，無證據不編因果）與既有相關 item 分開記錄、互相連結
8. **檢查到問題就先記錄到 item，不留到最後、查證途中不中斷問使用者**（2026-10-20 使用者裁示；2026-11-05 改為結束後統一詢問）：每發現一個問題，查證完事實後當場寫進對應 item（追加或新建，規則見本步驟第 2、3 點），再往下查下一個；需要使用者裁決的事，詢問改在整輪運行結束後統一進行（見 §5 第 2 點）。
9. **同一張圖反覆 wait-Failed、或 Start≠End 的 run，打開失敗截圖看**（檔名＝`HHMMSS_<樣板圖>.p.png`＝失敗時間；本機在 `0AutoLogDetail`，已封存日在 NAS `RecordDetail`）。
10. **先找「第一個停止前進的點」，那之後的循環不是重點**（2026-10-25 使用者裁示）：run 沒跑完／跑太久時，先在主 log 找出**最後一個正常推進的功能與時間點**（之後再也沒有下一個功能的 log），把它當主要問題，回報與 item 都以它為主。其後的 `BackTitle` 逾時 → `ExitAPP` → `Reboot` 之類救援／fallback 循環，只用一句話帶過「之後進入救援循環、每圈約 N 分鐘」，**不逐時段（九點、十點、十一點…）列舉**，也不把救援路徑本身當成要修的問題——一開始不出錯就不需要 fallback。使用者指定時間窗時（例如「只看七點到八點」），只看該窗並逐段列耗時；窗內的空轉（無成功的重試、前一步沒收乾淨造成的失敗）另列，但要與「卡死點」分開講。回報時先答「從哪裡開始不能推進」，再列窗內空轉。

## 3. 寫回專案狀態

1. `STATE.md`：更新 log-summary 表格對應日期列（run數／完成數／errors／備註）
2. `STATE.md`「即時狀態」區塊：有需要使用者知道的進行中狀態（例如排程暫停、新發現未結案）才更新；事件確認解決後改寫成結案摘要，不要留著舊的未解決措辭
3. `runtime/PROCESS_LOG.md`：append 新一節（日期＋目標／做了什麼／產出／未完成，比照既有格式）

## 4. 若發現牽涉「效率改善」或「程式碼修法」構想——先查方法論，不要直接寫方案

1. 構想整理成「規劃」（可行選項＋各自的已知風險）寫進對應 item，**review 過程中不中斷詢問、不動手實作**；整輪結束後依 §5 第 2 點詢問，確定要做的才動手。

## 5. 回報

1. 給使用者的回覆以專案目標一句話開頭（§0 第 2 點），並說明每個症狀對應目標的哪一項；涵蓋：這輪 run 的結果摘要（乾淨次數／異常次數）、新／延續症狀各自的 item 連結（問題都已先記進 item）、。不在回覆裡使用「已修復」「已解決」等定性完成用語，除非步驟 2 的驗證判準已經滿足。

2. **運行結束後的裁示詢問**（2026-11-05 使用者裁示）：回報送出後，若有要使用者裁決的事，用 `AskUserQuestion` 口語化地問（像跟人講話，選項寫白話）。

## 邊界

- 本 command 只做「查 log、記錄、提出改善構想」，不涉及實際程式碼修改
