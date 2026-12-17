# wait-click Fail 追蹤

> **背景（使用者 2026-09-09 定調，屬 `agent/AGENT.md` 硬性規則 8）**：
> 會設定成 `method="wait"` 的 `pic_click`，都是流程作者認定「一定會發生」的確定連續步驟，不是可有可無的分支判斷。
> 所以只要出現 `[pic_click][wait] Failed`，就代表流程本身有問題（畫面狀態跟預期不符、缺判斷分支、時機不對等），
> **不是雜訊，不能略過**。目標是逐一排查根因、把對應的判斷邏輯補對，讓 Failed 次數趨零。
> **禁止**把出問題的 `wait` 改成 `exist`（那只是讓「找不到」不再拋出/計入失敗，掩蓋問題本身，不是修復）。
>
> 這份文件逐日累積：每次「檢查今天的 log」時，把新的 `[pic_click][wait] Failed` 事件記錄進來，
> 附上發生位置（函式/行號）、log 前後文、對應 `runtime/evidence/` 截圖的根因判讀、處理狀態。
> `open` 代表根因已查清但程式碼還沒改；`fixed` 代表已經改程式碼且部署；`fixed-verified` 代表部署後又有真實一輪跑到同一段沒有再 Failed。
>
> **跟系統層對齊**：這個政策是跨全部遊戲腳本的（`AGENT.md` 硬性規則 8 只是 GF2 本地重申）。
> 同一天（2026-09-09）已經做了跨腳本的第一輪蒐集＋整理，
> 涵蓋 Nikke/GF2/PokeCard/Ankulua/Bahamut 全部 5 支腳本的 09-08 一天份 Failed（共 66 筆，GF2 這 1 筆包含在內），
> 見 `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`（原 `sikulix-game-automation` 專案拆解後，這份追蹤改用 CONTRACT.md 格式），
> 原始清單見同目錄 `evidence/2026-09-08-waitclick-fail-catalog.md`，
> 也已經記進根目錄 `TODO.md`（`[遊戲點擊] wait-click fail 逐步收斂（長期工程，一步步來）`）。
> 這份 GF2 本地文件跟系統層catalog的分工：**系統層 catalog 負責跨遊戲盤點+排優先序，這份文件負責 GF2 這邊每一筆的深度根因追蹤**（截圖比對、程式碼行為分析），已把這篇的根因回填進 catalog 的 GF2 那列，兩邊不用重複維護同一份內容。

---

## 2026-09-08

| 時間 | 目標圖 | 位置 | log 前後文 | 根因（已用截圖驗證） | 狀態 |
|---|---|---|---|---|---|
| 22:00:43 | `1755769139373.png`（一鍵祝福按鈕） | `GetReward()` 第二個 `GetRewardFriendHelp` 區塊，`GF2.py:630`（前一行 `1755769090766.png`「動態」分頁已成功點入） | 21:59:10 前一輪已記過 `GetRewardFriendHelp_Complete` → 22:00:43 這輪 Failed（等滿 10 秒）→ 22:01:05 仍照樣記 `GetRewardFriendHelp_Complete`（**流程無視這次失敗，照樣往下標記完成**，是額外發現的第二個問題，見下方） | 截圖（`evidence/2026-09-08-wait-click-fails/`）顯示「好友-動態」列表，畫面明確顯示「每日祝福次數：3/3」——當天祝福次數已用滿，沒有可點的「一鍵祝福」按鈕，圖片必然找不到 | **open**：需要在 `GF2.py:630` 前補「祝福次數是否已滿」的判斷（例如先用 `exist()` 或讀取次數文字，滿了就跳過這段，不要硬等一個不存在的按鈕）；另外 `GetRewardClick()`/`savelog Complete` 目前不檢查前面的 `pic_click` 到底有沒有成功，同一輪任何一步 Failed 都會被靜默吞掉、照樣記完成，這個「Failed 之後仍宣稱 Complete」的模式本身也該一併檢討（可能不只這一處） |

---

## 2026-09-09

今天（截至 09:22，GF2 只跑了 06:14:45～07:08:55 這一輪，`GF2_End` 正常結束）主 log **零筆** `[pic_click][wait] Failed`。

順帶補一個對昨天根因判斷的佐證：今天這輪 `GetRewardFriendHelp_Complete` 出現兩次（07:05:04、07:07:09），對應 `GF2.py:623-627` 跟 `628-632` 兩個區塊都跑到底，包含昨天失敗的那個 `1755769139373.png`（一鍵祝福）所在的第二區塊——沒有 Failed，代表今天祝福次數還沒用滿，按鈕存在、點得到。跟昨天「次數滿了才會找不到」的根因判斷一致（不是圖片本身壞掉或改版）。

若晚一點 GF2 再跑一輪（比照 09-08 一天兩輪的模式）且撞到同一顆「祝福次數已滿」問題，會補記在這裡；目前先記錄「今天到目前為止乾淨」這個事實。

---

## 2026-09-11 ~ 2026-09-15（2026-09-17 session 補查，NAS 已封存的 5 天份）

