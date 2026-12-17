# SOP — NIKKE 限時活動樣板圖重抓

> 2026-11-22 使用者答「整份搬到 nikke 專案（建議）」：本檔原在 `skills/game-fix/references/sop-nikke-limited-event-recapture.md`，因幾乎全是 Nikke 專用（使用者：「這個東西要記在遊戲的專案不是記在 game-fix」），整份搬到此；內容原封未動。通用的樣板圖重抓限制仍在 game-fix 的 `references/sop-template-recapture.md`，其「背景知識／偵察腳本骨架／grid 裁圖」等做法段落在 game-fix 專案 `runtime/PROCESS_LOG.md`。

## 版本沿革

> **狀態：v0.4.0，通用的樣板圖重抓機制已抽出到 `game-sikulix-template-recapture`（2026-07-26，用 NIKKE `Balalink()` blablalink.com 改版案例驗證過抽出後的新 skill 好用）。本 skill 現在只保留「限時活動」這個情境專屬的內容：觸發條件、MissionSpe 案例、活動導航的特殊風險。實際重抓圖的完整 SOP（偵察腳本、grid裁圖、pic_click機制、部署踩雷）都在 `game-sikulix-template-recapture`（本次搬遷後對應 `sop-template-recapture.md`），本 skill 只補充限時活動這個情境獨有的判斷，兩者搭配使用。本 skill 為 Nikke 專用；GF2 若遇到限時活動改版，另立獨立 SKILL 處理。**
>
> NIKKE 的 PROJECT MATIS 活動已完整實戰驗證一輪（含裁圖、寫回、部署、兩次 Dropbox 檔案鎖排查）。

## 執行流程

本 SOP 的重抓圖/裁圖/驗證/部署機制完全沿用 `sop-template-recapture.md`（原 `game-sikulix-template-recapture` skill，2026-09-22 搬遷）的通用 SOP（該檔案 §0-§7），**請先讀那份**（含：為什麼不能直接跑 Nikke.py 去截圖、偵察腳本骨架、首頁座標系統、grid裁圖、導航等待技巧、pic_click隨機點擊機制、裁圖收窄原則、寫回前 findAll 驗證、部署檔案鎖排查）。

以下只補充「限時活動」這個情境獨有的部分：

### 限時活動特有：先看舊圖找語意對照（案例：NIKKE MissionSpe，WAVE TO YOU → PROJECT MATIS）

不要只從 `MissionSpe()` 的呼叫順序猜每個變數的用途——**打開舊活動（過期前）留下的樣板圖片直接看內容**，才知道每個變數實際對應畫面上什麼元素。

實測案例（NIKKE，舊活動「WAVE TO YOU」→ 新活動「PROJECT MATIS」）：

| 變數 | 舊圖內容 | 推論出的角色 |
|---|---|---|
| `MissionSpeIcon` | 大廳活動橫幅小圖（文字/角色圖案） | 大廳進入活動的橫幅貼片 |
| `MissionSpeEnterPage` | 活動 Logo 文字（如「WAVE TO YOU」） | 活動主頁上的活動名稱 Logo，純粹當「已到達主頁」的存在確認，點擊無實質作用 |
| `MissionSpeMission` | 「STORY I / STORY II」章節分頁 | **不是任務/ENTER按鈕**，是某種「已到達主頁」的存在確認點，新活動不一定有一樣的章節分頁機制，可以換成任何穩定存在、點擊無副作用的主頁元素替代 |
| `MissionSpeMissionEnter` | 「ENTER」按鈕文字 | 真正把你從活動主頁帶進關卡清單的按鈕 |
| `MissionSpeMissionRepeat` | 關卡清單裡**特定關卡編號的小圖**（如「11」） | 不是隨便一關，是鎖定「特定關卡編號」的樣板圖——代表舊設計本來就要指定某個固定的可重複刷的關卡，不是每次都要重新判斷 |
| `MissionSpeChallenge` | 「挑戰」分頁文字 | 活動主頁上的「挑戰」分頁按鈕，跟今天的活動主頁佈局直接對得上 |
| `MissionSpeDailyGet` | 「簽到印章」圖示 | 每日簽到功能的入口，**只有大型活動才有**，小型活動可能沒有這個功能 |
| `MissionSpeDailyGetCheck` | 「全部領取」紅色按鈕 | DailyGet 點進去後的通用「全部領取」按鈕 |

