> 這是 2026-10-22 版的 `agent/PROJECT.md`（從版本紀錄取回，2026-12-05）。後來重建的 `agent/PROJECT.md` 沒有帶到這些內容。**只當歷史查詢**：裡面的部署步驟（含 git、直接清鎖）已不是現行規則，現行做法看 `../agent/PROJECT.md` §13。

---
kind: project-spec
updated: 2026-09-03
---

# PROJECT — PokeCard 自動化基準

## 是什麼

Pokemon TCG Pocket 手遊自動化。跑法：家用機 SikuliX 透過 Chrome Remote Desktop 連遠端筆電（ASUS-BX303U），操控筆電上的 MUMU 模擬器。腳本觸發是 manual-only（tray 手動點擊 / queue），不像 Nikke/GF2 每日自動排程。

- 原始碼：`D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`
- 啟動：`SKL\PokeCard.bat` → `runsikulix.cmd -r ..\PokeCard.sikuli`（**folder mode，直接對 `.sikuli` 資料夾執行，不打包 `.skl`**——2026-09-03 由 `Skill("game-sikulix-run-validate")` 情境 B 與 live process 的 CommandLine 雙重確認；GF2/Nikke 那套「改 .py → Compress-Archive 覆蓋 .skl」部署 SOP **不適用於 PokeCard**，之前誤套用過一次已更正）
- 部署 SOP：改 `.sikuli\PokeCard.py` 即生效於下一次啟動（改動在 process 執行期間不影響已載入記憶體的舊版，需重啟才吃到新碼）→ kill 舊 process → 清 `RemoteRun_lock.txt`（若卡住持有）→ `cmd /c "SKL\PokeCard.bat"`（`run_in_background: true`；**不要用 `Start-Process ... -WindowStyle Hidden`，會靜默失敗**）→ 用 `game-sikulix-run-validate` §B-3/B-4 監控 log 走到預期序列 → 確認後才 git commit（只 add `PokeCard.py`）+ push origin/nas
- 完整架構請看 skill `game-sikulix-index`，本檔只記 PokeCard 專屬、容易在下次 session 忘記的事

## 狀態機（STATUS_HANDLER）

`Game_run()` 對每個帳號（account1/account2）用 `acc["status"]` 查表分派到對應 `handle_*`：

idle → home → enter → battle → battle_end →（回 enter，循環直到 win_target 達成）→ friend_click → daily_get → daily_reward → mail_receive → exit → idle（一輪結束）

`self_pvp` 目標另有 `battle_self_ready` 分支。

## 兩種 timeout 語意（容易搞混）

| 變數 | 值 | 用途 | 行為 |
|---|---|---|---|
| `ENTER_TIMEOUT` | 10 min | `handle_enter` 專用 | 超時 → `STATUS_HOME`（回頭重走 BackTitle，非放棄） |
| `SECONDARY_TIMEOUT` | 10 min | `handle_friend_click`/`handle_daily_get`/`handle_daily_reward`/`handle_mail_receive` 共用 | 超時 → **應該**直接 `STATUS_EXIT`（放棄這輪，見下方 bug） |
| `BackTitle()` 內部 | 15 min | 判斷是否該升級成 `RunningCheck` → `reboot_count` → `RebootRemote()` | 依賴呼叫方**不要**每次呼叫完就重設 `status_time` |

## 已知 bug pattern：SECONDARY_TIMEOUT 分支誤呼叫 BackTitle 導致無限迴圈（2026-09-03 修復）

**現象**：account 卡在 friend_click/daily_get/daily_reward/mail_receive 任一階段，每 10 分鐘一次 log 寫「XXX timeout -> BackTitle retry」，反覆數十輪、數小時，semaphore 鎖不放，擋住其他遊戲排程。

**根因**：4 個 handler 的 timeout 分支是：
```python
if time.time() - acc["status_time"] > SECONDARY_TIMEOUT:
    ...
    BackTitle(acc)
    acc["status_time"] = time.time()   # ← 呼叫完馬上重設
    return
```
`BackTitle()` 內部要 `status_time` 累積滿 15 分鐘才會觸發 reboot escalation，但外層每 10 分鐘就把時鐘歸零，15 分鐘門檻永遠碰不到 → 無限重試，永不放棄也永不升級。`SECONDARY_TIMEOUT` 旁邊的原始註解寫「超時直接 EXIT」，但實際程式碼從未這樣做過。