> 本機 `0AutoLog` 只留 2 天（09-16、09-17），09-11~09-15 這 5 天已封存到 NAS
> (`\\192.168.14.14\OldData\00 Old Game Log\Record\`)，本次直接讀 NAS 檔案補查。
> 09-16、09-17 兩天（本機＋`game-log-query.ps1 hotspots`）**0 筆** `[pic_click][wait] Failed`，不另立表。

| 日期 | 時間 | 目標圖 | 位置 | log 前後文 | 根因判讀 | 狀態 |
|---|---|---|---|---|---|---|
| 09-11 | 22:17:27 | `1755769139373.png`（一鍵祝福按鈕） | `GetReward()` / `GF2.py:630` | 深夜輪，緊接著仍照樣往下跑 | 同 09-08 已查明根因：**祝福次數已達 3/3 上限，按鈕本來就不存在**，非圖片過期 | `open`（根因沿用，未改碼） |
| 09-12 | 21:32:25 | `1753838602480.png` | `Guild()` 呼叫 `FinishBattle()` / `GF2.py:283` | 前一行 `Guild_Complete guild daily mission`／`Guild_Guild end` 照樣記錄，流程未中斷 | **新位置，根因未查**——`FinishBattle()` 目標圖，可能是戰鬥結算畫面判斷時機問題 | `open` |
| 09-12 | 21:37:05, 21:37:17 | `1753840575956.png` ×2（連續兩次） | `LimitEvent()` **`SpecialEnter1` 區塊**（`GF2.py:397-398`） | 21:37:56 記 `LimitEvent_Complete LimitEvent daily mission`（`LimitEvent` tag，非 `LimitEvent_2`，確認是這個區塊，不是 F3 講的已過期 `SpecialEnter2` 區塊） | **重要更正**：F3 記錄時（08-28）`SpecialEndDate1=2026-08-06` 已過期；查現在原始碼 `SpecialEndDate1` 已被改成 `2026-09-17`（今天到期）——這個區塊目前是**活動中**，不是靜默跳過。這裡連續 2 次 Failed 可能代表活動畫面又改版、樣板該重抓 | `open`（新位置＋F3 認知過期，見下方 F3 更正） |
| 09-12 | 22:30:05 | `1755769139373.png`（一鍵祝福按鈕） | `GetReward()` / `GF2.py:630` | 同 09-11 模式 | 同上，祝福次數已滿 | `open`（根因沿用） |
| 09-13 | 23:44:36 | `1755769139373.png`（一鍵祝福按鈕） | `GetReward()` / `GF2.py:630` | 同上模式 | 同上，祝福次數已滿 | `open`（根因沿用） |
| 09-14 | 06:16:58 | `1764433355552.png` | `LivingRoom()` 收過剩點數區塊 / `GF2.py:226` | 緊接著仍記 `LivingRoom_Get dispatch revenue reawrd`，流程未中斷 | **新位置，根因未查** | `open` |
| 09-14 | 07:12:24 | `1753847720061.png` | `ExitAPP()` 關閉啟動器 / `GF2.py:701` | 緊接 `GF2_End`、lock 檔刪除，是該輪收尾最後一步 | **新位置，根因未查**；發生在收尾階段，對當輪任務完成度影響低 | `open`（低優先） |
| 09-14 | 23:51:48 | `1755769139373.png`（一鍵祝福按鈕） | `GetReward()` / `GF2.py:630` | 同上模式 | 同上，祝福次數已滿 | `open`（根因沿用） |
| 09-15 | 22:11:04 | `1754359655007.png` | `GetReward()` 每日獎勵區塊 / `GF2.py:602` | 前一行 `GetReward_Start`，後續仍記 `GetRewardDaily_Complete` | **新位置，根因未查** | `open` |
| 09-15 | 22:15:38 | `1755769139373.png`（一鍵祝福按鈕） | `GetReward()` / `GF2.py:630` | 同上模式 | 同上，祝福次數已滿 | `open`（根因沿用） |

**額外觀察（再次印證 09-08 就發現的模式）**：以上 12 筆 Failed，**每一筆事後流程都照樣往下記錄對應的 `Complete`／下一階段 log**，沒有任何一次因為 Failed 而中斷或改變分支——`AGENT.md` 硬性規則 8 旁記的「Failed 之後仍照樣宣稱 Complete」這個系統性模式，在這 5 天的樣本裡沒有例外，仍待盤點 GF2 其他函式是否普遍如此（未逐一建檔，見下方待排查清單）。

**F3 更正（見 `RESUME.md` F3）**：原 finding 記錄 `SpecialEndDate1=2026-08-06`／`SpecialEndDate2=2026-08-26` 均已過期。查證現在原始碼，`SpecialEndDate1` 已被改成 `2026-09-17`（今天到期），代表這段期間使用者已經處理過一次活動更新，該區塊目前仍在跑（不是「靜默跳過只剩前線推進」）；`SpecialEndDate2` 仍是 `2026-08-26`，這段確實還是過期、持續靜默跳過。F3 的「兩段皆過期」敘述已不準確，需要更新。

---

## 2026-09-20 ~ 2026-09-27（2026-09-27 session 例行查 log 補記）

> 本機只留 09-26、09-27，09-20~09-25 已封存到 NAS，直接讀 NAS 檔案補查。

| 日期 | 時間 | 目標圖 | 位置 | 根因判讀 | 狀態 |
|---|---|---|---|---|---|
| 09-20 | 22:16:22 | `1755769139373.png`（一鍵祝福） | `GetReward()` | 已知根因：祝福次數已滿 | `open`（根因沿用） |
| 09-20 | 06:59:58 | `1781015492220.png` | `GetReward()` `GetRewardFar` 迴圈（`while common.pic_click("1755574967376.png"...)`） | **新位置，根因未查** | `open` |
| 09-21 | 11:03:18 | `1781015492220.png` | 同上 | 同上 | `open`（根因沿用） |
| 09-21 | 09:49~10:51（4 輪，每輪 4 張） | `1767841317272/1352450/1373487/1388816.png`（`libs/utility.sikuli/`） | `utility.RebootRemoteByChrome()` | **與 [[todo-f6-0827-reboot-loop-rootcause]] 09-21 回歸同一組事件，詳見該檔，這裡不重複記** | 見 F6 |
| 09-22 | 22:20:34 | `1755769139373.png` | `GetReward()` | 已知根因 | `open`（根因沿用） |
| 09-22 | 22:16:19、22:16:37 | `1755575009965.png` ×2 | `GetRewardFar` 迴圈（`GF2.py:630`，緊接在 `1781015492220.png` 之後） | **新位置，跟 `1781015492220.png` 同一迴圈**，見下方截圖分析 | `open` |
| 09-22 | 22:17:00 | `1781015492220.png` | 同上迴圈 | 同上 | `open` |
| 09-23 | 23:49:22 | `1755769139373.png` | `GetReward()` | 已知根因 | `open`（根因沿用） |
| 09-24 | 07:51:27 | `1781015492220.png` | `GetRewardFar` 迴圈 | 同上 | `open`（根因沿用） |
| 09-24 | 06:20~06:41（2 輪，每輪 2 張） | `1767841388816/1373487.png`（`libs/utility.sikuli/`） | `utility.RebootRemoteByChrome()` | 同 09-21，見 [[todo-f6-0827-reboot-loop-rootcause]] | 見 F6 |
| 09-25 | 22:02:54 | `1755769139373.png` | `GetReward()` | 已知根因 | `open`（根因沿用） |
| 09-25 | 06:28:20、06:29:07、06:29:53 | `1753844625145.png` ×3 | `MissionPVP()` `FinishBattle()` 判定（`GF2.py:580-585`，OCR「less」分支的 `WhileForceBreak` 重試迴圈內） | **新位置，根因未查**——連續 3 次間隔約 40~90 秒，像是同一場戰鬥的判定畫面反覆等不到 | `open` |
| 09-26 | 01:35:47 | `1755769139373.png` | `GetReward()` | 已知根因 | `open`（根因沿用） |
| 09-27 | 12:23:36 | `1781015492220.png` | `GetRewardFar` 迴圈 | 見下方截圖分析——**已有畫面證據** | `open` |
| 10-09 | 06:57:38 | `1781015492220.png` | `GetRewardFar` 迴圈（`GF2.py:636`） | 截圖 `065738_1781015492220.p.png`（已開圖，複本在 `runtime/evidence/2026-10-09-dispatch-guard-false/`）＝「拂曉之光補給包」六選一對話框（左上「坍塌晶條」打勾、取消／開啟鈕），與 09-27 同一畫面；同輪後續 `06:57:59 GetRewardFar_Get All` 照常印出。**本表 09-28～10-08 沒有逐日盤點，這列只代表 10-09 這一輪。** | `open`（根因沿用） |
| 10-09（晚上輪） | 23:59:42 | `1755769139373.png`（一鍵祝福） | `GetReward()` / `GF2.py:630` | 同 09 月模式，沒開圖；沿用 09-08 已查明根因（祝福次數已滿） | `open`（根因沿用，**這輪沒重新核對次數**） |
| 10-10 | 06:49:29、06:50:16、06:51:02 | `1753844625145.png` ×3 | `MissionPVP()` `FinishBattle()` 判定（`GF2.py:584`／`600` 一帶） | 截圖 `064929_1753844625145.p.png`（已開圖）＝PVP 對手列表，第一張卡片（applekirby）蓋綠色「挑戰成功」、右上票券 2/3、免費刷新 4/5，**沒有結算畫面**；前一步 06:49:18 `EnterPVPBattle_WhileForceBreak`，Failed 後 06:51:38 `MissionPVP battle limit reached`、06:55:14 `MissionPVP_Already complete`。與 09-25（×3）、09-30（×3）同位置同模式，樣板為何比不到結算畫面沒有證據 | `open`（模式再現，原因沿用未查） |
| 10-10 | 22:03:26 | `1755769139373.png`（一鍵祝福） | 同上 | 沒開圖，沿用已知根因 | `open`（根因沿用） |
| 10-11 | 22:15:31 | `1755769139373.png`（一鍵祝福） | 同上 | 沒開圖，沿用已知根因 | `open`（根因沿用） |
| 10-12 | 07:12:21 | `1781015492220.png` | `GetRewardFar` 迴圈（`GF2.py:649`） | 截圖 `071221_1781015492220.p.png`（已開圖）＝「拂曉之光補給包」六選一對話框（左上「坍塌晶條」打勾、取消／開啟鈕），與 09-27、10-09 同一畫面（第 3 個有畫面證據的樣本） | `open`（根因沿用） |
| 10-13 | 03:20:18 | `1755769139373.png`（一鍵祝福） | 同上 | 截圖 `032018_1755769139373.p.png`（已開圖）＝好友「動態」列表、「每日祝福次數：3/3」、各列祝福鈕皆灰，沿用已知根因（次數已用完） | `open`（根因沿用） |
| 10-13 | 05:36:12、05:36:59、05:37:46 | `1753844625145.png` ×3 | `MissionPVP()` `FinishBattle()` 判定 | 截圖 `053746_1753844625145.p.png`（已開圖）＝PVP 對手列表，第一張卡片蓋綠色「挑戰成功」、票券 2/3、免費 5/5，沒有結算畫面；與 09-25／09-30／10-10 同位置同模式，樣板為何比不到結算畫面沒有證據 | `open`（模式再現，原因沿用未查） |
| 10-13 | 05:57:35 | `1781015492220.png` | `GetRewardFar` 迴圈 | 沒有截圖檔（`055735_…` 不存在），只有 log：前 12 秒 `1755575009965.png` Found，Failed 後 05:57:40 又 Found；沒有畫面證據，位置同 09-20／10-09／10-12 | `open`（根因沿用，本次無畫面） |
| 10-14 | 00:01:37 | `1781015492220.png` | `GetRewardFar` 迴圈 | 截圖 `000137_1781015492220.p.png`（已開圖）＝「拂曉之光補給包」六選一對話框（左上「坍塌晶條」打勾、取消／開啟鈕），與 09-27、10-09、10-12 同一畫面（第 4 個有畫面證據的樣本）；實際日期是 10-13 日檔、時鐘已過午夜 | `open`（根因沿用） |
| 10-14 | 00:05:11 | `1755769139373.png`（一鍵祝福） | 同上 | 截圖 `000511_1755769139373.p.png`（已開圖）＝好友「動態」列表、「每日祝福次數：3/3」、祝福鈕皆灰，沿用已知根因（次數已用完） | `open`（根因沿用） |
| 10-14 | 07:15:02 | `1781015492220.png` | `GetRewardFar` 迴圈（07:14:31 `Get Action`～07:15:25 `Get All`） | 截圖 `071502_1781015492220.p.png`（已開圖）＝「拂曉之光補給包」六選一對話框（左上「坍塌晶條」打勾、取消／開啟鈕），與 09-27、10-09、10-12、10-14 00:01 同一畫面（第 5 個有畫面證據的樣本） | `open`（根因沿用） |
| 10-14 | 23:09:58 | `1755769139373.png`（一鍵祝福） | `GetReward()` 第二個 `GetRewardFriendHelp` 區塊（23:07:23 `Complete`～23:10:20 `Complete`） | 截圖 `230958_1755769139373.p.png`（已開圖，畫面時鐘 11:09 PM）＝好友「動態」列表、「每日祝福次數：3/3」、六列「祝福」鈕皆灰，沿用已知根因（次數已用完） | `open`（根因沿用） |
| 10-15 | 07:32:22 | `1781015492220.png` | `GetRewardFar` 迴圈（07:31:52 `Get Action`～07:32:46 `Get All`） | 截圖 `073222_1781015492220.p.png`（已開圖）＝「拂曉之光補給包」六選一對話框（左上「坍塌晶條」打勾、取消／開啟鈕），與 10-14 07:15:02 同一畫面；之後流程繼續（07:32:46 `Get All`、07:33:41 `GetRewardFriendHelp_Complete`）。只記事實。 |

**`1781015492220.png` 截圖分析（09-27 12:23:36，`Detail/122336_1781015492220.p.png`，唯一存活至今的截圖，其餘幾次的截圖已被同一 process 後續輪詢覆蓋或已隨每日封存清掉）**：畫面是「拂曉之光補給包」的六選一獎勵選擇對話框，「坍塌晶條」已勾選、下方有「取消」／「開啟」兩個按鈕。這代表 `GetRewardFar()` 迴圈（`while common.pic_click("1755574967376.png", sec=10): ...`）在點擊 `1755574967376.png` 後，畫面跳出這個需要手動選 1 項再按「開啟」確認的對話框——`1781015492220.png` 這張目標圖大概率是預期會出現在「開啟」確認之後的下一個畫面，但這個對話框需要先完成選擇/確認，流程可能沒有處理「跳出六選一對話框」這個分支，直接卡等下一步的圖，等到 timeout 才記 Failed。**這是本輪查 log 目前唯一有實際畫面佐證的新位置**，其餘（`1755575009965.png`／`1753844625145.png`）目前只有 log 文字，沒有存活的截圖可比對。

**這週的既有觀察持續成立**：本輪新增的 5 筆非 F6 相關 Failed（`1781015492220.png`×5、`1755575009965.png`×2、`1753844625145.png`×3）裡，沒有一筆因為 Failed 而讓 `GetReward()`/`MissionPVP()` 整段中斷——都是迴圈內單次判定失敗後繼續往下走，跟先前已記錄的「Failed 之後仍宣稱 Complete」模式一致，尚未逐函式盤點。

---

## 2026-09-28 ~ 2026-09-29（`/project-run` 效率優化輪次查 log 發現）

| 日期 | 時間 | 目標圖 | 位置 | 根因判讀 | 狀態 |
|---|---|---|---|---|---|
| 09-28 | 23:02:39 | `1764309017387.png`（「本週派遣次數」標題，錨點用） | `LivingRoom()` 收派遣次數獎勵區塊 / `GF2.py:234` | **根因已查清，跟本表其餘各筆性質不同**：不是圖片過期、不是時機問題，是**條件性才出現的確認鍵被當成必然出現處理**——5 次真實排程樣本中只有 2 次這個鍵真的存在（推測：本週派遣里程碑獎勵已達當次上限、沒有新獎勵可領時 UI 不會跳出這個確認鍵，是遊戲正常狀態）。找到時穩定在 2~3 秒內，找不到時是真的不存在，不是等更久就會出現。完整分析見 [[todo-livingroom-dispatch-confirm-optional-wait]] | `fixed`（commit `8d53785`，2026-09-30 guard 包裝部署，待下次真實排程驗證轉 `fixed-verified`） |
| 09-29 | 21:12:47 | `1764309017387.png` | 同上 | 同上根因 | `fixed`（同上） |
| 09-29 | 06:51:12 | `1764309017387.png` | 同上 | 同上根因 | `fixed`（同上） |

**跟本表其餘 Failed 的關鍵差異**：本表絕大多數項目的根因是「圖片過期／時機不對／缺判斷分支」，修法方向是查清楚後補對應的分支邏輯；這 3 筆的根因是**流程設計階段就把一個條件性 UI 元素誤判為必然步驟**，樣本量（5次中2次存在）本身就直接證明了「這步驟不是規則8前提講的『一定會發生』」。修法**不是**把 `method="wait"` 改成 `method="exist"`（規則8明文禁止），而是在呼叫前加一個裸 `exists()` 探測 guard，讓 `wait` 本身只在已確認存在時才被呼叫——保留「wait=必然步驟」的語意，不是迴避失敗。

---

## 2026-09-30（guard 部署後首次真實驗證樣本 + 例行查 log）

| 時間 | 目標圖 | 位置 | 根因判讀 | 狀態 |
|---|---|---|---|---|
| 12:42:59、12:43:47、12:44:35（連續3次） | `1753844625145.png` | `MissionPVP()` `FinishBattle()` 判定 | **已知根因沿用**（09-25 同一位置已記錄過同款模式，間隔約40~90秒的戰鬥判定反覆等不到），非新位置 | `open`（根因沿用，未改碼） |

**guard 修法首次真實驗證（非 wait-click-Fail，是正面訊號）**：12:05:48 啟動的那輪 `LivingRoom()`（12:13:23 `Get dispatch revenue reawrd` → 12:14:55 `Operations room end`，正常跑完），Detail log 12:13:30 出現 `[LivingRoom] dispatch confirm guard: not found within 5s, skip`——這是 `gf2-livingroom-dispatch-confirm-guard`（commit `8d53785`）部署後第一次真實排程跑到這段，guard 正確判斷確認鍵不存在、7秒內跳過（不是原本的白等滿10秒+Failed），且後續 `LivingRoom()` 正常結束，無異常。這天唯一一次經過該行的樣本是「guard=false」，暫時只有1筆，詳見 `plans/gf2-livingroom-dispatch-confirm-guard/gf2-livingroom-dispatch-confirm-guard.md` O3。

---

## 2026-10-01 ~ 2026-10-02（2026-10-02 `/game-log-review gf2` 補查；原本只寫了 10-01 上午的那一輪，已改寫成整天）

> 更正：本段原先寫「10-01 只跑一輪、零筆 Failed」，那是 10-01 上午查的結果；當天 21:10 還有第 2 輪（21:10:16～21:57:04，排程 `GF2 evening reset` 觸發），那輪有 2 筆 Failed（下表），原敘述已過期。

| 日期 | 時間 | 目標圖 | 位置 | 根因判讀 | 狀態 |
|---|---|---|---|---|---|
| 10-01 | 21:14:26 | `1764433355552.png`（藍色晶片道具圖示） | `LivingRoom()` 收過剩點數 / `GF2.py:226` | 第 2 筆記錄（首筆 09-14 06:16:58）。有畫面證據：Fail 當下無彈窗，6 秒後確認鈕 `1764433372881.png` 卻 Found；彈窗延遲 vs 圖示沒比對上，無證據二選一，見 [[todo-livingroom-excess-points-popup-icon-not-found]]、`runtime/evidence/2026-10-02-wait-click-fails/` | `open`（觀察中，未改碼） |
| 10-01 | 21:54:43 | `1755769139373.png`（一鍵祝福） | `GetReward()` / `GF2.py:630` | 已知根因：祝福次數已滿（09-08 截圖已證實，之後沿用） | `open`（根因沿用） |
| 10-02 | 07:41:14 | `1754359655007.png`（「領取全部」） | `GetReward()` 每日獎勵 / `GF2.py:618` | 第 2 筆記錄（首筆 09-15 22:11:04）。有畫面證據：Fail 當下無按鈕、顯示「無可領取報酬」；彈窗延遲 vs 本來無可領，無證據二選一，見 [[todo-getreward-daily-claimall-not-found]] | `open`（觀察中，未改碼） |
| 10-02 | 07:46:31 | `1755769139373.png`（一鍵祝福） | `GetReward()` / `GF2.py:630` | 已知根因：祝福次數已滿 | `open`（根因沿用） |
| 10-02 | 21:54:32 | `1755769139373.png`（一鍵祝福） | 同上（晚上第 3 輪，21:10:13 啟動） | 已知根因：祝福次數已滿（10-02 補查時這輪還沒發生，2026-10-04 補入） | `open`（根因沿用） |

**2026-10-03、2026-10-04 早上（2026-10-04 補查）**：10-03 一輪（07:25:08～08:25:19）、10-04 早上一輪（06:39:09～07:36:38），皆有 `GF2_End`，主 log／Detail log **零筆** `[pic_click][wait] Failed`。10-03 晚上沒有第 2 輪是因為排程被暫停（`20:53:02 Scheduler paused`～10-04 `00:18:02 Scheduler resumed`），不是 GF2 本身的問題。
> 更正（2026-10-06）：這段原本寫成「10-04 零筆」，那是 10-04 白天查的、只涵蓋早上那一輪；10-04 晚上還有 21:10（被使用者 Stop）與 21:26（手動重啟）兩次啟動，後者 22:21:32 有一筆一鍵祝福 Failed（已知根因），見下一節。`1764433355552.png`、`1754359655007.png` 這兩個觀察項在 10-03、10-04 沒有新樣本這點不變。

另有一件**不是 wait-Failed** 但同期出現的現象（`method="exist"`，只留 detail 級 Not Found、不會截圖也不記 Failed，所以不會出現在上表）：10-02 06:03:54～06:07:00 `LivingRoom()` 收資源任務迴圈 4 次找不到 `1753837787588.png`（調度室一鍵領取）而 force break，後續整輪重跑，見 [[todo-livingroom-operations-room-claim-force-break-rerun]]。

**guard 修法（`GF2.py:234`）驗證樣本**（非 Failed，正面訊號）：10-01 10:43:02、10-01 21:14:40、10-02 06:07:58、10-02 07:05:00 皆為 `[LivingRoom] dispatch confirm guard: not found within 5s, skip`（再加 09-30 12:13:30），累計 5/5 guard=false，0 筆 `1764309017387.png` Failed（2026-10-04 補查已更新為 8/8，見 [[todo-livingroom-dispatch-confirm-optional-wait]]）。

**hotspots 另一個離群項**：`MissionPVP()` 迴圈裡 `NumberOCR_` 前的空檔（10-01～10-04 共 23 次，29~69 秒），2026-10-04 已用程式碼＋時間戳拆出大半是 `exists(圖, 14/10 秒)` 對正常不存在的圖空等，見 [[todo-missionpvp-numberocr-slow-gap]]（不是 Failed）。

---

## 2026-10-04 晚上 ~ 2026-10-06（2026-10-06 `/game-log-review gf2` 補查；10-04 晚上、10-05 的 log 已封存到 NAS，直接讀 NAS 原始檔）

| 日期 | 時間 | 目標圖 | 位置 | 根因判讀 | 狀態 |
|---|---|---|---|---|---|
| 10-04 | 22:21:32 | `1755769139373.png`（一鍵祝福） | `GetReward()` / `GF2.py:630`（21:26 手動重啟那輪） | 已知根因：祝福次數已滿 | `open`（根因沿用） |
| 10-05 | 07:33:47 | `1764433355552.png`（收過剩點數彈窗的道具圖） | `LivingRoom()` / `GF2.py:226` | 第 3 筆記錄。**截圖證據**：「情報拼圖補充」彈窗在、道具圖示被畫面中央的 Windows「遠端桌面連線：無法連線到遠端電腦」對話框蓋住。與 10-01 那筆（無彈窗、無對話框）畫面不同，見 [[todo-livingroom-excess-points-popup-icon-not-found]]、[[todo-remote-desktop-error-dialog-covers-screen-1005]] | `open`（觀察中，未改碼） |
| 10-05 | 07:49:27 | `1753840933456.png`（`MissionPVPEnter()` 後等的 PVP 頁面標記，`GF2.py:550`／`574`） | `MissionPVP()` | **新目標（先前沒有記錄）**。截圖證據：畫面中央同樣有 Windows「遠端桌面連線」錯誤對話框，背後是「點擊任意位置繼續」標題畫面；之後 07:50:13 `Failed to recognize any number`／`PVP OCS fail`，07:52:52 恢復，見 [[todo-remote-desktop-error-dialog-covers-screen-1005]] | `open`（觀察中，未改碼） |
| 10-05 | 22:33:54 | `1755769139373.png`（一鍵祝福） | `GetReward()` / `GF2.py:630`（晚上第 2 輪） | 已知根因：祝福次數已滿 | `open`（根因沿用） |
| 10-06 | — | — | — | 06:21:59～07:16:33 一輪，零筆 wait-Failed | — |
| 10-06 | 21:56:42 | `1755769139373.png`（一鍵祝福） | `GetReward()` / `GF2.py:650`（晚上輪 21:11:00～21:59:07；`GF2.py` 目前行號 650，前幾筆記的 `:630` 是舊行號） | 已知根因：祝福次數已滿。2026-10-07 開 `Detail\215642_1755769139373.p.png` 確認：動態列表，左下「每日祝福次數：3/3」、所有「祝福」鈕灰色 | `open`（根因沿用） |
| 10-07 | — | — | — | 06:09:53～07:02:00 一輪，零筆 wait-Failed（`EnterPage_WhileForceBreak` 不是 wait-Failed，見下） | — |
| 10-07 | 13:51:08 | `1755769139373.png`（一鍵祝福） | `GetReward()` / `GF2.py:650`（中午輪 12:51:07～13:53:32） | 已知根因：祝福次數已滿。開 `Detail\135108_1755769139373.p.png` 確認：動態列表，左下「每日祝福次數：3/3」、所有「祝福」鈕灰色 | `open`（根因沿用） |

另有四件**不是 wait-Failed** 的事實（各自獨立，細節見各 item）：
- 10-07 06:58:13 與 13:47:54 兩次 `EnterPage_WhileForceBreak`（`GetReward()` 進「遠航巡錄」頁 10 圈沒進去，`GetRewardFar` 區塊整段跳過，兩張截圖都是主大廳）：[[todo-getreward-voyage-enterpage-force-break-1007]]。
- 10-04 21:10～21:18 `OpenRemote wait fail` ×3＋使用者手動 Stop／重啟：[[todo-openremote-wait-fail-1004-evening]]。
- 「`Break room not enter`」連續 3 輪（10-04 晚、10-05 早、10-05 晚），每次 `exists(…,120)` 白等 120 秒：[[todo-livingroom-break-room-not-enter-120s-wait]]；其中 10-05 晚上之後 `BackTitle()` 卡 15 分鐘觸發重開機，記在 [[todo-f6-0827-reboot-loop-rootcause]] 的 2026-10-06 追加。
- 10-06 06:35:50 `FinishBattle_WhileForceBreak`（150 圈上限，公會戰，截圖顯示戰鬥仍在進行）：[[todo-finishbattle-guild-150-loop-cap-1006]]。

**`1764433355552.png`／`1754359655007.png` 偵測時間分佈**（Found 的時間戳含 `delay=3`，實際偵測 ≈ 差值 − 3 秒）：`1764433355552.png` 9 次成功偵測 2~4 秒，Fail 2 筆（10-01 無彈窗；10-05 被對話框遮住）；`1754359655007.png` 6 次成功偵測 4~10 秒，Fail 1 筆（10-02，>10 秒）。

**`GF2.py:234` guard**：累計 12/12 guard=false，細節與「兩種都吻合的可能」見 [[todo-livingroom-dispatch-confirm-optional-wait]]。

---

## 待排查的既有現象（尚未逐一建檔，先記著）

- `common.py:206` `CapturePic()` 的 `item[0:22]` 截斷 bug：凡是 `HHMMSS_<樣板檔名>.png` 組合起來超過 22 字元（幾乎所有 timestamp 命名的樣板都會超過），存檔案名就會被腰斬中間再補一次 `.png`，變成類似 `220043_1755769139373.p.png` 這種雙副檔名。不影響檔案本身可讀（還是合法 png），但檔名對不回原始樣板名，之後想批次比對「哪些樣板常失敗」會不好做。**這是 `common.py` 系統層的 bug，不是 GF2 專屬**，gf2 這邊不動手改，之後另外找系統層 session 或使用者確認要不要修。

## 2026-10-09 補記：`LivingRoom` 派遣區塊新增的 wait 點擊
- `GF2.py` 派遣區塊現有 `wait` 點擊：進頁（`1764308797771.png` offset(141,245)，最多 2 次）與里程碑 4 次（`1764309017387.png` offset(31/139/247/355,49)）。其 `[pic_click][wait] Failed` 與 `HHMMSS_P(1764309017387.png` 類截圖屬新增來源；進頁失敗的存證是 `…DispatchGuardFa`（`_DispatchGuardFalse` 被 `CapturePic` 截 22 字）。
- 本檔對 09-28～10-08 的 wait Failed 彙整仍有缺口（未補），不在本案範圍。

## 2026-10-16 補記（`/game-log-review gf2` 第十二次）
- 10-16 00:16:45 `1755769139373.png`（10-15 晚上輪，主 log 寫在 `GF2_2026-10-15_Log.txt`；截圖 `001645_1755769139373.p.png`）：同一輪 wait-Failed 1 筆、次數未達 5，沒開圖，沿用既有分類。10-16 早上輪（06:20:15～07:24:56）wait-Failed 0 筆。

## 2026-10-19 補記（`/game-log-review gf2`，補 10-18 兩輪）
- 10-18 07:47:25 `1781015492220.png`（`GetRewardFar` 迴圈，06:49 輪）：截圖 `074725_1781015492220.p.png`（已開圖）＝「拂曉之光補給包」六選一對話框（左上「坍塌晶條」打勾、取消／開啟鈕），與 10-14／10-15 同一畫面；位置沿用已知，根因未解，`open`。
- 10-18 22:31:18 `1755769139373.png`（一鍵祝福；21:43 輪，`GetReward()` 第二個 `GetRewardFriendHelp` 區塊）：截圖 `223118_1755769139373.p.png`（已開圖，畫面時鐘 10:31 PM）＝好友「動態」列表、「每日祝福次數：3/3」、祝福鈕皆灰；沿用已知根因（次數已用完），`open`。
- 兩輪各只有 1 筆 wait-Failed，皆為已知位置，沒有新位置。

## 2026-10-19 補記（`/game-log-review gf2`，10-19 兩輪：06:44:08～07:49:22、18:59:23～20:03:50；本機 log 讀到 22:37）
- 10-19 06:51:55 `1764309017387.png`（`LivingRoom()` 派遣 `OpenDialog` 步驟，`T: 139,49`）：**新成因，與 09-28 條目不同（那筆是確認鍵條件性出現）**。截圖 `065155_P(1764309017387.png`（已開圖）＝全螢幕「獲得道具」領取畫面（兩個道具各 ×1、「點擊空白處關閉」），不是派遣頁。順序見 item 同日期一節：M31（週次 5）點擊 → `dispatch dialog not shown` → 下一輪 `OpenDialog` 點 M139 時畫面是領取畫面 → wait 10 秒失敗 → `OpenDialog fail`。`open`（見 item）。
- 10-19 07:08:27 `1753840933456.png`（`MissionPVPEnter()` 後等 PVP 頁面標記）：**畫面證據與 10-05 不同**。截圖 `070827_1753840933456.p.png`（已開圖）＝全螢幕「新週期　實兵演習　已開啟　點擊任意位置繼續」遮罩（畫面時鐘 07:08）；同畫面也出現在 07:09:12 的 `OCSfail.png`（對應主 log `Failed to recognize any number`／`Mission_PVP OCS fail`）。這兩筆之後 07:11:39 起 OCR 與戰鬥流程照常進行。遮罩何時出現、為何前面沒被點掉：未查，`open`。10-05 同 pic 的畫面是 Windows 遠端桌面連線對話框，兩者沒有關聯證據。
- 10-19 07:20:06、07:20:52、07:21:39 `1753844625145.png` ×3：`MissionPVP()` `FinishBattle()` 判定；截圖 `072139_1753844625145.p.png`（已開圖）＝PVP 對手列表，第一張卡片「挑戰成功」、票券 2/3；與 10-10、10-13 同畫面，沿用已知，`open`。同輪 07:22:16 `MissionPVP battle limit reached`、07:25:51 `MissionPVP Already complete`。
- 10-19 20:00:56 `1755769139373.png`（一鍵祝福）：截圖 `200056_1755769139373.p.png`（本次未再開圖；同函式、同圖，沿用 10-18 22:31 已開圖的「每日祝福次數 3/3」畫面作根因，**未逐張核對**），`open`。
- 兩輪共 6 筆 wait-Failed（4 個位置）：2 個位置有新畫面證據（上述前兩筆）。

## 2026-10-20 補記（`/game-log-review gf2`，第三次；10-20 一輪 09:30:04～10:28:51）
- 1 輪 Start／End 1／1、0 Exception、0 `RebootRemote`／`RunCMD Fail`。wait-Failed 共 3 筆、1 個位置：10:01:40、10:02:29、10:03:17 `1753844625145.png`（`MissionPVP()` `FinishBattle()` 判定），同輪 10:01:29 有 1 筆 `EnterPVPBattle_WhileForceBreak`。
- 截圖 `100317_1753844625145.p.png`（已開圖）＝PVP 對手列表，第一張卡片「挑戰成功」、票券 2/3、免費 5/5；與 10-10、10-13、10-19 同畫面，沿用已知，`open`（為何沒找到：無證據）。
- 派遣段本輪沒有 wait-Failed（OpenDialog 與四個里程碑都沒失敗）。

## 2026-10-20 晚補記（`/game-log-review gf2`，第四次；20:30:12～21:28:23 一輪）
- Start／End 皆有、0 Exception／`RebootRemote`／`RunCMD Fail`。wait-Failed 1 筆：
- 21:25:45 `1755769139373.png`（一鍵祝福，`GetReward()`）：截圖 `212545_1755769139373.p.png`（已開圖）＝「動態」分頁，「每日祝福次數：3/3」、祝福鈕灰色。與 10-18 22:31、10-19 20:00 同圖同畫面；這三天都出現在晚班（早班同函式 0 筆 Failed）。**事實**：畫面是祝福次數已滿；**不能說**：晚班為何總是到 3/3 才走到這裡（早班有沒有用掉次數：未查）。**待裁示**：無（此為 `method="wait"`，AGENT 規則 8 禁止改 `exist`；已知根因為次數已滿，沿用 `open`）。

## 2026-10-21 補記（`/game-log-review gf2`，第五次；06:51:10～07:47:26 一輪）
- Start／End 1／1、0 Exception／`RebootRemote`／`RunCMD Fail`。wait-Failed 3 筆，同一位置：
- 07:22:56／07:23:43／07:24:31 `1753844625145.png`（PVP 對手列表）：同輪 07:22:44 `EnterPVPBattle_WhileForceBreak`；開 `072343_1753844625145.p.png`＝PVP 對手列表（左側一列顯示「挑戰成功」、右上票券 2/3、「免費 5/5」）。**事實**：畫面在對手列表；已知位置（10-20 同圖、同函式）。**不能說**：為何樣板圖沒命中該畫面（無證據）。**待裁示**：無（`method="wait"`，AGENT 規則 8 禁止改 `exist`；沿用 `open`）。
- 07:32:57 `unknown stage`（Market／ClaimFree 後）與 07:35:05 `unknown stage`：沿用 Market 相關 item 已記型態，無新現象。

## 2026-10-21 晚補記（`/game-log-review gf2`，第六次；21:02:16～22:02:10 一輪）
- Start／End 皆有、0 Exception／`RebootRemote`／`RunCMD Fail`。wait-Failed 1 筆：
- 21:59:44 `1755769139373.png`（一鍵祝福，`GetReward()`）：截圖 `215944_1755769139373.p.png`（已開圖）＝「動態」分頁，「每日祝福次數：3/3」、祝福鈕灰色。與 10-18、10-19、10-20 晚班同圖同畫面；早班同函式 0 筆。**事實**：畫面是祝福次數已滿；**不能說**：晚班為何總是到 3/3 才走到這裡（未查）。**待裁示**：無（`method="wait"`，AGENT 規則 8 禁止改 `exist`；沿用 `open`）。
- 同輪 `MissionPVP` 的 `NumberOCR` 區塊 21:24～21:37 六次 48～50 秒空檔（`1753845447163.png` Found→`number more/less then 20000`），沿用 `done-missionpvp-numberocr-slow-gap.md`，未重新量測。Market 21:45～21:48 Week free／Daily free `No free items found.`、Buy List 六項 `not found`，與 10-17～10-20 晚班型態相同。

## 2026-10-22 `1755769139373.png`（一鍵祝福）處理：status `deployed-unverified`（已部署、未實跑）
- 根因（已查清，10-21 晚補記同一筆）：每日祝福次數 3/3 時祝福鈕灰掉，`GetReward()` 無條件 `wait` 點擊必然 Failed。
- 修法（`plans/gf2-blessing-limit-state-flow/`，QA 第 4 輪核准）：`GF2.py:718-724` 改成 `run_flow`——樣板 `gf2-bless-limit.png`（「3/3」，46x34，離線 379 張比對最高非來源分 0.8824 < 0.95）偵測到就跳過點擊；沒偵測到仍 `wait` 點祝福鈕（未降級為 exist，符合規則 8）。
- 狀態：**未 commit GF2.py／PNG**（規則 6，等使用者）；**未實跑**，不得寫 fixed-verified。驗證方式：下次真實排程遇 3/3 後查主 log 應出現 `detect BlessAll`、不再有該圖 Failed；並與遊戲內實際次數對帳（防 2/3 誤判，見 plan L5）。1280x720 畫面不會命中（L1）。

## 2026-10-22 早補記（`/game-log-review gf2`，第七次；08:57:00～09:59:25 一輪）
- Start／End 1／1、0 Exception／`RebootRemote`／`RunCMD Fail`。wait-Failed 4 筆、2 個位置：
- 09:32:53／09:33:40／09:34:27 `1753844625145.png`（PVP 對手列表）：同輪 09:32:42 `EnterPVPBattle_WhileForceBreak`，開 `093428_1753844625145.p.png` 之前已知同畫面（10-10、10-13、10-19、10-21），沿用，`open`。
- 09:51:43 `1754359655007.png`（「一鍵領取」，`GetReward()` 每日獎勵）：開 `095143_1754359655007.p.png`＝「每日訂單」頁，左側「無可領取報酬」、每日指標 0/13、右下「一鍵領取」；與 10-02 同型畫面，沿用 `todo-getreward-daily-claimall-not-found.md`，第一次在排程輪次再現，根因仍未判定。
- `1755769139373.png`：本輪 0 筆 Failed。log 順序 09:55:08 `GetRewardFriendHelp_Complete`（`GF2.py:716`）→09:57:11 `unknown stage`→09:57:29 `GetRewardFriendHelp_Complete`（新 `run_flow` 區塊）。**事實**：無 `detect BlessAll`、無 Failed。**不能說**：本輪次數是否 3/3（`exist` 無截圖）；`unknown stage` 是否來自該 `run_flow`（log 無函式標籤，僅時序相鄰）；3/3 路徑是否生效。狀態仍 `deployed-unverified`。**待裁示**：無。
- `1753844625145.png`（PVP 固定 3 筆 Failed）10-22 根因（程式碼層）確認，已改、未驗證：`GF2.py` `MissionPVP()` 的 if/elif 鏈原本每個條件各呼叫一次 `FinishBattle`，NoEnter 時呼叫 3 次（約 47 秒間隔的 3 筆 Failed）；23 檔稽核 Failed=3×`EnterPVPBattle_WhileForceBreak` 無例外。改為單次呼叫（`plans/gf2-pvp-finishbattle-single-call/`）。狀態 `deployed-unverified`——**待驗證**：下次出現 `EnterPVPBattle_WhileForceBreak` 時該圖 Failed 應為 1 筆。**不能說**：已修好。**待裁示**：無。

## 2026-10-23 補記（`/game-log-review gf2`，第八次；10-22 晚 18:37:10～19:43:03、10-23 早 07:22:53～08:30:22 兩輪）
- Start／End：10-22 全日 2／2、10-23 1／1（本機 log 範圍）；0 Exception、0 `RunCMD Fail`。`GF2.py` 修改時間 10-22 17:25:55，早於晚班 Start，所以晚班跑的是含「PVP 單次呼叫」與「祝福 3/3」的版本。
- **PVP `1753844625145.png`**：晚班 19:13:12 `EnterPVPBattle_WhileForceBreak`，之後只有 **1 筆** Failed（19:13:23），接著 19:14:00 `MissionPVP battle limit reached.`。**事實**：log 簽名符合預期（1 筆而非 3 筆）。**不能說**：已修好——只證明呼叫次數變少，`battle limit reached` 的結局是否與舊版相同未對照；僅 1 個樣本，狀態維持 `deployed-unverified`，再有 1～2 次同簽名才升級。截圖未開（Failed 單筆、位置已知）。
- **祝福 3/3 `detect BlessAll`**：晚班 19:40:13 出現 `detect BlessAll`，19:40:34 `GetRewardFriendHelp_Complete`，該輪**無** `1755769139373.png` Failed（10-18～10-21 晚班同圖均有 Failed）。**事實**：新分支被觸發、Failed 消失。**不能說**：當下遊戲內是否真為 3/3（沒有對帳截圖）；`unknown stage`（19:40:07）與該區塊只是時序相鄰。狀態維持 `deployed-unverified`，待對帳證據。
- 10-23 早班 `1755769139373.png`：0 筆 Failed、無 `detect BlessAll`（08:27:01 `GetRewardFriendHelp_Complete`），早班與 10-22 早班同型。
- 10-23 早班 0 筆 wait-Failed。
- **`RebootRemote` 07:23:52（10-23 早班 `EnterGame`）**：07:23:12 `EnterGame_StartGF2Launcher` → 07:23:52 `EnterGame RebootRemote`（Detail 07:23:33～51 連續找到 `1767841183440`…`1767841388816` 五張 `utility.sikuli` 圖）→ 07:23:54 → 空檔 301 秒 → 07:28:55 `OpenRemote ClickRemote` → 07:29:46 `EnterGame_StartGame`；整輪照常跑完。對照 `GF2.py:70-77`：進 `StartGF2Launcher` 後 `while` 內 `not exists("1758330873564.png")` 才呼叫 `utility.RebootRemoteByChrome()` 再 `OpenRemote()`。**事實**：時序符合該分支；本輪多花約 6.5 分鐘。**不能說**：`1758330873564.png`（遊戲圖示）為何沒出現（`exist` 無失敗截圖，Detail 07:23 附近無 `.p.png`）；301 秒是 `RebootRemoteByChrome` 內固定等待還是實際重開機（未讀 `utility.py` 該段）。**待裁示**：無（觀察 1 次，不是趨勢；再出現時對照 `done-f6-0827-reboot-loop-rootcause.md`）。
- 同兩輪 `unknown stage` 各出現數次（10-22 晚 18:46／19:23／19:26／19:40；10-23 早 07:35／08:14／08:17／08:28）：**事實**僅計數，沿用 `todo-longterm-speedup-total-runtime.md`（附錄） 的 BackTitle 通過次數分析，未逐一歸因。
## 2026-10-24 補記（`/game-log-review gf2`，第九次；10-23 晚 20:37:52～21:27:14、10-24 早 06:17:57～07:12:50 兩輪）
- Start／End：10-23 全日 2／2、10-24 1／1；0 Exception、0 `RebootRemote`、0 `RunCMD Fail`、**兩輪皆 0 筆 wait-Failed**。
- **祝福 3/3**：晚班 21:24:58 再次 `detect BlessAll`（21:25:16 `GetRewardFriendHelp_Complete`），無 `1755769139373.png` Failed；累計晚班 2 次（10-22 19:40:13、10-23 21:24:58）。早班（10-24）無 `BlessAll`、無 Failed，型態同前。**事實**：晚班路徑連 2 天走新分支且 Failed 為 0。**不能說**：當下遊戲內確為 3/3（無對帳截圖）。維持 `deployed-unverified`。
- **PVP**：晚班 21:03:20 `MissionPVP battle limit reached.`，本輪無 `EnterPVPBattle_WhileForceBreak`、無 `1753844625145.png` Failed；10-24 早班與 10-23 早班皆 `MissionPVP Already complete`。**事實**：沒有 NoEnter 樣本可對照 Failed 筆數，PVP 單次呼叫的驗證樣本仍只有 10-22 晚班 1 筆。維持 `deployed-unverified`。
- `unknown stage`：10-23 晚 4 次、10-24 早 4 次，僅計數，未歸因。
## 2026-10-25 補記（`/game-log-review gf2`，第十次；10-24 晚 18:37:56～19:29:30、10-25 早 06:33:55～07:34:38 兩輪，10-24 早班已在上節）
- Start／End：10-24 全日 2／2、10-25 1／1；0 Exception、0 `RebootRemote`、0 `RunCMD Fail`、**0 筆 wait-Failed**。
- **祝福 3/3**：10-24 晚班 19:27:24 `detect BlessAll`，無 `1755769139373.png` Failed；晚班累計 3 次（10-22、10-23、10-24）皆走新分支、Failed 皆為 0。10-25 早班無 `BlessAll`、無 Failed。**不能說**：遊戲內確為 3/3（無對帳截圖）。維持 `deployed-unverified`。
- **PVP**：10-24 晚班 19:06:17 `battle limit reached.`，無 `EnterPVPBattle_WhileForceBreak`、無 `1753844625145.png` Failed；仍沒有第二個 NoEnter 樣本，驗證樣本仍只有 10-22 晚班 1 筆。維持 `deployed-unverified`。
- `unknown stage`：10-24 全日 8 次、10-25 早 4 次，僅計數，未歸因。
## 2026-10-26 補記（`/game-log-review gf2`，第十一次；10-25 晚 19:21:42 觸發→23:37:27 手動觸發的一輪、10-26 早 06:05:10～07:07:34）
- **10-25 晚班沒有跑完（Start≠End）**：GF2 排程觸發 19:21:42（PID 6172），因 Nikke（PID 13512）持有 semaphore 等了約 4 小時 11 分；23:34:30 排程器 log `Stop-GameScripts: killed 9 process(es)`、23:34:32 `Scheduler paused`；23:37:27 在暫停中手動觸發 GF2（PID 9396）；主 log 最後一個正常推進是 23:58:33 `BossWeekly_Start`（約跑 22 分鐘），**00:00:01 排程器 log 再一次 `Stop-GameScripts: killed 3 process(es), semaphore cleared`**，log 到此為止。**事實**：這是手動 Stop，不是當機／Exception；誰按的 log 沒有記錄。**不能說**：Nikke 長跑的原因（屬 Nikke review）；與 GF2 無關或有關都沒有證據。之後排程器一直暫停到 10-26 02:20:46；00:26～00:51 出現 `orphan lock + untracked java.exe. Use Stop button` 警告，Nikke log 有手動 lock 窗口（00:23–00:52、01:54–01:56、02:03–02:06）。10-25 晚班的 Detail log 本機與 NAS 都沒有，`RebootRemote` 關鍵字無法逐項核對（主 log 無）。
- 10-26 早班：04:01:42 觸發後等 semaphore 到 06:05:10（Nikke PID 7916 先跑）；06:05:10～07:07:34（62 分）`GF2_End` 乾淨，0 Exception、0 `RunCMD Fail`。
- **wait-Failed 2 筆，皆為週一重置後第一輪的已知畫面型態**：
  - 06:12:43 `1764309017387.png`（`OpenDialog` M139，`T: 139,49`）：截圖 `061243_P(1764309017387.png`（已開圖）＝全螢幕「獲得道具」領取畫面，進頁 `061217_DispatchPageIn`（已開圖）＝5/25、M5 有「!」。**與 10-19 06:51:55 同型，第二個樣本**，已追加到 [[todo-livingroom-dispatch-confirm-optional-wait]] 2026-10-26 節。
  - 06:27:32 `1753840933456.png`（PVP 頁面標記）＋06:28:18 `OCS fail`：截圖 `062732_1753840933456.p.png`（已開圖）＝「新週期　實兵演習　已開啟　點擊任意位置繼續」遮罩。**與 10-19 07:08 同畫面型態，第二個樣本**，已追加到 [[todo-peakweekly-new-cycle-overlay-reconnect-loop-1013]] 2026-10-26 節。
- **祝福 3/3**：10-26 早班無 `detect BlessAll`、無 `1755769139373.png` Failed，沒有新樣本；維持 `deployed-unverified`。
- **PVP**：06:42:44 `MissionPVP_Already complete`，無 `EnterPVPBattle_WhileForceBreak`，沒有 NoEnter 樣本；驗證樣本仍只有 10-22 晚班 1 筆。維持 `deployed-unverified`。
## 2026-11-01 補記（`/game-log-review gf2`，第十四次；10-27～11-01，NAS 加本機）

| 日期 | 時間 | 樣板 | 位置 | 判讀 | 狀態 |
|---|---|---|---|---|---|
| 11-01 | 08:00:59 | `1793420300001.png` | `LivingRoom()` 澆水：栽培分頁 | 截圖已開圖：面板已在栽培分頁（選中外觀），樣板是未選中外觀 | `open`，見 [[todo-livingroom-water-tab-template-1101]] |
| 11-01 | 08:01:15 | `1793420300003.png` | 澆水：澆灌 | 截圖已開圖：仍為載入中的房間視角 | `open`，同上 |
| 10-31 | 22:24:50 | `1753844625145.png` | `MissionPVP()` FinishBattle | 截圖 `222450_…` 已開圖＝PVP 對手列表（第一張蓋「挑戰成功」、票券 0/3、免費 3/5），沒有結算畫面；與 09-25／10-10／10-13 同模式 | `open`（模式再現，原因沿用未查） |
| 10-31 | 22:45:00～22:48:15 | `1781015492220.png`／`1755575009965.png` 交替各約 11 | `GetRewardFar` 迴圈 | 22:48:16 `GetRewardFar force break`；上次有畫面為「拂曉之光補給包」對話框（10-09／10-12），本次截圖 `224410_…` 為遠航巡錄頁，未見對話框；兩樣板交替失敗直到上限 | `open`（根因沿用） |
| 10-31 | 22:49:21 | `1755244030359.png` | `GetRewardFar_Get All` 之後 | 截圖 `224921_…` 已開圖＝個人資訊頁（領取鈕灰、0/50000），不是預期頁；之前 10-30 22:32:22 同樣板也 Failed | `open`，未查位置 |
| 10-30 | 07:34:38 等 | 見 todo-f3-special-event-dates | — | 前次 review 已記 | — |
| 10-27 晚 | 19:05～23:19 | utility `1767841317272`/`352450`/`373487`/`388816` 各 ×4＋`1754359655007`、`1753844625145` | EnterGame RebootRemote 迴圈 | 10-27 晚班在 EnterGame 反覆 RebootRemote（26 次）後 23:26 才 End；10-29 5 輪皆停 EnterGame（見 [[todo-entergame-icon-not-found-rebootremote-nikke-window-1026]]） | `open` |

Start/End：10-27 2/2、10-28 2/2、10-29 5/0、10-30 2/2、10-31 2/2、11-01 1/1。0 Exception／Traceback。

## 2026-10-27 補記（`/game-log-review gf2`，第十二次；10-26 晚班與 10-27）

- 10-26：Start 2／End 2。早班（06:05:10–07:07:34）上次已看；晚班 18:36:43 觸發、18:38:11–19:40:49 乾淨 End，無信號量等待、無 Exception、無 wait-Failed。
- 10-27：Start 1／End 1。05:01:42 觸發，等 Nikke 信號量約 66 分鐘，06:07:52–06:58:39 執行（約 51 分），排程器 07:01:42 finished；無 Exception、無 wait-Failed。
- 排程器 10-27 00:35:56 `Stop-GameScripts: killed 6 process(es)`，當時 GF2 未在跑，誰觸發未知（僅一行備註）。
- 新增事實項目：`items/todo-bossweekly-monday-finish-missing-1026.md`、`items/todo-entergame-icon-not-found-rebootremote-nikke-window-1026.md`；派遣首次 `claim` 樣本記在 `items/todo-livingroom-dispatch-confirm-optional-wait.md`。
- BlessAll／BlessClaim：10-26 19:38:37、10-27 06:56:47 有跑；PVP FinishBattle 單次呼叫與 BlessAll 3/3 仍為 deployed-unverified（本次未逐項核對畫面）。
- `Mindbuy` 等 not found、`GetSpeEnergy not found`、`unknown stage`、`Free reflash limit reached` 前幾天也有，視為已知正常行為。
### 2026-11-01 11:08 輪補記（同日第二輪 11:08:37～11:58:46，Start/End 2/2、0 Exception）
| 時間 | 樣板 | 位置 | 判讀 | 狀態 |
|---|---|---|---|---|
| 11:17:08 | `1793420300001.png` | 澆水栽培分頁 | 截圖已開圖：栽培分頁已選中、顯示「今日未澆水」＋前往；與 08:00 同因（樣板為未選中外觀），見 [[todo-livingroom-water-tab-template-1101]] | `open` |
| 11:28:28、11:28:40、11:28:52、11:29:03 | `1753840552895`／`1753840575956`×2／`1753840599708` | LimitEvent 活動二（夢中的永無島）物資模式後 | 截圖 `112828_…` 已開圖：物資模式頁 FF-1-3～FF-1-5 全打勾、左下「章節獎勵已全部領取」；樣板鏈比不到；同輪 11:29:39 仍印 `LimitEvent_2_Complete`（無條件寫入）。與 10-30 活動二失敗為同一活動、不同畫面，見 [[todo-f3-special-event-dates]] | `open` |
| 11:54:52 | `1755244030359.png` | GetRewardFar 之後 | 截圖 `115452_…` 已開圖＝個人資訊頁（領取鈕灰），與 10-31 22:49 同畫面；連續 3 輪（10-30 22:32、10-31 22:49、11-01 11:54）同樣板 Failed | `open`，位置未查 |

### 2026-11-02 追加（早班 06:44 輪）

| 時間 | 樣板 | 截圖所見 |
|---|---|---|
| 06:52:03 | `1764309017387.png`（S 0.7） | 未開圖（本輪聚焦澆水；日誌僅 1 次） |
| 06:53:50 | `1793420300001.png` 栽培分頁 | 面板已在栽培分頁，「今日未澆水」＋前往 |
| 06:54:05 | `1793420300003.png` 澆灌 | 載入畫面「武器室通道 移動中…99%」 |
| 07:42:34 | `1781015492220.png` | 未開圖 |
| 07:43:44 | `1755244030359.png` | 未開圖 |

詳見 [[todo-livingroom-water-tab-template-1101]]。


### 2026-11-05 追加（11-04／11-05 review）

| 時間 | 樣板 | 截圖所見／判讀 |
|---|---|---|
| 11-04 08:34、21:40；11-05 06:35（各 2 張，共 6 次） | `1767585456836.png`、`1767585524934.png` | 畫面為「是否離開活動層？」對話框，F3 沒開；新出現（10-31～11-03 無），見 [[todo-livingroom-f3-leave-activity-dialog-1105]] |
| 11-04 21:25:11／13 | utility `1767841373487.png`、`1767841388816.png` | 遠端桌面視窗整片灰色（`212450_RebootRemoteByC.png`、`212511_…p.png`），隨後 `EnterGame RebootRemote`；沿用 [[todo-f6-0827-reboot-loop-rootcause]]，未另開 item |
| 11-04 09:01、09:18、22:27；11-05 07:26 | `1753844625145`、`1754359655007`、`1755244030359`、`1781015492220` | 已有既有條目，本次未開圖，延續 |
| 11-04 21:52～21:53 | `1753840552895`／`1753840575956`／`1753840599708` | 既有 [[todo-f3-special-event-dates]]，延續 |

詳見 [[todo-livingroom-water-tab-template-1101]]。
| 11-08 08:32:42 | `1781015492220.png` | `GetRewardFar` 迴圈（`GF2.py:900`） | 截圖 `083242_1781015492220.p.png`（已開圖）＝「拂曉之光補給包」六選一對話框，已勾選「坍塌晶條」，「取消／開啟」鈕在畫面上（與 10-12、10-14 同一種畫面）；既有條目，延續，本次未改 | `open` |

### 2026-11-22 追加（11-21 晚輪後～11-22 08:35 review）

| 時間 | 樣板 | 截圖所見／判讀 |
|---|---|---|
| 11-22 07:11:41 | `1753847686627.png` | `ExitAPP` 階段（07:11:06 `ExitAPP_Start` 之後 35 秒），`071141_1753847686627.p.png` 未開圖；屬 11-05 已知「BackTitle/ExitAPP wait-Failed」項，11 輪 `TestMarketAllNew` 單跑只出現 1 次，延續、未改 |

- 11-21 兩輪排程（06:48:25～08:42:41、18:41:02～19:30:58）Start／End 皆有、0 Exception、0 `RunCMD Fail`；2 次 `EnterGame RebootRemote` 在早輪 Guild 卡住的 BackTitle 救援中（已記於 guild-noenter item）。
- 11-22 沒有完整排程輪；GF2.py 檔尾切在 `TestMarketAllNew`，排程器約每 10 分鐘觸發一輪，共 11 輪單跑（06:35～08:35）：10 輪 `StartGame` 1 次、0 Exception／`RebootRemote`；08:15:10 那輪 `StartGame` 101 次（見 [[todo-entergame-startgame-click-loop-launcher-stuck-1122]]）。