**如果新活動沒有 DailyGet/DailyGetCheck 對應的功能**（判斷依據：探過主頁後找不到簽到/印章相關的東西，或使用者確認「這次是小活動沒有簽到印章」），**這兩個變數這次直接跳過不動，保留舊檔名**——反正舊檔名已經過期，`pic_click` 找不到會自然 timeout 後跳過，不用勉強找東西湊。

「存在確認用」變數（如 `MissionSpeMission`）沒有直接對應時的判斷準則，見 `sop-template-recapture.md` §6.2（通用規則：必定可見+點擊無副作用兩條件）。

### MISSION 快速戰鬥要打哪一關（2026-11-27 使用者：「應該要打11關的,結果打了第九關」）
- 指定關卡＝第 11 關（Hard 頁籤，關卡列表 Event 09／10／11／12）。
- 11-27 事實：關卡列表有多列帶同樣的重複圖示（蛋形圖示同時在 Event 09 與 11），舊樣板點到第 9 關；改用含數字 11 的 `MissionSpeSkyEvent11.png`（200x80）。點下去後面板標題 `1-11 EVENT` 為第 11 關，`1-9 EVENT` 為第 9 關。

### 偵察必須走「程式實際的進入路徑」（2026-11-02 MARIA-n 教訓）

偵察新活動時，**第一步讀 `MissionSpeEnter()` 實際怎麼進**（`BackTitle()` → 點大廳的 `MissionSpeIcon` → 出現 `MissionSpeEnterPage` 才算進入），偵察就照同一條路走、同一批畫面截圖。**不要自己發明路徑**：

- 不點大廳右側「活動」按鈕／活動頁面清單——程式根本不經過那裡，那邊的畫面截了也不能拿來裁 `MissionSpeIcon`／`MissionSpeEnterPage`；而且活動清單頁點橫幅會觸發載入畫面（Missilis／PILGRIM），白白耗時。
- 不點大廳左上輪播橫幅（會輪播，點到的常是招募頁，11-02 誤點進了招募）。
- 大廳有彈出公告／招募視窗時，先關掉（公告視窗的 X 在視窗右上），再截大廳；看不到活動橫幅時，先對照上一檔活動的 `MissionSpeIcon` 圖在大廳的位置（右下「作戰出擊」下方）找，不是去別的頁面找。
- **不要在偵察一次沒看到時就下「沒有新活動」的結論**：01:12 那輪偵察只看了被公告蓋住的首頁就說沒有新活動，使用者說有，實際大廳右下就有 MARIA-n 橫幅（活動頁面清單也列出 2026-10-29 00:00～11-19 03:59 UTC+8）。結論要等關掉公告、截到乾淨大廳、並對過 `MissionSpeIcon` 位置之後才能下。
- 偵察腳本留著當互動式命令迴圈（`cmd.txt` 收 `shot/click/wait/drag/quit`）時，**每個 click 都要對應到程式本來會點的東西**，不確定就先截圖再動，不要試探性亂點。

### 挑戰段：「快速戰鬥 → 進行戰鬥」中間有沒有確認框，依活動而異（2026-11-22 使用者告知）

使用者原話：「有些活動在這兩個步驟中間會多一張圖要多一次點擊，有些活動不用。」

- 有些活動點完「快速戰鬥」會跳出一張確認框（藍色「進行戰鬥」按鈕，樣板 `1778204322415.png`）要再點一次；有些活動沒有這張框，點完直接進行。
- 換新活動時，偵察挑戰頁要**實際走一次快速戰鬥**，看這個活動有沒有確認框、框上按鈕長怎樣，再決定挑戰段的樣板與分支；不要假設上一檔活動的流程照用。
- 判讀 log：new challenge 分支的 `1778204322415.png` wait Failed（空等 10 秒＋一張截圖）**在「該活動沒有確認框」時是預期現象，不是樣板壞掉**，不要因此重裁樣板。程式面成因見 nikke 專案 `items/todo-missionspe-enddate-f6.md` 的 2026-11-09 查證與 2026-11-22 裁示結果。
- 本條只是領域事實，改不改分支程式碼另走 item 裁示（動使用者既有程式需許可，規則 6）。

### 日期填法（唯一準則；2026-11-21 使用者糾正，之後任何 session 照此，不得自行推算）

兩個日期變數**時限不同**，不要混在一起：

| 變數 | 管什麼 | 填法 |
|---|---|---|
| `MissionSpeMissionEndDate` | **只有 MISSION（快速戰鬥）段**，每週四內容會變 | **下一個週四**（從今天往後最近的週四，例：11-21 週六 → 11-26）。到期後 MISSION 段跳過（印 `mission end date skip`） |
| `MissionSpeEndDate` | 整個 `MissionSpe()`，含挑戰、簽到等其他段，**時限都是到活動結束** | **活動結束日隔天**（`game_day < 該日才跑`：活動最後一天會跑、隔天起跳過）。活動通常週三是最後一天、週四換檔 → 填週四 |