**wiki 記載但原始碼不存在的假修復**：`llm-wiki/wiki/game-automation-system.md` 的「Bug 修復記錄（2026-08-22）」table 宣稱有 `stuck_count` 機制（累計 2 次→ExitAPP）。2026-09-03 直接 grep `PokeCard.py` 全文確認**沒有 `stuck_count` 這個字串**。文件與原始碼不符，本次以原始碼為準，wiki 需要更正（尚未做，見 STATE.md 待辦索引/archive/2026-09-17-old-storage-style/RESUME.md 原始記錄）。

**修法（已套用，2026-09-03）**：4 個 handler 的 timeout 分支改成對齊註解原意——直接 `acc["status"] = STATUS_EXIT`，不再呼叫 `BackTitle()`。`handle_exit` 會呼叫 `ExitAPP()` 乾淨關閉、設回 idle，是有界、安全的收尾，不會觸發 `RebootRemote()`。

**受影響/不受影響 handler 清單**（O1 audit，11 個 handler 全數檢查）：

| handler | 命中 pattern？ | 說明 |
|---|---|---|
| handle_idle | 否 | 純 log，無 status_time 操作 |
| handle_home | 否 | 只在 `BackTitle()` 回傳 True（成功）時才重設，合理 |
| handle_enter | 否 | 只在真正有進展或 ENTER_TIMEOUT 轉 STATUS_HOME 時重設 |
| handle_battle | 否 | 無 status_time 操作 |
| handle_battle_end | 否 | 只在 BattleReturn 成功時重設 |
| handle_battle_self_ready | 否 | 無 status_time 操作 |
| **handle_friend_click** | **是** | 已修復 |
| **handle_daily_get** | **是** | 已修復（今天卡住的就是這個） |
| **handle_daily_reward** | **是** | 已修復 |
| **handle_mail_receive** | **是** | 已修復 |
| handle_exit | 否 | 終點狀態，無 status_time 操作 |

## 已知 bug pattern：`runsikulix -r` 的全域命名空間會覆蓋 Python builtin（2026-10-04 實跑失敗）

`PokeCard.py` 以 folder mode（`runsikulix -r`）執行時，SikuliX 會把 Region／Screen 的方法暴露成腳本的全域函式，名稱與 Python builtin 重疊者會蓋掉 builtin。2026-10-04 09:35 第一次實跑 `plans/pokecard-entergame-detect-per-account` 的程式碼，`WaitWindows` 內的 `all(n in running for n in names)` 丟出 `Exception Error: all(): expected 0 args; got 1`，整輪在 `RunSelfPVP START` 後 33 秒終止（主 log `09:35:54_ExceptionException Error: all(): expected 0 args; got 1`）。離線 stub 測試沒有重現，因為 stub 的 `sikuli` 模組不包含這個覆蓋。

**規則**：在 `PokeCard.py` 內不要使用 `all()`／`any()` 這類疑似被覆蓋的 builtin（本次已改為 `set(names) <= running`；`set`／`list`／`sorted`／`int`／`str` 已有實跑證據可用）；離線 stub 測試在 `exec` 前須往 namespace 注入同名的 0 參數函式（例如 `all`）來模擬覆蓋，並對修復前的 blob 驗證測試會失敗。

## Semaphore 相關（跟這次事故有關的背景）

- `common.Semaphore(file, "wait")` 是 60 秒 poll、無 timeout 的阻塞等待——PokeCard 卡住時鎖不放，其他排隊腳本會一直等，不會自己 timeout 放棄。
- PokeCard 是 manual-only、排隊制（tray click 觸發 pending），跟 Nikke/GF2/Bahamut 的「每日一次、排隊等待」設計一致。
- 詳細 semaphore 生命週期、雙層鎖設計、reboot_count/RebootRemote() 的完整脈絡見 wiki `game-automation-system.md` PokeCard 章節（這部分跟原始碼一致，只有 stuck_count 那段不一致）。