- 活動結束日從畫面「剩餘 N 天」推（今天＋N 天＝最後一天），需與「週三最後一天」對得上；對不上或畫面沒有就問使用者，不猜。例：11-21 剩餘 11 天 → 12-02（週三）最後一天 → `MissionSpeEndDate` ＝ 12-03。
- **只有 MISSION 段是「下一個週四」**；挑戰／簽到不跟週四走（2026-11-21 使用者：「只有 mission 的時限是下一個星期四，其他挑戰簽到之類的，時限都是到活動結束」）。
- 歷史：上一個 session 把這兩者寫成互相矛盾（步驟 2 寫「EndDate＝週四當天」、另一節寫「EndDate＝活動結束日」），且沒有寫清楚「只有 MISSION 是週四」，造成 2026-11-21 被誤填。以本表為準。
- 暫停 MISSION 段＝把 `MissionSpeMissionEndDate` 設成當天（見下節 A）。
- 這些規則與理由**只寫在本檔與該專案 item，不寫進 `Nikke.py` 備註**（見 SKILL 規則 13）。

### 每週更新流程：換圖 → 自己實機跑到成功 → 收尾（2026-10-16 LITTLE WITCH TRICK 實戰整理；限時活動幾乎每週換一次，照這個順序做）

前提：使用者給新活動截圖／說「活動更新了」，或已過 `MissionSpeEndDate`。**不要走 `project-run` 的 Contract 流程**，這是例行維護，直接做。

| # | 動作 | 預期結果／判準 |
|---|---|---|
| 1 | 先看 `Nikke.py` 的 `MissionSpe*` 變數區塊（約 36–45 行）與舊圖語意（上方對照表），看新活動畫面逐項對應 | 每個變數都知道要換成哪個畫面元素；沒有對應的（如小活動無簽到）依上段規則保留舊檔名 |
| 2 | 改日期變數：**照上方「日期填法（唯一準則）」兩張表分開填：MISSION 段＝下一個週四、其他段＝活動結束日隔天，不要混用** | 例：11-21（週六）新活動剩 11 天 → `MissionSpeEndDate`＝12-03；MISSION 段恢復後 `MissionSpeMissionEndDate`＝11-26 |
| 3 | 裁新圖（grid 裁圖見 `sop-template-recapture.md`），命名沿用 `1792068300001.png` 式時間戳或語意名；用 `Finder` 離線在**大廳／活動首頁／各子頁截圖**驗證 | 新圖在目標頁命中、在其他頁（尤其大廳）無命中 |
| 3A | **大廳橫幅樣板（MissionSpeIcon）要避開橫幅左上的「沙漏＋倒數」徽章區**：活動最後一天（剩不到一天，推論）橫幅左上會出現黑底倒數徽章，蓋住 logo 上半部，樣板含該區就會 Failed 空轉（2026-12-02 15:09–17:40 實例：MissionSpeSkyIcon2.png 含「Sky」上半，被 10:19:27 徽章蓋住，找不到 160 次以上）。裁圖取不會被徽章蓋住的部分（例如「On the Rock」下半），並用**有徽章與無徽章兩種大廳截圖**離線驗證都命中。使用者 2026-12-02 裁示：「要加到sop」。 | 有徽章、無徽章的大廳截圖都命中新圖；仍須排程實跑確認 |
| 4 | 看使用者的 `Nikke.py` 檔尾 toggle 區塊（`try:` 內 `#MissionSpe()`／`#exit(0)`）：取消註解 `MissionSpe()` 與 `exit(0)` 只跑這個函式（見 `sop-run-validate.md` 情境 C） | `try:` 開頭已有 semaphore wait/lock，所以跑的時候會佔鎖，結束會釋放 |
| 5 | 先確認沒有別的 Nikke/GF2/PokeCard 在跑（`RemoteRun_lock.txt` 不存在）；PowerShell 背景跑：`Set-Location …\Sikulix-new\SKL; & .\runsikulix.cmd -r ..\Nikke.sikuli`（輸出導到 scratchpad） | lock 建立→刪除，`exit code 0` |
| 6 | 跑完看 `0AutoLog\Nikke_<日期>_Log.txt`（最新在最上）與 `Detail\` 同日 log（排序後看時間序）；**每個 Failed／Not Found 都對一張 `Detail\HHMMSS_*.png` 截圖**，不要只憑 log 推 | 進活動段看是否停在大廳；挑戰段看 `ChallengeStageNew`／`ChallengeStageCleared` 誰命中 |
| 7 | 失敗要查原因時，在 `MissionSpeEnter()`／挑戰頁 `wait(10)` 之後**暫時**加 `common.CapturePic(...) #DBG` 取畫面（CapturePic 檔名截成 22 字），跑完看圖再決定改什麼 | 看圖後決定 |
| 8 | 反覆「改→跑」直到整段走完（不是只有進活動段）。可接受的殘留：新活動沒有簽到時 `DailyGetCheck` 的一行 `Failed`；進活動偶發 Icon 點了沒進（迴圈 BackTitle 重試，多約 20 秒）；當天第二輪以上快速戰鬥沒票出現 `mission not run` | 其餘 Failed 必須有截圖解釋 |
| 9 | **收尾（常被忘記）**：①移除全部 `#DBG` 行 ②`MissionSpe()`／`exit(0)` 改回註解 ③**關遊戲：toggle 跑完遊戲還開在遠端，要補一次 `ExitAPP()`**（取消註解 `ExitAPP()`＋`exit(0)` 單跑，跑完再改回註解；`ExitAPP` 在 `Nikke.py` 約 1262 行，用工作列右鍵關遊戲後 `utility.CloseRemote()`） | `grep "#DBG\|#TMP" Nikke.py` 無輸出；檔尾 toggle 全是註解；log 有 `ExitAPP Start` 且無 `Fail`／`RebootRemote` |
| 10 | 寫回記錄：`nikke/items/todo-missionspe-enddate-f6.md`（或當週新 item）追加實跑事實、`STATE.md` 限時活動列、`runtime/PROCESS_LOG.md`。 | 無「已修復」字樣，除非 live 實跑看到成功 |