## Contract 修復索引（2026-09-14 建立）

依 `../../sikulix-maintain-method/agent/PROJECT.md`「方法論1：Contract修復的程式碼註解紀律」——程式碼裡只留一行 `# plans/<contract>（日期/commit）：<摘要>` 指標，完整推導留在對應 Contract 檔案，不重複貼進程式碼。本表格是查「這行為什麼長這樣」的入口，2026-09-14 commit `a5c46bf` 把 PokeCard.py 既有的塞爆長註解精簡成一行指標時同步建立。

| 程式碼位置（函式/約略行號，2026-09-14 精簡後） | Contract / 來源 | 一行摘要 | commit |
|---|---|---|---|
| `SECONDARY_TIMEOUT` 常數（~117行） | `plans/pokecard-secondarytimeout-cross-account-margin` | 600→780秒，跨帳號飢餓安全邊際 | `fe6a2dc` |
| `FRIEND_CLICK_TIMEOUT` 常數（~123行） | `plans/pokecard-friendclick-queue-drain-timeout` | friend_click 專屬13分鐘，不沿用全域 SECONDARY_TIMEOUT | `328f0db` |
| `HOME_TIMEOUT` 常數（~126行，F7） | 無 Contract 檔案（早於 Contract 慣例，2026-09-03），全文見 `../CODE-COMMENT-ARCHIVE.md` | 獨立 `home_since` 計時，避免與 BackTitle 共用 status_time 被重設打斷 | `fdfcc59` |
| `BackTitle()` 重開機前重設`home_since`（F7修復） | 無 Contract 檔案，全文見 `../CODE-COMMENT-ARCHIVE.md` | 給重開機一個全新HOME_TIMEOUT額度，避免重連期間被外層保底搶先判定放棄 | `fdfcc59` |
| `PassClick()` 兩張X圖案收緊至0.96相似度（F7事故） | 無 Contract 檔案，全文見 `../CODE-COMMENT-ARCHIVE.md` | 跨畫面誤點風險偏高，獨立subagent審核兩輪建議收緊 | 無記錄 |
| `BackTitle()` 動作序列後重驗證（~330行附近） | `plans/pokecard-backtitle-no-reverify` | 動作序列後補一次10秒有界重新驗證 | `3525416` |
| `friend_click()` 頂部 FLOW（3步→2步） | `plans/pokecard-friendclick-page-flow` | 收斂成「一步一個PAGE」，行為不變 | `ced16ac` |
| `friend_click()` 的 `backtitle_ok` guard | `plans/pokecard-daily-chain-state-refactor` | `run_flow()` idx==-1 restart-from-0 時，recover()未成功需由action自行擋下 | `43b1ad1` |
| `daily_get()` FLOW設計 + DGDone截圖點 | `plans/pokecard-daily-chain-state-refactor` + `plans/pokecard-completion-screenshot-reliability` | 改寫FLOW；截圖點移到函式結尾零等待被動核對 | `43b1ad1`, `ece2ec1` |
| `daily_reward()` FLOW設計 | `plans/pokecard-daily-chain-state-refactor` | 四分頁獎勵軌道系統改寫FLOW | `43b1ad1` |
| `daily_reward()` 全部領取步驟（`_claim_all_reward_tracks`） | `plans/pokecard-daily-reward-taskpage-nav-fix` | 補上「不管分頁先點全部領取」缺漏步驟 | `95e5ed9` |
| `mail_receive()` FLOW設計 + MRDone截圖點 | `plans/pokecard-daily-chain-state-refactor` + `plans/pokecard-completion-screenshot-reliability` | 改寫FLOW；截圖點涵蓋check已為真路徑 | `43b1ad1`, `ece2ec1` |
| `RunSelfPVP()` self_pvp私人房間離開（~1060行附近） | `plans/pokecard-selfpvp-room-exit-missing` | 打完先離開私人房間再進friend_click，否則BackTitle守門永遠等不到True | `4deb2a2` |
| `handle_friend_click()` 專屬timeout + F10截圖 | `plans/pokecard-friendclick-queue-drain-timeout` | 改用專屬FRIEND_CLICK_TIMEOUT | `328f0db` |
| `handle_friend_click()` BackTitle有界重試 | `plans/pokecard-friendclick-completion-timing` | 成功後單次確認閘bug，改有界重試3次 | `0fb9a1b` |
| `handle_daily_get()` BackTitle有界重試 | `plans/pokecard-dailyget-completion-timing` | 同款確認閘bug第二案例，改有界重試3次 | `2253264` |
| `Enter_battle()` 新增 `sec`/`clear_ad`/`stuck_capture_label` 可選參數（~453行） | `plans/pokecard-personalenterlimit-enterbattle-zerowait` | 零等待pic_click間歇失敗（78%）修復；PersonalEnterLimit呼叫點傳15秒+清彈窗+截圖，其餘3呼叫點零差異 | `53290f0` |
| `SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`/`BACKTITLE_TIMEOUT`（新常數）/`HOME_TIMEOUT`（~117-137行） | `plans/pokecard-timeout-inflation-revert` | 還原一組無Contract佐證的+600秒統一異動，回到840/780/900/1200秒 | `2a9dd06` |
| `Enter_battle()`／`PersonalEnterSelfPVP()` 5處確認檢查改用 `pic_click(method="find")`（~464/706/713/720行） | `plans/pokecard-timeout-inflation-revert` | 依方法論4，預期會出現的裸region.exists改用method="find"，失敗自動截圖 | `1607709` |
| `BattleSurrender()` 的 `common.CapturePic("battle_not_found")`（~382行） | `plans/pokecard-capturepic-battle-not-found-overwrite` | 補上時間戳記，避免同症狀連續觸發時診斷截圖自己覆蓋自己（本次事故正是這樣遺失了關鍵證據） | `26cccc6` |
| `friend_click()` 的 `_open_others_collection_and_process()` 40-loop（~789-826行） | `plans/pokecard-friendclick-dailyget-state-precision-redesign` | 40-loop改分段chunk設計（`FRIEND_CLICK_CHUNK_SIZE=8`），`acc["fc_dragged_total"]`跨呼叫持久化取代區域變數`dragged_count`，解決跨帳號主迴圈飢餓（sikulix-maintain-method根本解法採用） | `ba1fbd1` |
| `daily_get()` 的 `EnterShopRedeemPanel` step（~847-880行） | `plans/pokecard-friendclick-dailyget-state-precision-redesign` | 新增商店卡在「購買寶可金塊」錯誤畫面偵測+主動`BackTitle`回收，取代被動等`SECONDARY_TIMEOUT` | `b90b893` |
| `__main__`收尾區塊 `RunSelfPVP(5)` 後的 `RebootRemote()`（~1389-1392行） | `plans/pokecard-runselfpvp-conditional-reboot` | 無條件重開機改成只在`daily_reward`真的沒鎖上（失敗/逾時）才重開，正常完成不再多重開一次 | `36a7f3e` |
| `friend_click()` 頂部 FLOW（2步→3步，`OpenOthersCollectionAndProcess`拆成`EnterOthersCollectionPage`+`ProcessFriendQueue`，~751-876行） | `plans/pokecard-friendclick-collection-page-split` | 設計補完（非根因修復）：新增真PAGE check偵測「非預期頁面」；`ProcessFriendQueue.action()`新增`backtitle_ok`guard，防堵`detect_stage()`判定`idx=1`時繞過安全閘的resume-skip路徑 | `94f65ec` |
| `friend_click()` 頂部 FLOW（3步→2步→3步，最終為`EnterFriendListEntry`+`EnterOthersCollectionPage`terse寫法+`ProcessFriendQueue`） | `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup` | 依使用者指定風格簡化：check鎖定目的地頁面、action鏈式`pic_click and pic_click`；3輪修正（method="find"誤用loop、多餘guard、誤合併成單一PAGE）後定案為維持3步；同批次精簡全檔案27處歷程敘事註解 | `da6b276`（起始）～`c1fc306`（QA核准定案） |
| `daily_reward()`/`handle_friend_click()`/`handle_exit()` 若干F10續修v2／獨立review敘事 | 無 Contract 檔案 | 完整原文已搬到 `../CODE-COMMENT-ARCHIVE.md`（`pokecard-friendclick-flow-simplify-and-comment-cleanup`執行時搬出） | `da6b276` |
| `daily_reward()`的`_claim_all_reward_tracks()` `DRClaim`截圖前註解（~856行） | `plans/pokecard-completion-screenshot-reliability` | 旗標`daily_reward_claimed`變True跟拍照是同一原子事件，`daily_reward()`明確排除在該Contract主修復範圍外（見其O1 item4），原3行「O1 item 4」敘事壓成1行指標 | `d8eabd9` |
| `daily_get()`的`flow_done`短路判斷註解（~830行） | `plans/pokecard-dailyget-blank-screen-app-reload`（等同：完整推導在`pokecard/items/todo-dailyget-blank-screen-app-reload.md`，本項無獨立plans/檔案） | 改採信`run_flow()`回傳值，避免`BackTitle()`已離開商店畫面後的再次核對常態性撲空；**此異動本身尚未commit**（跟同一輪還在進行中的4步FLOW重寫WIP綁在一起，無法單獨隔離），註解已壓成1行但暫時只存在工作區 | 待commit |
| `BackTitle()`新增第10條清單規則（~353行），偵測卡在「對戰」分頁+點回首頁tab | `plans/pokecard-enterbattle-stuck-tab-recovery` | 走正式`/project-run`流程（Contract→QA計畫審核2輪→執行→待QA執行後審核）；新裁2張樣板圖（`1790500001001.png`對戰文字/`1790500001002.png`首頁tab圖示），`Finder.findAll()`靜態驗證通過(a=1,b=0,c=1)；範圍限定`Enter_battle FAIL`裡「卡在對戰分頁」子案例（09-29當天6次裡的2次），另外4次「站在HOME畫面找不到目標圖」子案例明確排除、另開[todo-enterbattle-home-screen-target-not-found.md](../items/todo-enterbattle-home-screen-target-not-found.md) | `2544641` |
| `__main__`收尾區塊，`RunSelfPVP(5)`與`RunPool(limit,50)`之間新增`utility.CloseRemote()`（~1292行） | 無 Contract 檔案，使用者直接裁示 | 使用者指出`RunPool`會開兩個帳號視窗，CRD連線撐不住`RunSelfPVP`遺留視窗+`RunPool`新視窗雙開，故在兩階段之間插入既有`CloseRemote()`呼叫（跟收尾那次是同一個函式），讓`RunPool`自己透過`OpenRemote()`的「已開啟則no-op」機制重新建立乾淨連線 | `6f132ef` |
| `EnterGame()` 改寫為 `EnterGame(acc=None)`，新增 `DetectWindows()`／`WaitWindows()`（~260-330行） | `plans/pokecard-entergame-detect-per-account` | 只啟動缺視窗的目標帳號、可指定帳號；四個呼叫點不動；走 `/project-run`（Contract→QA計畫審核4輪→執行→QA執行後審核＋D1複審核准）；離線stub測試25項PASS、變異測試通過；commit `eb38844`（已 push origin+nas）；**O3 待觀察（RED）** | `eb38844` |
| `BackTitle(acc, force=False)` 階梯＋`handle_home` 逾時改為 `BackTitle(acc, force=timed_out)`＋`ExitAPP(acc, strict=False)`＋`accounts.recover_count`（~328-397、966-985行） | `plans/pokecard-backtitle-home-recover-unify` | home逾時先關窗重開、仍卡住才`RebootRemote()`，移除所有`STATUS_EXIT`直接路徑（使用者裁示）；不涵蓋商店／Google Play放大視窗與零視窗（維持`RebootRemote()`，defer）；走 `/project-run`（QA計畫審核2輪→執行→QA執行後審核＋複審核准）；離線stub測試47項PASS、32個變異全數被抓到；commit `cbdda75`（父 `eb38844`，已 push origin+nas）；**O3 待觀察（RED）** | `cbdda75` |
| `handle_battle()` 開頭逾時出口（`time.time() - status_time > BATTLE_FORCE_TIMEOUT` → `STATUS_HOME`）＋`handle_battle_self_ready()` 開戰分支兩帳號 `status_time` 重設（`handle_battle` ~1048-1053、`handle_battle_self_ready` ~1102-1104行） | `plans/pokecard-battle-status-timeout-exit` | 補缺失的 `battle` 狀態機出口（畫面離開對戰時不再空轉）；開戰重設避免「等夥伴」的時間被算進 battle 逾時而誤殺剛開始的對戰（QA harness 實測復現），並連帶修正 `BattleResult` 20 分鐘／`BattleReturn` 15 分鐘的過期基準；隔離 commit 須另帶 `BATTLE_FORCE_TIMEOUT` 宣告 1 行（HEAD 無，使用者 WIP）；走 `/project-run`（QA 計畫審核4輪）；離線 stub 測試＋14 個變異全數被抓到；**未 commit（待使用者授權）；O3 已於 10-05 19:43 真實事件驗證（GREEN，單一事件；恢復並非立即，見 done 文件）** | 未 commit |
| `Game_run()` 內嵌守衛（`acc["region"] is None` 且 status 不在 `(IDLE, HOME, EXIT)` → `STATUS_HOME`＋重設 `status_time`＋`continue`；`Game_run` ~1209-1214行） | `plans/pokecard-morning-run-completion-regression` | 10-06 早上 run 在 account1 `friend_click` 因 `acc["region"]=None`（BackTitle 重開機分支清掉）丟 `'NoneType' … 'exists'` 終止整輪；8 個 status 的真實 handler 皆會丟（QA 實測），ENTER 不豁免；O1 119單位審計歸因：本 session 的 commit 皆非原因，環境（MuMu商店視窗蓋住）＋使用者 WIP 無 friend_click 逾時出口（自09-30）＋`Game_run` 無守衛；只防崩潰、不保證完整收完，行為變更見 done 文件；走 `/project-run`（QA計畫審核3輪、執行後審核）；**已 commit（2026-10-06 使用者授權，已 push origin+nas）；O1/O2 GREEN；O3 待觀察（RED）** | `a3c16bc` |
| `friend_click()` 的 `_process_friend_queue` 內 `click_all`（~810行）與 FLOW 第3步 check（~843行）補 `region=region` | `plans/pokecard-friendclick-check-region-scope` | 全螢幕搜尋讓 account1 的按鈕滿足 account2 的 check → 跳過導航、空等30秒零點擊（10-07 account2 27個tick／855秒）；只補 region，不動 B／C／D 與 `dragDrop`（F1 defer）；走 `/project-run`（QA計畫審核5輪）；O1／O2 靜態驗證見 Contract Evidence，**O4 真實 run 驗證 RED**；`friend_click()` 重寫版是使用者未 commit 的 WIP，遊戲 repo 未 commit | 未 commit（WIP） |
| `daily_get()` 的 `_claim_free_gift()` 在 `step3 = ` 之後新增 `if not (step2 and step3): return False` guard（~874-875行） | `plans/pokecard-dailyget-claim-gift-confirm-guard` | step2／step3 任一失敗不再寫 `daily_get done`、不再回 True，交給 `handle_daily_get` 既有重試與 `SECONDARY_TIMEOUT`；領取持續失敗時最長多等 14 分鐘並可能走到 `RebootRemote`（F2，已向使用者揭露）；邏輯層模擬 O3 通過、**O5 真實 run 驗證 RED（待使用者手動觸發）**；F3（step2 樣板疑似比對到商店本身）、F5（DGDone 成功路徑多半拍不到）defer；遊戲 repo 未 commit（PokeCard.py 含使用者 WIP） | 未 commit（WIP） |
| `Enter_battle()` 步驟②失敗後的有界重點導覽圖示迴圈（`for n in (1, 2)`，~521-545行，game-automation repo 工作副本） | `plans/pokecard-enterbattle-fail-20261021-step2-reclick` | 步驟②（點導覽圖示後找「玩法」10 秒）失敗時，盲重點導覽圖示最多 2 次、圖示找不到即放棄；不新增函式／常數／參數、不改任何 timeout／門檻。**步驟① 22 次未處理**；有效性待後續真實排程 log（單次實跑只能寫「觀察到成功」）；盲重點是已揭露取捨（重點時不先確認畫面）；`Detail` 的 `Not Found` 計數因重點會多出，與 10-21 基準不可直接比較 | 未 commit（game-automation repo 待使用者裁示） |
| `Self_pvp_password()` 改為 inner STATE FLOW（`PW_FLOW` 2 步 `pwd_dialog_open`／`pwd_fill_and_ok`＋尾端 marker 確認，`PokeCard.py` ~750–790行，game-automation repo 工作副本） | `plans/pokecard-selfpvp-password-state-flow` | 對話框已開時不再重點設定按鈕；點了設定按鈕後 20 秒窗（host 10 秒＋guest 10 秒，`sec` 不變）內兩個偵測圖都沒看到即提早結束，不再盲打 `zxcvbnml`／空等 ok 10 秒／`wait(7)`（失敗路徑最壞算式 47→23 秒，**算式與離線 harness，非遊戲實測**）。回傳契約與兩個 log 標記不變；outer FLOW 與 `common.py` 不動。**未實跑（偏離規則 10，見 item）**；成因（對話框為何不出現）未知；F3／F4／F5 不被本修法改善；取捨 (1)–(4) 見 [item](../items/todo-selfpvp-password-state-flow-passive-observation.md)；工作副本 `PokeCard.py` 同時含上一列 Contract 的 O2 改動 | 未 commit（game-automation repo 待使用者裁示） |