## ⚠️ TODO（尚未實測，之後補上）

1. **完整端到端驗證**：目前的 `MissionSpe()` 更新是根據靜態截圖分析+手動導航拼湊出的最佳推論（尤其 `MissionSpeMission` 換成主頁上一個穩定存在的替代元素，不是原本語意對應的章節分頁），還沒有讓正式 `Nikke.py` 真的完整跑過一輪 `MissionSpe()` 確認全程順利。等下次 `RebootV4` 觸發 `Nikke` 執行，要看 log 裡 `MissionSpe` 相關紀錄確認。


## Mission Pass 換活動：提醒與重抓圖（2026-12-08 使用者：「pass 會常常變換／換了之後可能就要重新抓圖／這個活動變更提醒跟換圖機制也是要列入規劃」）

提醒來源：`/game-log-review nikke` 看到下列任一行就告知使用者。

| log | 代表 |
|---|---|
| `MissionPass_pass popup not recognized, recapture needed` | 點開了橫幅，畫面上認不得「任務／獎勵」分頁圖 |
| `MissionPass_red dot but claim button gray` | 分頁認得，但領取鈕位置或樣子可能變了 |
| `MissionPass_banner cycle done, red dot remains` | 整圈輪完紅點還在 |

| # | 動作 | 預期結果／判準 |
|---|---|---|
| 1 | 打開 `Detail\` 同一時間的 `*_MissionPass*.png` | 看得出是新版型、還是載入中或別的視窗蓋住 |
| 2 | 新版型：用該圖裁 `PassTabReward.png`（任務頁時看到的獎勵分頁）／`PassTabTask.png`（獎勵頁時看到的任務分頁）；舊圖封存到 OldData | 離線 `Finder`：目前頁命中 ≥0.90、另一頁 <0.90 |
| 3 | 版面位置有變：核對 `MissionPassVisitNew` 以分頁圖為原點的位移（任務紅點 +330、獎勵紅點 +104、領取鈕 +113,+540、關閉 +317,-219） | 位移落在畫面上的對應元素 |
| 4 | 單跑 `MissionPassClaimNew()`，跑完 `ExitAPP()` 再放鎖 | log 有 `MissionPass_open pass`、`claim all`、`Done`，沒有上表三行 |

2026-12-08 離線量測（兩種版面）：現行兩張分頁圖在目前頁 0.96～1.00、另一頁 0.82～0.84。換主題色／角色圖的 pass 沿用同一套分頁圖即可；版型改了才需要重抓。

`InfinitePass()` 用自己的數字樣板圖，異常看 `LOG-COMPLETION-MARKERS.md` 的 InfinitePass 列。