**「已知 bug pattern」段不需更新（2026-10-22）**：本次未發現新的 bug pattern——是把既有「連續 `pic_click` 無 `check`、失敗後仍盲打」的流程改成已記載的 STATE FLOW 寫法，沒有新的錯誤樣式需要收錄。

### 2026-09-28 規則9a稽核記錄（`grep -n "plans/\|commit [0-9a-f]\{7\}"`全檔案核對）

跑過`AGENT.md`規則9a要求的核對指令，抓到2處違規（皆已修復，其中1處是這次session自己稍早造成的）：
1. `daily_get()`的`flow_done`註解（2行）——這次session自己加的，已壓成1行（見上表，尚未commit）。
2. `daily_reward()`的`DRClaim`前「O1 item 4」註解（3行）——既有違規，已壓成1行並commit（`d8eabd9`，見上表）。

核對後其餘24個`plans/`/`commit`指標均為單行，無其餘違規。**教訓**：規則9a寫在文件裡不會自動生效，這次是因為使用者另外要求「確認歷程記錄都在專案」才促成回頭跑檢查——建議往後每次實際touch到PokeCard.py的段落收工前就跑一次，不要累積到多輪之後才一次清。

### 共用依賴變更記錄（非PokeCard自己的Contract，跨專案影響）

**`libs/common.py`的`CapturePic()`路徑消毒修復**（commit `69a2443`，由Nikke專案session實作+push origin/nas，2026-09-28）：修正`item`參數若含完整路徑（例如透過`utility.sikuli`的`img()`取得跨bundle圖片時）會產生不合法檔名、甚至同名覆蓋的問題。改用`item.split("_",1)`取出時間戳前綴、只對剩餘部分做`os.path.basename()`再重組。已核對：對任何不含路徑分隔字元的字串（PokeCard.py現有全部呼叫點皆屬此類，例如`"{}_{}FCStuck"`/`"BackTitle_timeout"`）這個轉換數學上保證是no-op，不影響PokeCard現有行為。PokeCard自己未直接呼叫`RebootRemoteByChrome()`（那是Nikke/GF2在查的另一支函式），不受該討論範圍的`sleep(300)`/`sec=0`問題影響。
| `_process_friend_queue()`四分支(a)/(b)/(c)/(d)+冪等捲動說明（~739-776行） | `plans/pokecard-friendclick-dailyget-state-precision-redesign` | 多行推理敘事壓成單行標籤，完整推導本就在該Contract的O1子問題2/O2 evidence三個書面模擬走查範例裡，非新內容 | `8baf142` |
