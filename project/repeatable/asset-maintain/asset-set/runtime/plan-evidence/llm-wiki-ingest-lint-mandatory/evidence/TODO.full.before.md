# 待辦事項

## [遊戲點擊]

- [ ] **[遊戲點擊][使用者] GF2 10-07 驗證與 known-good 快照（需使用者操作；Claude 沒有 CRD 畫面、不能代跑）** <sonnet>
  Notes:
  背景：10-07 `GF2.py:409` 改 `<=`、Market 每周免費改動皆已部署但未 commit；動 live 前沒拍快照（`sop-known-good-snapshot.md` §3 要求）。`known-good.ps1 -Action list -Script GF2` 目前無任何快照。
  1. 拍快照——前置：GF2 沒在跑（semaphore 空閒），且今天 `0AutoLog\GF2_*_Log.txt` 有 `GF2_End` 無 Traceback（12:51–13:53 輪已符合）。
     `& <WORK-SCRIPT>\sikulix-known-good\known-good.ps1 -Action snapshot -Script GF2`
     預期：`D:\GameKnownGood\GF2\<日期_時間>\` 出現並含 `KNOWN-GOOD.txt`；無證據會拒絕（不要 `-Force`，除非另有證據）。
  2. 遊戲內看今天「活動每天三場資源」是否已消耗／領到（10-07 是活動最後一天）。回報：有／沒有。→ 才能結 `items/todo-f3-special-event-dates.md`。
  3. 遊戲內大廳看「遠航巡錄」入口是否還在。回報：在／不在（在的話哪個位置）。→ 對應 `items/todo-getreward-voyage-enterpage-force-break-1007.md`。
  4. 10-07 晚上輪（約 21:10）跑完後，叫 Claude 查：主 log 的 `LimitEvent_Complete LimitEvent daily mission`／`LimitEvent_Guild end`、`EnterPage_WhileForceBreak` 是否再現、Market 第三個樣本。
  完成定義：1 有快照；2、3 有使用者回報；4 有 log 查證結果寫回 STATE。
  邊界：GF2 正在跑時不要拍快照；`GF2.py`／`1791303854742.png` 的 commit 仍待使用者裁示（兩個 commit 用 HEAD 快照隔離），不在本項內。

- [ ] **[遊戲點擊][Claude] 驗證 GF2.py 補回的 semaphore 實跑** <sonnet>
  Notes:
  2026-08-29 補回 GF2.py 的 wait/lock/finally release（L718/L720/L743-745），Jython 語法檢查已過，但未實跑。
  同批的 Ankulua.py、Bahamut.py 已實跑驗證通過。
  驗證方式：GF2 下次被觸發後查 GF2_<date>_Log.txt，應依序出現
  「RemoteRun_lock.txt wait.」→「created.」→「GF2_Start.」→ 流程 →「deleted.」。
  這條沒通過之前，plans/game-script-semaphore-restore/ 的 Contract O2 不得宣稱 GREEN。
  另一條線：2026-08-29 GF2 被觸發三次（06:02、18:05、23:17），只有清晨那次跑完；
  18:05 那次 log 停在 EnterGame_StartGF2Launcher，23:17 那次完全沒寫 log，待查。

- [ ] **[遊戲點擊][Claude] SikuliX 啟動 BAT 的 Done echo 作用不如預期且 LOG 位置需調整**（sonnet）
  原文：
  遊戲點擊 sikulix 要啟用的 BAT 有一行 echo [%date% %time%] Done. >> D:\GF2.txt
  作用不如預期，存 LOG 位置也要調整
  ```
  cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
  "<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\GF2.sikuli
  echo [%date% %time%] Done. >> D:\GF2.txt
  exit /b
  ```



- [x] **[遊戲點擊][Claude] 建立 game-automation-ops SKILL**（2026-08-20）
  涵蓋：排程未啟動診斷 SOP、finish semaphore 機制、bat 修復 checklist
  診斷 SOP：D:\GF2.txt 判讀（1 秒完成 = SikuliX 未啟動）；bat 修復：cd /d + 完整路徑（Dropbox Smart Sync 路徑短名問題）
  Finish semaphore：Detail\<Project>_<Project>_<date>_Log.txt，ONLY 在 session 完整跑完時建立，RebootV4 / game-scheduler 公式一致
  與現有 game-sikulix-skl-deploy 分工：後者管打包/部署，本 SKILL 管診斷/修復
  背景：2026-08-04 事故（Nikke/GF2/Bahamut 全未啟動）整理出的 SOP；詳見 project_sikulix_game_automation.md § game-scheduler bat 修復 + finish semaphore 機制
  同時整合 #18（SikuliX 截圖命名 SOP）：SKILL.md + KNOWLEDGE.md 均已收錄


- [x] **[遊戲點擊][Claude] RebootV4 排程責任拆分（主計畫）**
  計畫文件：workflow-backup/plans/glittery-hopping-forest.md
  子任務：Step0(game-sikulix-index更新) + #1(Ankulua.sikuli) + #2(Bahamut.sikuli) + #3(game-scheduler.ps1) + #4(Task Scheduler) + #5(RebootV4縮減)
  執行順序：#1 ∥ #2 → #3 → #4 → 觀察期 → #5
  原文：
  RebootV4 的「排程/觸發」和「點擊/執行」兩種責任分開。
  排程改 PS Task Scheduler，點擊還是 SikuliX，Ankulua/Bahamut 各自拆出成獨立 sikuli 專案。

- [x] **[遊戲點擊] RebootV4 縮減（移除已拆出邏輯，依賴 #1~4 穩定 1 週後）**
  計畫文件：workflow-backup/plans/plan-rebootv4-trim.md
  最後執行，觀察期滿後再動
  原文：
  #1~4 穩定後，從 RebootV4 移除 Ankulua/Bahamut/排程 loop 邏輯。

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp s2 修復 — 主計畫追蹤（Phase 1-6）**
  計畫文件：workflow-backup/plans/pokecard-selfpvp-s2-fix.md
  Phase 1：環境穩定（日期 dialog + stale IDE）→ 未開始
  Phase 2：截取 s2 載入後畫面（識別新按鈕）→ 未開始
  Phase 3：裁切新 s2 樣板圖 + findAll 驗證 → 未開始
  Phase 4：代碼修正（s2 handler + 日期 dialog 防呆）→ 未開始
  Phase 5：打包部署 + selfpvp 完整流程驗證 → 未開始
  Phase 6：更新 SKILL（遊戲慢反應知識 + process log）→ 未開始

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp Phase1：環境穩定（日期 dialog + stale IDE）**
  前提：無（最先執行）
  1-A：確認是否停 PID 11248（stale SikuliX IDE，無 -r 參數，需使用者確認）
  1-B：清除「日期已變更，將回到標題畫面」dialog（P/Invoke 已確認無效，選項見計畫文件）
  1-C：確認兩帳號穩定在「対戦」或「首頁」畫面

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp Phase2：截取 s2 載入後畫面**
  前提：Phase 1 完成
  點「與他人對戦」(account2: 986,732)，等 loading 完成後截圖（SaveShot，不用 CapturePic）
  識別子選單按鈕佈局（s2 目標）；同時截取「日期已變更」dialog 供後續使用
  注意：loading 17-43 秒出現，完成後再等 20-30 秒；daily reset 後更慢；回避 14:00±5 分鐘

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp Phase3：裁切新 s2 樣板圖 + findAll 驗證**
  前提：Phase 2 完成
  裁切新 s2 按鈕（Unix ms timestamp 命名，安全邊距，存 PokeCard.sikuli\）
  裁切「日期已變更」OK 按鈕圖片（供 BackTitle() 防呆）
  findAll 驗證新圖有效；確認 s3 圖 1780299294630.png；確認 s4 圖 1780299480862.png

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp Phase4：代碼修正（s2 handler + 日期 dialog 防呆）**
  前提：Phase 3 完成
  更新 handle_selfpvp_s2：舊圖 1780299266720.png → 新 s2 圖，timeout 45s → 120s
  清理 handle_selfpvp_s1：移除診斷用 wait(1.5) + CapturePic "_s1click_diag"
  BackTitle() 加「日期已變更」dialog 防呆（若 Phase3-B 圖備好）
  更新 CHANGELOG.md

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp Phase5：打包部署 + selfpvp 完整流程驗證**
  前提：Phase 4 完成
  打包 .skl + git commit（game-sikulix-skl-deploy SOP，git add 只加 PokeCard.py + 新圖）
  啟動腳本，監控 log（game-sikulix-run-validate SKILL 情境 B）
  驗收：log 出現 selfpvp s1->s2->s3->s4->Self_pvp_password->battle self start->daily_reward

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp Phase6：更新 SKILL（遊戲慢反應知識 + process log）**
  前提：Phase 5 完成（可獨立排程）
  更新 game-sikulix-template-recapture SKILL：加「遊戲反應極慢」知識（用戶指示：記在 SKILL 裡）
  寫 process log：診斷過程、根因、修復方式

- [ ] **[遊戲點擊][Claude] 驗證 PokeCard RunSelfPVP 並行化效果**
  原文：
  RunSelfPVP navigation 並行化（selfpvp_s1~s4）已 commit，尚未實際跑過驗證。
  計畫：workflow-backup/plans/pokecard-selfpvp-optimization.md
  **2026-07-31 更新**：v1（c6e6cc9）測試失敗，原因是 handle_selfpvp_s1~s4 有 retry-click else 分支，
  在畫面過渡中重複點擊造成中斷。v2（dcda82e）已移除 else 分支，改為純被動等待，待下次跑時驗證。
  **2026-08-01 更新**：`game-sikulix-run-validate` SKILL 建立，情境 B（PokeCard 直接執行 SOP）及 RunSelfPVP 驗證標準已固化，下次執行時直接參照該 SKILL 進行。
  驗證重點：
  1. log 裡兩帳號的「selfpvp s1->s2」是否交錯出現（並行有效）
  2. BattleSurrender 後 defeat 畫面是否比 wait(14) 更快觸發
  3. 全程順跑到 friend_click → daily_get → exit

- [x] **[遊戲點擊][Claude] 修正 game-sikulix-index PokeCard 描述錯誤**（已完成 2026-10-15：SKILL.md 第 52 行已更正並 bump v1.3.5，見 plans/skill-index-pokecard-desc-fix；Notes 中「並行化（selfpvp_s1~s4）」為舊描述，現行 PokeCard.py 已無 handle_selfpvp_s*，未採用）
  原文：
  SKILL.md 裡 PokeCard 那行寫「含 limit 限時功能（LimitEndDate 守衛）」，該功能從未實作。
  正確描述：RunSelfPVP 雙帳號互打收感謝，navigation 已並行化（selfpvp_s1~s4）。
  需依 asset-set 規範更新（asset-governance 已退役；PURPOSE.md 先修正描述，SKILL.md 版本號 bump，不再用 CHANGELOG.md）。


- [ ] **[遊戲點擊][Claude] 修 Nikke InfinitePass() 呼叫未定義函式crash**
  原文：
  Nikke.py:262 的 InfinitePass() 呼叫 InfinitePassGetCheck()，但這個函式全檔案沒有任何 def 定義，是個一直存在的舊bug。2026-07-27、2026-07-28 log都各自撞到一次(Exception Error: global name 'InfinitePassGetCheck' is not defined)，都發生在該次執行快跑完(InfinitePass階段)時，watchdog隨後自動重啟，沒有造成資料損失，但每次都提早結束當輪任務。發現於「Nikke加速計畫」驗證過程中，跟該計畫本身無關。

- [ ] **[遊戲點擊][Claude] 查 Nikke CapturePic 偶發路徑拼接錯誤**
  原文：
  2026-07-28凌晨04:22、04:30各出現4次`CapturePic Error: [Errno 13] Permission denied`，錯誤訊息裡的檔名疑似把一段完整路徑當成單純檔名拼接進去(例如`042215_D:\Dropbox\Imag.png`這種畸形字串)，研判是某處呼叫`common.CapturePic(item)`時傳入的`item`參數本身含有路徑字元。根因尚未查證(不確定是`RebootV4.py`還是`Nikke.py`哪個呼叫點造成)。發現於「Nikke加速計畫」驗證過程中，跟該計畫本身無關。
  **2026-09-27更新：根因已對照源碼確認**——`libs/utility.sikuli/utility.py`的`img()` helper為了跨bundle路徑需求回傳完整絕對路徑（不是檔名），`RebootRemoteByChrome()`等函式呼叫`common.pic_click(img("xxx.png"), method="wait")`失敗時，自動截圖機制把這個完整路徑當`pic`傳給`CapturePic()`，截斷22字元後產生中間帶`:`的不合法檔名，導致存檔失敗。09-26/09-27兩天共出現42次（比07-28那次的8次規模更大）。已跟PokeCard討論修法方向（建議修`CapturePic()`本身加`os.path.basename()`輸入消毒），詳見`project/repeatable/game-automation/nikke/items/todo-capturepic-permission-denied-fullpath.md`。尚未動手修，等使用者裁決。

- [ ] **[遊戲點擊][Claude] 確認NIKKE前哨基地派遣任務註解狀態**
  原文：
  NIKKE 這個前哨基地的派遣任務為了確認東西 # Mark 掉了沒跑
  FrontlineBaseMissionSetOff()
  確認完記得改回來把註解拿掉

- [ ] **[遊戲點擊][Claude] 評估用VM跑腳本避免佔用桌機**
  原文：
  評估加一個vm來執行腳本，避免執行腳本桌機被佔用。

  2026-07-24調查結果：家用機桌機的規格與當時資源快照已另行記錄（含硬碟空間、CPU/記憶體、Hyper-V與Nox衝突現況），這裡不重複列。

  結論與待評估方向：現在的資源狀況（記憶體幾乎滿載+Hyper-V會跟Nox既有衝突+CPU只有4核4緒）不利於直接在這台桌機疊加VM。若目的是「避免桌機被佔用」，疊VM在同一台機器上仍會搶同一份CPU/RAM，不一定真的解決痛點；更值得評估的方向可能是把腳本挪到別的實體機器（例如本來就在跑遊戲的遠端筆電、或NAS），而非在本機加開VM。這部分尚未定案，留待後續規劃。

- [ ] **[遊戲點擊][Claude] Semaphore卡死缺乏自動釋放機制**
  原文：
  處理semaphore會卡太久這個幫我加入 todo，我希望他有更聰明的運作機制。

  背景：2026-07-24發現 `RemoteRun_lock.txt` 卡了11小時未釋放（前一天17:27建立至今），導致每輪 RebootV4 迴圈對 Nikke/GF2 的 `check_project_need_start` 都因為鎖檔存在直接 `return False`，遊戲完全沒被觸發執行。懷疑根因是 `RebootV4.py` 的 `ClearDesktop()`：while 迴圈裡 `tmp` 初始化後從未遞增，`if tmp>30: break` 永遠不會觸發，只要卡在等待畫面上某張圖消失就會無限迴圈，`restartNox()` 因此卡死，semaphore 永遠走不到 `finally` 的 release。

  待設計方向（尚未定案）：例如 semaphore 檔案加上建立時間戳、`Semaphore("wait")` 的 while 迴圈加上超時上限並強制釋放+記log警示、或先修好 `ClearDesktop()` 本身的 break bug 讓它不會無限卡住。相關SOP見 `game-sikulix-skl-deploy` SKILL。

- [ ] **[遊戲點擊][Claude] 改善遊戲腳本執行效率(exists/while防呆 vs wait/while完整性的效率取捨)（家用機）**：**使用者原文**：這個工程會比較浩大也比較長期，我要改進遊戲腳本的運行效率，讓他花更少時間可以跑完。現在的為了防呆寫了while去包exists click，造成有很多是花在不存在的圖片。現在下一步是確定動作會用wait click，但是也偶爾會等不到步驟就整個失敗，然後又為了避免失敗沒跑完整又把整個流程包while，完整性是有了可是效率就很差。

**Claude的理解**：核心是「正確性/完整性」跟「效率」互相拉扯的問題，具體分兩層：

1. **`exists`+`while`防呆模式浪費時間**：為了防呆而用`while`包住`exists`檢查（`pic_click`的while模式或類似邏輯），如果那張圖其實常常不存在（例如檢查某個偶發彈窗），整個while迴圈都在「確認它真的不在」上面空轉，白白耗時間。

2. **`wait`必經步驟的失敗成本過高**：「確定動作」（一定要發生的步驟）用`wait`模式（等到出現才點），但偶爾等不到（可能圖片時機沒抓準、網路延遲、UI跳轉比預期慢）就直接觸發那個步驟失敗；為了不讓單一步驟失敗拖垮整個流程的完整性，又把**整段流程**包一層外層`while`重試——問題是：失敗通常是**局部**的（某一步沒等到），但重試機制是**全域**的（整段流程從頭來過），單一步驟的小失誤要付出「整段流程重跑」的代價，效率損失很大。

**可能的改善方向**（待後續深入規劃，非定案）：
- 用`game-log-query.ps1`（今天剛建的log查詢工具）+ 已經補強的`pic_click`詳細log，先**量測**實際瓶頸在哪——哪些「防呆檢查」的图片真的常態性不存在（可以考慮拿掉while或縮短逾時）、哪些「必經步驟」的wait逾時比例高、大概是哪個環節（可能只是`sec`參數設太短，不一定要動架構）
- 考慮更**局部化的重試**，而不是整段流程包while——`common.py`裡`detect_stage`/`run_flow`這組函式概念上已經是「往回檢查目前卡在哪個stage、只從那個stage開始重跑」的局部恢復機制，但目前不確定各遊戲腳本是否有一致採用，值得盤點現況
- 區分「防呆型exists檢查」（預期常態不存在，不該用while空轉）跟「必經型wait檢查」（預期一定會出現，逾時才是異常）兩種語意，可能需要在流程設計上更明確標示，而不是每個環節都用同一種保守寫法

**2026-07-24補充：使用者提出的具體卡點候選**（待用`game-log-query.ps1`實際量測驗證，非定案）：
1. `BackToTitle`流程裡`exists`檢查的圖片太多，跑一輪要花很久
2. 卡住到觸發reboot的地方——對應上面「整段流程包while重試」那類全域重試代價
3. `while`迴圈設定的觸發break次數太多，空轉太久才跳出
4. `wait click`有一個步驟等不到，會導致整個流程直接fail——對應上面「wait必經步驟失敗成本過高」那個問題的具體案例

**範圍評估**：這個工程橫跨全部現役遊戲腳本（Nikke/PokeCard/GF2/RebootV4），是今天完成的「舊一代函式退役到pic_click」之後的下一層優化，屬於流程/架構層級的改善，不是單純換函式呼叫。使用者已表明這是長期工程，不急著馬上動手，先記錄問題本質等後續規劃。

  **2026-07-26 補充：盤點結果 + 定案的下一步做法**：
  查證 `common.py` 確認上面第166點的疑問——`detect_stage()`+`run_flow()` 才是真正的局部恢復機制（`detect_stage`從FLOW清單尾端往回偵測目前卡在哪個stage，`run_flow`只從那個stage之後開始跑，失敗不會整段重來），但**目前只有 `PokeCard.py` 用了這組機制（4處）**，`Nikke.py`/`GF2.py` 完全沒用過。`Nikke.py`裡目前唯一在用的類似機制是 `StepsRun()`（僅2處，`FrontlineBaseRecycleRoomUpdate`那段），但那是不同、較弱的機制：失敗就把整份steps清單從頭重跑（最多5次），本質上還是全域重試，只是重試範圍縮小到子流程而非整個遊戲主流程，不是真正的「只從卡住那步接著跑」。

  使用者定案的下一步做法（因為是重構工程，要先試一段完整案例再把方法記下來，之後同樣模式套到其他段落不用每次重新推導，節省來回成本）：
  1. 先用 `game-log-query.ps1` 實際量測最近幾天 Nikke/GF2 log，找出真正最耗時/最常觸發重試的段落——不要用猜的，上面第169點列的4個候選卡點都還沒實測驗證過
  2. 挑量測出來、效益最明顯的那段當試行重構的完整小案例，套用 `run_flow`/`detect_stage` 模式（可參考 `PokeCard.py` 既有4處實際用法）
  3. 重構完把方法（如何設計每個stage的偵測函式、跟`StepsRun`/`exists`+`while`舊模式的取捨判斷準則）記下來，之後同樣套到其他段落時可以直接照做

  使用者這次先不動手，只把規劃記下來，之後再排時間做。

  **2026-07-27 第一輪試行完成（部署中，待驗證）**：`game-log-query.ps1` 新增第7個action `hotspots`（讀Detail log算相鄰事件時間差+Failed/Not Found次數排行，已排除跨run閒置與semaphore排隊等雜訊）。實測後依使用者指示排除`BackTitle()`/`EnterGame()`鏈（牽動面最大，這輪先不碰），選定`FrontlineBaseRecycleRoomUpdateEnter`/`Update`（`Nikke.py:519-541`，全檔案唯一已用`StepsRun`、且每天被呼叫8次的段落）當試行目標，把`FrontlineBaseRecycleRoomUpdateEnter`改成`common.run_flow`局部恢復。已依`game-sikulix-skl-deploy`SKILL部署（commit `f187a67`，已push origin+nas），**但部署當下尚未經過任何排程實跑驗證**，需等下一輪排程(21-24或04-08)跑完後用`game-log-query.ps1 search -Pattern "Enter_recycle_room|Enter_upgrade_tab|Select_category"`確認新程式碼真的執行。過程中意外發現「即時連遠端探測」的測試方法本身不安全（會跟`RebootV4`自己寫Detail log的動作產生檔案鎖衝突，實際造成`RebootV4`兩次`CapturePic Permission denied`），之後不再用這種方式測試，改成部署後被動查log驗證。完整細節見 `[[home/project_sikulix_game_automation]]` 「Nikke 加速計畫」章節。

  **2026-07-28驗證成功**：跨兩輪排程(04:02起跑、07:12watchdog重啟後那輪)的Detail log都出現`run_flow`/`detect_stage`專屬訊息(`check`/`detect`/`current stage`/`run` + 三個stage名稱)，全天無`[StepsRun][FrontlineBaseRecycleRoomUpdateEnter]`字樣、無相關Exception，證實新程式碼確實執行且穩定。第一輪試行完成。同一天log另外發現兩個跟本次改動無關的既有問題（`InfinitePass()`呼叫未定義的`InfinitePassGetCheck`、`CapturePic`偶發路徑拼接錯誤導致Permission denied），已如實記錄在project memory但**尚未另開TODO追蹤**。下一步：持續觀察1-2天確認長期穩定 + 整理run_flow適用性判斷準則供套用到其他候選段落。

  **2026-07-29補充：run_flow方案的stage判斷風險**：**使用者原文**：目前規劃就是往 run_flow 這裡去發展。可是會有一個問題，就是一個 stage 到下一個 stage 如果中間的 loading 太久或者轉場動畫太長，這邊沒辦法判斷現在是哪一個 stage 就會再重頭開始，結果就是浪費時間，這個考量也要算進去。


- [x] **[遊戲點擊][Claude] SikuliX截圖預設數字檔名難以辨識，想解決命名問題（家用機）**（2026-08-20）
  命名規則定案：`<game>-<element>.png`（全小寫，連字號，不含 flow 名稱）；不一次性批量改名，維護時摸到哪個 .sikuli 就順手改。
  SOP 已整合進 game-automation-ops SKILL.md / KNOWLEDGE.md（`screenshot-naming-convention` slug）；同步更新 game-sikulix-index index SKILL（v1.3.3）。
  原文：SikuliX IDE 截圖抓圖片時，預設會用一串數字(時間戳，例如`1756267837785-1.png`)當檔名，沒有實際打開圖片看內容，完全不知道這張圖是畫面上的什麼元素。累積下來的大量圖片資源(`.sikuli`資料夾裡)都是這種無意義命名，難以維護、難以判斷是否還在使用、也難以在做「清查封存用不到的圖片資源」那項TODO時人工比對。

- [ ] **[遊戲點擊][Claude] NAS舊Game Log依分類自動壓縮（家用機負責）**：`<NAS-SMB>\OldData\00 Old Game Log` 目前手動用壓縮軟體依分類壓縮節省空間，希望自動化。細節（分類邏輯、壓縮工具/格式、觸發時機）未定。

- [ ] **[遊戲點擊][Claude] 清查並封存用不到的圖片資源（家用機負責）**：遊戲改版後部分`.sikuli`/Ankulua引用的圖片已無效但未清理。Ankulua那邊問題嚴重（優先），Sikulix那邊可能有（次要）。目標：找出code中未被引用的圖片，封存（非刪除）。細節（比對方式、封存位置）未定。

- [x] **[遊戲點擊][Claude] GF2: 刪除 MarketOld() 死碼**（2026-08-23）
  commit 6da1bda：刪除 19 行，Market() 為現役版本。

- [x] **[遊戲點擊][Claude] Nikke: EnterArk() 加頁面狀態確認，避免無條件 BackTitle**（2026-08-24）
  commit 32bf37f：exists(1754626062761 競技場卡) → skip BackTitle。
  PVPchampionCheck 第二次 EnterArk(force=True) 維持強制重進行為。

- [ ] **[遊戲點擊][Claude] GF2: MissionPVPEnter() 加頁面狀態確認，減少 BackTitle 次數** <sonnet>
  Notes:
  MissionPVPEnter()（line 519）每次都先 BackTitle()，在 MissionPVP() 內被呼叫 4 次（lines 553/577/600/604）。
  若已在 PVP 任務頁可直接跳過 BackTitle()，仿 OpenBoxEnter() 模式加 exists(page_marker, 0)。
  需確認「已在 PVP 任務列表頁」的唯一識別圖（1753845447163.png 似乎是其中一個候選）。

- [x] **[遊戲點擊][Claude] GF2: Guild() 第二段 BackTitle 優化**（發現於 2026-08-28，實際已於 2026-08-24 commit `df35731` 修復，2026-09-27 查 log 時核對補勾）
  commit `df35731`：收完獎勵後若仍在公會頁（`exists(1753838567117)` 日常任務 tab），直接點 tab，省去 `BackTitle()` + 重進公會 + `sleep(5)` 的往返。現行 `GF2.py:274-278` 已是此邏輯。

- [x] **[遊戲點擊][Claude] Nikke: MoneyBuyStep 連續 3 次 BackTitle 優化**（2026-08-24 commit `df35731`，2026-09-27 查 GF2 log 時順便核對補勾）
  commit `df35731`：`MoneyBuyStep()` 開頭加 `exists(Pattern("1722240339630.png").similar(0.90), 0)`，已在商店頁則跳過 `BackTitle()`+進商店+點 tab，連續三次呼叫只有第一次需要完整導航。

- [ ] **[遊戲點擊][Claude] GF2: LivingRoom() 移除多餘 BackTitle** <sonnet>
  Notes:
  LivingRoom()（line 190）在 EnterRewardPage() 呼叫之間插了額外 BackTitle()（lines 196/229/238）。
  EnterPage() 已有狀態確認（while not exists: BackTitle + navigate），這些額外 BackTitle 可能多餘。
  需逐一確認每個 BackTitle 是否真正需要，先看 line 229（收派遣次數前）和 line 238（收休息室好感度前）是否仍在 reward page。

- [ ] **[遊戲點擊][Claude] 驗證 2604-06.exe SFX 雙擊解壓縮** <haiku>
  Notes:
  在 Windows 上雙擊 `<NAS-SMB>\OldData\00 Old Game Log\2026\2604-06.exe`，確認 SFX 自解壓縮 UI 正常彈出並可成功解壓縮。

- [ ] **[遊戲點擊][Claude] 確認 Q3 自動壓縮觸發（2026-10-01）** <sonnet>
  Notes:
  2026-10-01 game-scheduler 季初應觸發 compress-game-logs.ps1。確認項目：
  1. game-scheduler log 含 "Quarterly compress: triggering"
  2. log 含 "CompressGameLogs job started"
  3. NAS `<NAS-SMB>\OldData\00 Old Game Log\2026\2607-09.exe` 已生成
  4. NAS Record\、Record\Detail\ Q3（月份 07-09）原始 log 已刪除

- [ ] **[遊戲點擊][Human] 手動刪除 D:\DropboxRealSync** <haiku>
  Notes:
  Dropbox Smart Sync 佔位檔資料夾（10,460 個檔案），Dropbox 客戶端已不在執行。
  permission-lifecycle hook 阻擋 Remove-Item 自動刪除，需在 Windows Explorer 手動刪除。

- [x] **[遊戲點擊][Claude] dropbox-game-bridge README.md 對齊現況**（已完成 2026-10-14：commit 756e092；計畫 plans/dropbox-game-bridge-readme-align；對齊 TODO 所列四處；下列 Notes 為 2026-08 撰寫時的歷史描述） <haiku>
  Notes:
  功能段（line 4-7）仍描述 DropboxRealSync 為目的地；
  pull-scripts 程式碼區塊（line 32-38）仍顯示舊 DropboxRealSync 路徑；
  使用方法（line 111）仍說「每 2 分鐘」；使用限制（line 125）仍提 DropboxRealSync。
  腳本本體已正確，文件未同步。
  路徑：<WORK-SCRIPT>\dropbox-game-bridge\README.md

- [x] **[遊戲點擊][Claude] dropbox-game-bridge CHANGELOG.md 補 v1.3.0**（已完成 2026-10-14：commit 2db121a、15618ed；計畫 plans/dropbox-game-bridge-changelog-align；補記 TODO 所列三項於 CHANGELOG 現有條目；下列 Notes 為 2026-08 撰寫時的歷史描述） <haiku>
  Notes:
  v1.3.0 項目（降頻 2→10 分鐘、$dst 改 R:\CloudData 路徑、DropboxRealSync 廢棄）未寫入。
  磁碟上最新條目仍是 v1.2.0（2026-07-31）。
  路徑：<WORK-SCRIPT>\dropbox-game-bridge\CHANGELOG.md

- [x] **[遊戲點擊][Claude] 確認 game-automation-ops-skill 計畫是否完成**（已確認 2026-10-15：SKILL 建立於 commit ef5575b、計畫檔移出 plans/ 於 commit 96f22ae、SKILL 因 frontmatter 損壞停放於 commit 2807673；計畫內容落地情況與殘留項目見 plans/todo-game-automation-ops-skill-plan-check；下列 Notes 為 2026-08 撰寫時的歷史描述） <haiku>
  Notes:
  game-automation-ops SKILL 已建立且在 skill list 出現，計畫文件可能已過時。
  確認計畫內容是否完整落地，若是則刪除；若有殘留事項則拆出新 TODO。
  計畫文件：workflow-backup/plans/game-automation-ops-skill.md

- [ ] **[遊戲點擊][Claude] game-scheduler 運行中是舊碼，需重跑 deploy.ps1** <sonnet>
  Notes:
  2026-08-27 查證：運行中的 PID 5148 啟動於 08-26 01:22:05，但 SKILL.md 與 game-scheduler.ps1 的 mtime 是 01:43。PowerShell 只在啟動時讀一次腳本，所以該 process 跑的是編輯前的版本。
  成因：另一個 session 直接改了兩個檔（commit ad1adb9）但沒跑 deploy.ps1。符合 feedback-game-scheduler-deploy-missing 描述的失效模式。
  處理：跑 game-scheduler 資料夾下的 deploy.ps1，它會 parse 驗證、停掉舊 process、啟動新的、再驗 log。
  風險：重啟會打斷正在跑的遊戲腳本，需挑無排程執行的時段。

- [ ] **[遊戲點擊][Claude] game-sync log 每日 227MB，輪替有效但產出量過大** <sonnet>
  Notes:
  2026-08-27 已清掉 2.3GB 的失控舊檔（修復前殘留，最後寫入停在 08-15 04:07），並加進 gitignore。
  日期輪替本身有效：0AutoLog 下 game-sync_2026-08-26.log 227MB、08-27 那份 117MB，舊的有被 archive 帶走。
  未解決的是產出量本身——約 227MB 一天、7GB 一個月流向 NAS。要評估降低 robocopy 的 log 詳細度（關掉逐檔進度與目錄列表）或改成只記摘要。

- [x] **[遊戲點擊][Claude] PokeCard: self_pvp handle_exit 卡死缺乏夥伴斷線恢復** <sonnet>
  Notes:
  2026-09-06 事故：account2 於 03:01 因 BackTitle 連續 20 分鐘失敗觸發 HOME_TIMEOUT → STATUS_EXIT，
  handle_exit()（PokeCard.py:967-970）對 target=="self_pvp" 一律轉 STATUS_IDLE，未區分「win_target
  已達成」vs「逾時被迫退出」兩種情況。account2 永久卡在 idle，account1 因 self_pvp 需雙帳號同時
  處於 BATTLE_SELF_READY 才能開戰（PokeCard.py:889-902），單獨在 ENTER↔HOME 間無效循環，
  從 03:03 到使用者 08:36 手動介入，卡死 5.5 小時零進度，系統無任何 watchdog 偵測到此狀態。
  方案 A 已實作（2026-09-06，commit 29885df，已 push origin+nas）：handle_exit() 的 self_pvp
  分支改為只在 win_count>=win_target 時進 IDLE，否則回 STATUS_ENTER 重試。新增 log 訊號
  `<account> self_pvp EXIT before win_target -> retry ENTER` 供驗證。asset docs（SKILL.md
  v1.2.0/KNOWLEDGE.md/CHANGELOG.md，commit b54daa3）已同步記錄。
  獨立 subagent review 判 CORRECT-BUT-INCOMPLETE，抓到兩處遺漏並已修正（commit 4766f34）：
  (a) 沒分辨 reboot_count>3（連線真的不可恢復的終點）跟其他退出，回 ENTER 會變無窮迴圈——
  reboot_count>3 時改維持進 IDLE；(b) 回 ENTER 沒重置 secondary_timeout，導致真的打完也會
  被誤判不鎖 daily_reward——已加上重置。
  **2026-09-27 真實情境驗證通過**：account2於15:25:26觸發`home timeout -> STATUS_EXIT`
  （這次上游原因是`EnterGame retry missing`，不是原始事故的BackTitle連續失敗，但走的是同一條
  handle_exit分支），15:25:45正確印出`account2 self_pvp EXIT before win_target -> retry ENTER`，
  隨後15:26:05起連續多輪`account2 enter`——確認帳號真的回ENTER重試、沒有停在idle，方案A的
  驗證訊號如預期出現。詳見`project/repeatable/game-automation/pokecard/items/todo-home-timeout-entergame-retry.md`
  （該項記錄了這次事件的完整log但未意識到跟本項是同一個修復的驗證案例，事後對照才發現）。
  次要待查（本項驗證範圍外，未解決）：account2一開始為何觸發`home timeout`（這次是
  `EnterGame retry missing`，2026-09-06原始事故是BackTitle連續失敗，兩次上游原因不同，
  不假設同一根因）。
  方案 B（保險網，未實作）：偵測「夥伴已 idle 但自己 win_count 未達標」超過 N 分鐘 → 強制雙帳號
  一起 BackTitle/EnterGame 重跑——方案A已驗證通過，暫不評估是否需要加方案B。

- [x] **[遊戲點擊][Claude] F9：battle_self_start 標記檔補逐場 release**（2026-09-07 lock race 部分 confirmed；2026-09-08 依新驗證標準下修過度宣稱）
  Lock race 本身已由 log 驗證（log 是被驗證對象本身，非代理指標，符合規則）：11:43:57 啟動的
  RunSelfPVP(15) 完整跑完全部 15 場、零筆 `Semaphore lock race, retrying...`。
  **2026-09-08 更正**：「15 場全部真的打贏、GREEN LIGHT 完成」這個更廣的陳述沒有遊戲畫面
  佐證，屬於過度宣稱，已下修為「腳本流程走完，遊戲端實際結果未獨立確認」。勾選維持（TODO
  本來就針對 lock race 這個具體 bug），過度宣稱的部分詳見
  `project/repeatable/game-automation/pokecard/runtime/RESUME.md`。
  Notes（歷史記錄）:
  使用者原文：「他從一點到現在跑不完，我剛剛手動停止了，為什麼跑不完，25場卡在第幾場」
  查明：PokeCard `RunSelfPVP(25)`，02:12:46 啟動，兩帳號都完成第 1 場（win count: 1/25），
  第 2 場開戰瞬間卡死，main log 從 02:31:55 起完全沉默（因為卡住訊息是 detail-only），
  detail log 顯示 `Semaphore lock race, retrying...` 每分鐘一次、連續 326 筆（02:31:56~07:54:02，
  使用者手動停止為止）。
  根因（獨立 subagent review 判 CONFIRMED）：`handle_battle_self_ready()`（PokeCard.py:896-899）
  每場開戰呼叫 `CheckDailyFinish('battle_self_start',"lock")`，但這個標記檔只在 `RunSelfPVP()`
  開頭 release 一次，不是逐場。舊版 `Semaphore("lock")` 盲寫覆蓋無害；2026-09-06 為修
  Nikke/PokeCard 搶 `RemoteRun_lock.txt` 改成 `os.open(O_CREAT|O_EXCL)` 原子性獨佔建立後，
  round 2 起這個檔案早已存在、永遠不會被清除，每場開戰都撞 EEXIST，卡進無窮重試迴圈——
  是我自己 2026-09-06 那個修復造成的回歸。review 額外確認：這個標記檔全專案沒有任何地方
  讀取其存在與否（write-only、無 gating 作用），release 安全；全專案其他 `CheckDailyFinish
  (...,"lock")` 呼叫點都有前置 `"exists"` 守衛，只有這一處沒有。
  第一版修法（commit 18a186f）：`lock` 呼叫後立即補上對稱的 `release`——使用者指出
  這只是治標：「semaphore不應該跟進入戰鬥有交葛，他們處理完全不同事情，之後也是這樣」。
  改為架構性修正（commit 141b5e4，已 push origin+nas）：`common.py` 的 `CheckDailyFinish()`
  完全不再呼叫 `Semaphore()`，自己直接實作 exists/lock/release/get/increase，`"lock"`
  永遠無條件覆寫；`Semaphore()` 收斂回只服務 `RemoteRun_lock.txt`。移除 18a186f 補丁。
  獨立 subagent review 判 CORRECT：逐一核對 Nikke/GF2/PokeCard 全部呼叫點無人依賴
  舊的原子語意，get/increase 邏輯無 copy-paste 落差，PokeCard.py revert 正確。
  asset docs（SKILL.md v1.4.0/KNOWLEDGE.md/CHANGELOG.md，commit be0af60）已同步記錄。
  使用者追問「另外寫一個一樣的機制是不是很蠢」——141b5e4 把 exists/release/get/increase
  整段複製到 CheckDailyFinish 確實多餘，這幾個操作沒有獨佔語意可言，不會被連坐影響，
  已重構成共用 `_marker_*` 工具（只有「lock」寫入動作本身保持兩邊各自獨立實作），
  行為完全不變，commit `26f6253`，已 push origin+nas。
  **尚未驗證**：等下次 `RunSelfPVP` 跑到第 2 場，查 detail log 確認不再出現
  `Semaphore lock race, retrying...`，且正常繼續往下走，才能勾掉。
  流程備註：本次先加 TODO → 走 project/repeatable/game-automation/pokecard 的 agent/AGENT.md 讀取順序 →
  派獨立 subagent 驗證假設 → 才動手修，全程照使用者 2026-09-07 指示的順序進行。

- [ ] **[遊戲點擊][Claude] F10：account1 每日任務卡在 friend_click（連續 3 天重現）** <sonnet>
  Notes:
  使用者原文（09-08）：「今天account1的獎勵收取還是沒有點到」
  已查證：09-06、09-07、**09-08** 三天，account1 都在 win target 達成後卡在
  `friend_click()`（PokeCard.py:711-730），10 分鐘 SECONDARY_TIMEOUT 後被迫 EXIT，
  `daily_reward NOT locked`——09-08 這輪：`16:58:36 WIN TARGET REACHED 5/5` →
  `17:12:13 friend_click timeout -> STATUS_EXIT`，跟前兩天訊號序列完全一致。
  同一輪 account2 都成功走完整條每日任務鏈路——確認是 account1 特有、連續三天
  可重現的問題，不是模板圖全域失效（這是 log 可佐證的部分，非過度宣稱）。
  detail log 顯示 account1 每次嘗試都對 `1780562075422.png`/`1780562096236.png`
  回報 Not Found，接著卡在 `region.exists("1780562135525.png", 30)` 反覆等待。
  **根因仍未查出**（log 看不到畫面實況，依新驗證標準不能只憑 log 猜）。
  原計畫手動觸發+人工監看截圖，經跟 Nikke/GF2 確認後改案：人工監看是已知雷
  （會搶 Detail 資料夾寫入鎖、易切走 CRD 焦點截到本機桌面）。已改成腳本自己
  在 `SECONDARY_TIMEOUT` 觸發時呼叫 `CapturePic` 自動截圖（commit `44b2ae7`，
  已 push origin+nas），純被動等下次卡住時自動留證據，不用人力監看。
  詳見 `project/repeatable/game-automation/pokecard/runtime/RESUME.md` F10。

- [ ] **[遊戲點擊][Claude] wait-click fail 逐步收斂（長期工程，一步步來）** <sonnet>
  Notes:
  使用者定調：`method="wait"` 都是「確定的連續步驟」，任何一筆 `Failed` 都代表流程有問題，
  不是雜訊；截圖量一直不少；要一步步把這些流程弄順，讓 `wait` fail 變少。
  **明確禁止**改成 `method="exists"` 來規避——那是掩蓋問題，不是修好問題。
  第一輪（2026-09-09）已完成蒐集＋整理：2026-09-08 一天全部 5 支腳本共 66 筆
  `[pic_click][wait]...Failed:`，Nikke 佔 60 筆（23 個相異目標）最多，Ankulua 4、
  GF2 1、PokeCard 1、Bahamut 0。已核對高頻目標的呼叫函式與目前 `sec` 設定值，
  完整清單與現況／下一步已轉成 CONTRACT.md 格式追蹤，見
  `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`
  （原始清單原樣搬入同目錄 `evidence/2026-09-08-waitclick-fail-catalog.md`）。
  **這輪只做蒐集＋整理，尚未動手修任何一個**。下一步依 evidence 檔案建議，優先
  處理次數高、`sec` 短的目標（Nikke `go_back()` sec=1 x13、Ankulua `ClearDesktop()`
  sec=1 x3~4）；PokeCard 的 MUMU 廣告關閉目標需要先跟使用者確認語意分類（廣告
  不保證出現，可能該用 `exists` 而非 `wait`，這不算規避，是原本分類就可能錯）。
  Nikke 還有 18 個低頻目標尚未核對呼叫位置，留待下次繼續整理。

- [ ] **[遊戲點擊][Claude] PokeCard: RunSelfPVP(5) 結束後視窗未關閉，拖垮遠端筆電** <sonnet>
  Notes:
  使用者原文（2026-09-12）：「RunSelfPVP(5) 結束後沒有把視窗關掉，造成跑
  RunPool(target="limit", win_target=50) 的時候兩個 account 都還在，遠端
  筆電不堪負荷運作極慢」。尚未查證根因（`RunSelfPVP()`/`CloseRemote()`
  相關程式碼、`ExitAPP()` 呼叫時機），只記錄使用者回報現象。依「診斷收斂
  紀律」（`commands/game-shared-change-guard.md` D 節）先存待辦，本輪
  優先處理另一件事（`friend_click` 收取失敗）。

- [ ] **[遊戲點擊][Claude] PokeCard: account2 分頁疑似被廣告帶到不相關頁面，觸發整體 reboot** <sonnet>
  Notes:
  2026-09-13 01:15 真實案例：`daily_reward` 全部領取修復（commit 95e5ed9）
  部署後第一次真實排程，account1 `friend_click` 40-loop 成功完成（`011503_
  account1FCDone.png`）、`BackTitle()` 約12秒內正確帶回首頁——這兩份對應
  Contract（`pokecard-backtitle-no-reverify`／`pokecard-daily-chain-state-
  refactor`）的 O3 第一筆正面證據。但同時 account2（右側視窗）的瀏覽器
  分頁列出現 4 個分頁，前景停在 Google Play 商店頁面推薦不相關遊戲
  「仙劍奇俠傳」，不是 PokeCard 畫面（`011503_account1FCDone.png`／
  `011515_BackTitle_timeo.png`／`011543_RebootRemote.png` 三張截圖右側
  皆同一頁面，未隨時間變化）。懷疑是 MuMu Android Device 串流過程中
  廣告被誤點、開新分頁搶走前景焦點。`01:15:43_find_games TIMEOUT:
  expected 2 but got 1` 觸發既有 `WhileForceBreak_Reboot` 保底機制、
  執行 `Reboot.bat`——保底機制有正常運作、自我修復，但這輪因此提前
  中止，account1/account2 都沒機會走到 `daily_get`/`daily_reward`，
  `daily_reward` 修復的 O3 這次依然沒被驗證到。只有一次樣本，未深入
  查（需即時連線才能確認廣告內容/點擊來源，成本高），待觀察是否反覆
  發生同一種症狀，若重複出現再另開 Contract 處理。
  詳見 `project/repeatable/game-automation/pokecard/runtime/RESUME.md`。

- [ ] **[遊戲點擊][Claude] PokeCard: friend_click() 改成 PAGE-based FLOW／STATE 設計** <sonnet>
  Notes:
  使用者裁示（2026-09-13）：跟先前 `daily_reward`/`mail_receive` 被指出
  「FLOW 概念跑掉了」同一種批評，`friend_click()`（PokeCard.py:739-823）
  也要比照 `PersonalEnterSelfPVP()`「一步一個 PAGE」慣例重新設計（check＝
  該頁面被動識別標記，action＝從上一頁進到這一頁的單一點擊）。
  **重新設計時務必一併查清楚以下兩個 2026-09-13 真實觀察到、機制尚未查證
  的卡點**（不要只做架構重構、不解決實際卡點）：
  1. 00:57-01:15：account2 瀏覽器分頁疑似被廣告帶到不相關 Google Play
     頁面，導致 `find_games` 偵測失敗觸發整體 reboot（見上一條 TODO）。
  2. 11:09-11:52：**兩帳號同時**卡在 `friend_click()` 逾時退出
     （`11:32:14_account2 friend_click timeout`、`11:52:27_account1
     friend_click timeout`），具體卡在哪個子步驟未查——跟既有三份
     GREEN Contract（`pokecard-friendclick-queue-drain-timeout`／
     `pokecard-daily-chain-state-refactor`／`pokecard-backtitle-no-
     reverify`）修過的機制是同一種復發、還是全新第六種，需要重新查
     detail log／截圖才能判斷。
  完整時間軸、log 時間戳、截圖檔名已詳細記錄於
  `project/repeatable/game-automation/pokecard/runtime/RESUME.md`
  最上方區塊，重新設計前先讀那裡，不要重複調查。
  **另記**：同一時段使用者也查證過 `RunPool(limit,50)` 期間的
  `PersonalEnterLimit`／`Enter_battle` 卡住迴圈是否為本 session 修復
  造成——已排除（該函式 08-25 後 19 天未改動），使用者裁示不回復舊版本
  （舊版本沒有失敗偵測，回復只會讓失敗變靜默，風險更高），不在本項
  範圍內處理，僅供對照參考。
  **狀態更新（2026-09-13 稍晚）**：PAGE-based FLOW 重構已完成並經QA核准
  （`plans/pokecard-friendclick-page-flow/`，commit `ced16ac`）；上述兩個
  卡點後續各自另開Contract處理（account2廣告分頁劫持記錄待觀察未修復；
  兩帳號同時逾時追出全新根因「成功後單次確認閘」，見下一條TODO）。

- [ ] **[遊戲點擊][Claude] sikulix-maintain-method：確認 daily_get 是否撞到「成功後單次確認閘」pattern，累積案例供未來SKILL化** <sonnet>
  Notes:
  使用者裁示（2026-09-13）：`friend_click`的`handle_friend_click()`修復
  （`plans/pokecard-friendclick-completion-timing/`，commit `0fb9a1b`）
  過程中發現一個通用bug pattern——「成功後單次確認閘」（函式內部工作
  已成功，但緊接著單次`BackTitle(acc)`確認若剛好沒趕上視窗，成功被整個
  丟棄、帳號被舊計時器誤殺；若該函式是佇列驅動一次性設計，這是唯一一次
  推進機會，單純延後計時器沒用，需要有界重試這唯一一次確認）。已建立
  獨立專案`project/repeatable/game-automation/sikulix-maintain-method/`
  沉澱這個pattern（症狀/根因/診斷法/修法原則），目前只有1個確認案例。
  **已解決（2026-09-13晚間，精確log時序核對）**：`handle_daily_get()`
  確認是同一個pattern的第二個確認案例（非單純排程時機問題——但確認過程
  中同時發現排程飢餓也是真實、獨立疊加的因素，見下方新待辦）。已升級
  進`sikulix-maintain-method/agent/PROJECT.md`Pattern 1正式案例清單。
  修復（`handle_daily_get()`第二次`BackTitle(acc)`改有界重試，比照案例1
  fix pattern）已完成`/project-run` Contract流程，O1+O2 GREEN、QA執行後
  審核APPROVED，commit`2253264`已push origin+nas
  （`plans/pokecard-dailyget-completion-timing/`）。O3（真實情境驗證）
  尚未發生，待下次真實排程確認`daily_get()`成功後狀態機真的推進到
  `STATUS_DAILY_REWARD`。
  **新待辦**：跨帳號長呼叫佔用單執行緒主迴圈、排擠另一帳號的
  SECONDARY_TIMEOUT判定，是獨立於「成功後單次確認閘」的第二種通用觀察
  （2個真實案例：`pokecard-friendclick-queue-drain-timeout` F4同帳號版
  ＋本次跨帳號版），已記在`sikulix-maintain-method/agent/PROJECT.md`
  「觀察」區，尚未達正式pattern收錄門檻，也還沒有共識修法方向，累積中。
  **使用者原話**：「之後要整理出來儲存進SKILL」——累積更多確認案例後
  考慮正式SKILL化，目前專案定位是暫存/累積用途。

## [遊戲]

- [ ] **[遊戲][Claude] PSN/Steam/EGS免費遊戲提示通知**
  原文：
  我要一個提示去領免費遊戲的通知，PSN、Steam、EGS。先記起來，詳細我後面再補充。

## [HA]

- [ ] **[HA][Claude] 評估伊萊克斯洗衣機整合進 Home Assistant（家用機）**：家裡伊萊克斯（Electrolux）洗衣機可以連網，想看看能不能整合進 Home Assistant。細節（洗衣機實際型號、官方 App 名稱、是否有公開 API 或現成的 HA 整合/HACS 套件支援、跟插座那項一樣要先查證是否支援本地控制還是只能走雲端）待查證後才能規劃。

- [ ] **[HA][Claude] Home Assistant 主控面板不滿意，需要協助調整（家用機）**：家裡用 Windows 開 VM 架設官方 HAOS（Home Assistant OS）。目前對主控面板（dashboard）的呈現方式不滿意，但不熟悉怎麼調整/客製化。已知的具體痛點：
  1. **WiFi 智慧插座——版面配置問題**：插座卡片在面板上的呈現/排列不理想。
  2. **智慧插座仰賴官方雲端頁面，不是內網直連**：型號 Sonoff S31TPB (US)，共 4 個，官方 App 是易微聯（eWeLink）。目前控制插座要透過易微聯雲端服務，不是走 Home Assistant 內網本地整合（local integration），有延遲/依賴外部服務的疑慮。Sonoff S31 系列是常見的 Tasmota/ESPHome 刷機對象（社群刷機文件多），但這是根據型號名稱的一般印象，不是已查證的確切資訊——真正動手前要先查證這批 S31TPB (US) 實際韌體版本是否可刷、刷機是否會失去保固、以及是否有官方或 HACS 現成整合可以不刷機就走本地控制。
  3. **有天氣資訊卡片但不會調整顯示**：天氣卡片的呈現方式不知道怎麼客製化。
  4. **萬用紅外線遙控器——按鈕版面配置問題**：紅外線遙控器卡片上按鈕的排列/呈現不理想。

  跟現有 TODO「通勤天氣 App 延伸到手機/平板」項目提到的 Home Assistant 整合方向可能有關聯，可以一併考慮。細節（插座實際品牌/型號、想要的版面配置方式、天氣卡片想要的顯示格式）待進一步確認後才能規劃具體調整方案。 **操作方式偏好**：使用者偏好「開瀏覽器分頁，使用者自己登入 HA（Claude 不碰密碼欄位），登入後 Claude 幫忙導覽/點選調整」的方式（選項 1），不是純文字引導使用者自己操作。使用者表示現在還不是動手時機，之後真正要處理時再開始。

## [3D列印]

- [ ] **[3D列印][Claude] 電腦直連 BIQU B1 Plus SE 印表機，取代隨身碟中轉（家用機）**：印表機型號 BIQU B1 Plus SE。目前流程：電腦切好檔案存到隨身碟，拔隨身碟插到印表機上列印，想改成電腦可以直連印表機（不用隨身碟中轉）。細節（印表機本身支援哪些連線方式——USB 直連、網路連線走 Klipper/Moonraker 之類的方案、或原廠其他機制；電腦端要裝什麼软體）待查證後才能規劃具體做法，不確定就先不下結論。這是「3D列印」這個新分類底下第一個要解決的項目，這個分類下還會有其他項目，多半是操作提醒性質、比較零碎。 **材料/軟體**：列印材料用 PLA+；切片軟體是 Cura。

- [ ] **[3D列印][Claude] ROG Ally X 底座設計（支撐+Type-C減壓+喇叭+散熱）** <sonnet>
  Notes:
  計畫文件：<USER-HOME>\.claude\plans\12v-distributed-eich.md
  四區：[A] Ally X 45°斜面承重槽 [B] Type-C→HDMI 轉接頭固定減壓槽 [C] XH-A158 藍牙5.0擴大機+2×5W喇叭腔 [D] 120mm 12V 桌機風扇散熱腔
  待確認尺寸（量測後回來補）：轉接頭長寬高、喇叭單體外徑、XH-A158 板長寬
  電源方案暫未定，結構設計預留 12V DC Barrel Jack 孔位

## [工具]

- [x] **[工具][Claude] ask-gemini-web asset 建置完成**（2026-08-13）
  完成：仿 `ask-chatgpt-web` 建立 `ask-gemini-web`（Playwright + CDP 驅動 Gemini 網頁 UI），透過 `/execute-item` TDD 全部 7 個 items 已 GREEN，資產在 `<WORK-SCRIPT>\ask-gemini-web\`
  Live E2E 對真實 Gemini 帳號驗證兩次連續成功（PASS + 回答 + 實際刪除新對話）
  過程中發現並修正三處與原設計不同的地方（詳見資產 KNOWLEDGE.md）：
    - Gemini 需要真實登入的持久化 Chrome profile（不能像 ChatGPT 那樣用一次性 incognito）
    - 貼上內容要用 `execCommand('insertText')`，Gemini 的 Quill 編輯器不吃 ClipboardEvent 貼上
    - 刪除機制放棄側邊欄 diff（渲染時機不穩定常常誤判 skip），改用 Gemini 自己對話標題列的「刪除」選單，只對目前分頁開著的那則對話下手，更簡單也更安全
  用法：`ask-gemini-web.ps1 -Prompt "<文字>"` 取得 PASS/FAIL + 回答；多輪對話見 SKILL.md

- [ ] **[工具][Claude] Windows本機密碼管理小程式構想(DPAPI加密)**
  原文：
  Windows本機加密檔(DPAPI)
  我想要做一個小程式可以利用加密鎖定我的密碼紀錄
  有幾個方案，可能作成像 LASTPASS 可以網頁填密碼登入
  可能是桌面小程式可以下拉選擇然後給我複製密碼
  還需要再設計握
  先幫我記起來

- [ ] **[工具][Claude] 修 ask-chatgpt-web State B selector 失效** <sonnet>
  現象：`ask-chatgpt-web.ps1` 偶發 `FAIL / page state unknown`（exit 6）。2026-08-27 的 7786 股票查詢中連續三次重現，DIAG 簽章與 2026-08-09 首次樣本完全相同（`prompt_textarea: null` / `contenteditables_total: 0` / `textareas_visible: 1` / `dialog_count: 5`）。
  證據門檻：資產 KNOWLEDGE.md § `exit-6-flake-observed` 原要求「先補第二筆 State B DIAG 再修」，現已累積 4 筆一致樣本，門檻達成，該節已更新。
  候選修法（KNOWLEDGE.md 已寫好，不要臆測性擴充）：
    - `textarea[name="prompt-textarea"]:visible`
    - 偵測 >=3 個 role=dialog 先關閉再 race
  注意：caller-retry 不是可靠 workaround（三次連續都落在 State B）；open.js 固定無痕匿名視窗是設計，不要改成登入模式。
  資產路徑：<WORK-SCRIPT>\ask-chatgpt-web\

- [ ] **[工具][Claude] 7786 展望待補 ChatGPT 側** <sonnet>
  相依：必須先完成上一條 State B selector 修復。
  現況：<WORK-SCRIPT>\stock-query\reports\7786_20260827.md 的量化數字已經證交所查證完成，但展望段只有 Gemini 單邊，ChatGPT 側三次失敗留白，無法交叉比對。
  修好工具後可重跑展望段（不需重抓證交所資料），並補上兩側一致處／分歧處比對。

## [maintenance]

- [ ] **[maintenance][Claude] 正規化 8 份平鋪 plan 的 Contract 標題** <sonnet>
  Notes:
  TAXONOMY 規定 plans/ 採目錄形式（plans/<name>/<name>.md）；目前有 8 份舊格式平鋪在 plans/ 根下。
  NAS hook 的規則 5 用 case "plans/*/*.md" 比對，平鋪檔進不去，所以現在不受影響。
  但任何一份被遷移成目錄形式的那天，非標準的 Contract 標題就會觸發 fail-closed 硬擋。
  已知至少 plans/skill-registry-migration-plan.md:248 是 "## Contract        <- 執行前寫定..." 這種形式。
  做法：標題改為正好 "## Contract"，註解移到下一行；遷移前先做。
  驗證：grep -c "^## Contract[[:space:]]*$" 每份都要等於 1。

- [ ] **[maintenance][Claude] PowerShell危險操作未列入hook硬擋**
  原文：
  permission-lifecycle hook（hook-pretooluse-block.ps1）的硬擋危險樣式檢查（rm -rf/del force/git reset --hard 等）目前只掛在 `if ($toolName -eq 'Bash')` 這個分支上。PowerShell 工具呼叫 Remove-Item -Recurse -Force 等遞迴刪除指令不會被同樣攔下，只會走一般權限提示（PowerShell 分支目前只做 log，沒做 deny）。要評估是否把同一組危險樣式檢查也套用到 PowerShell 工具路徑。

- [ ] **[maintenance][Claude] workflow-backup-git.ps1 NAS index.lock 卡死無自動復原**（sonnet）
  背景：`Update-NasWorkTree` 函式（NAS bare repo worktree 同步步驟，約 131-149 行）用 `git checkout -f` 更新 `<NAS-WORK-SHARE>\claude-workflow-backup`，若前次操作中斷留下 git 原生 `.git/index.lock`，目前撞到只會印 WARN 放著不管，不會自動處理。2026-08-12、2026-08-13 兩輪對話都手動撞到同一個 stale lock（mtime 已超過一天），得手動確認無 process 佔用後刪除再重跑才修好。
  參考現有 `.push-owner` 協調鎖已有的 TTL 過期自動判斷（10 分鐘）邏輯，可比照。
  建議設計：checkout 失敗時，檢查 `index.lock` 是否存在且 mtime 超過安全門檻（例如 5-10 分鐘），超過則自動刪除後重試一次 checkout；仍失敗才印 WARN。
  對應檔案：<WORK-SCRIPT>\scripts\workflow-backup-git\workflow-backup-git.ps1（函式 Update-NasWorkTree）

- [ ] **[maintenance][Claude] permission-lifecycle audit -- delta 312 new rules (total: 424)** <sonnet>
  Notes:
  Signal B：allow rule 數量超過 watermark。Current: 424 | Watermark: 112 | Delta: 312（門檻: 30）。
  載入 permission-lifecycle SKILL Section C，跑稽核流程，完成後更新 watermark.json。

- [x] **[maintenance][Claude] permission-lifecycle audit -- delta 309 (total 424)**（2026-09-10）
  完成：跑 Section C 稽核——`list-stale` 0 筆 stale rule；`update-watermark` 更新至 112（2026-09-10）；
  `clear-audit-flag` 刪除 pending-audit.json。Signal A（wildcard 合併建議，約 50 條候選）已檢視但未套用，
  留待需要時再處理，不阻塞本項結案。

- [x] **[maintenance][Claude] force-workflow-build work-script 資料夾退役**（2026-08-18）
  完成：直接刪除 `<WORK-SCRIPT>\force-workflow-build\`（settings.json 無 hook 引用、~/.claude/commands 無對應指令檔）

- [x] **[maintenance][Claude] permission-lifecycle audit -- delta 305 new rules (total: 416)**（2026-08-23）
  完成：與 delta 312 同批稽核。stale=0；NO RULE 2 筆加 rule；watermark 更新至 115。

- [x] **[maintenance][Claude] permission-lifecycle audit -- delta 312 new rules (total: 423)**（2026-08-23）
  完成：stale=0；加 rule 4 筆（asset-governance quoted、executions/checks subdir、llm-wiki write/edit）；watermark→115；pending-audit.json 已刪。

- [ ] **[maintenance][Claude] NAS push 假陽性：確認 script 的 fetch 是否已足夠** <haiku>
  Notes:
  原始問題：2026-08-23 session 出現 `git push nas main` 回報 "Everything up-to-date" 假陽性（local tracking ref 提前更新但 NAS ref 實際未更新）。
  2026-08-30 改寫本項：原修法（在 wiki-save SKILL Step 4 的 push 後加 ls-remote 交叉驗證）已失效——Step 4 該日改為呼叫 workflow-backup-git.ps1，不再有裸 git 指令，照原修法會把裸指令請回來。CHANGELOG 已 bump v1.1.0，但是為了 Step 4 改寫，不是本項。
  現況：script 在 push nas 前會跑 `git fetch nas`（lock 協議 step 3），這在結構上就是原修法要手動做的事——刷新 tracking ref。
  2026-08-30 實測一次：local HEAD / nas ls-remote / nas tracking ref 三者完全一致，無假陽性。
  剩餘動作：這只是單次健康狀態觀察，不足以證明不會復發。後續若再遇到 "Everything up-to-date" 但 NAS 實際落後，就在 script 的 push nas 後加一段 ls-remote 比對；若數週未再出現，直接刪掉本項。

- [ ] **[maintenance][Claude] llm-wiki ingest SOP 加強制 lint 語氣** <haiku>
  Notes:
  2026-08-22 ingest 後 wiki-save-skill.md 成為孤兒頁（建立頁面但漏加 index），原因是 ingest SOP 有 lint 步驟但語氣非強制。
  修法：在 `<LEGACY-BACKUP-REPO>\llm-wiki\.claude\CLAUDE.md` Ingest SOP 第 3 步後加 note：
  「每次 ingest 完成後必須立即執行 Lint（Step 3.f 之後），確認無孤兒頁再回報。」

- [ ] **[maintenance][Claude] NAS bare repo push 失敗 SOP 固化到 Backup System wiki** <haiku>
  Notes:
  2026-08-23 診斷 NAS bare repo `unpack-objects abnormal exit`，花多輪 tool call 才找到根因（stale `tmp_objdir-incoming-*`）。
  inbox 已有 `session-20260823-0000-wiki-ingest-nas-push-repair.md`，下次 ingest 會更新 `[[Backup System]]`。
  額外動作：在 `[[Backup System]]` wiki 頁新增「## NAS Bare Repo 修復 SOP」段落（可等 ingest 時一併完成，或提前手動加）。
  路徑：`<LEGACY-BACKUP-REPO>\llm-wiki\wiki\backup-system.md`

- [ ] **[maintenance][Human] 手動加 Write(hooks\**) rule 到 user-wide settings.json** <haiku>
  Notes:
  permission-lifecycle 稽核（2026-08-23）Edit/Write cluster 建議加此 rule（7x/5 files）。
  auto-mode self-modification 政策擋下自動寫入。
  手動在 ~/.claude/settings.json permissions.allow 加入：
  Write(<USER-HOME>\.claude\hooks\**)

- [ ] **[maintenance][Claude] CWA API key 已進 git 歷史，需換發** <sonnet>
  Notes:
  CommuteWeatherApp 的 cwaAuthKey 於 commit 690e8c4 進入 git 歷史，至今仍在追蹤中的 work-script/CommuteWeatherApp/config.json。
  磁碟上另有 work-script/ipad-todo-app/config.json 帶同一把（2026-08-27 已加 gitignore，未曾進 git）。
  影響評估：該 key 以 URL query 參數傳給 CWA 開放資料 API，濫用後果為配額耗盡，非資料外洩，嚴重度中低。
  處理順序：
  - (1) 使用者到 CWA 開放資料平台換發新 key —— 只有使用者能做，Claude 不碰帳號
  - (2) 換發後 Claude 更新兩份 config.json 與 knowledge asset reference-cwa-opendata-api/CONTENT.md
  - (3) 決定要不要 git rm --cached + 加 config.example.json 停止未來追蹤（代價：全新 clone 還原時缺 config.json，需文件說明）
  - (4) 清歷史需 git filter-repo + origin/nas 雙 force-push，會重寫所有 commit hash，預設不做
  盤點日期 2026-08-27。

- [ ] **[maintenance][Claude] plans 未落實 TAXONOMY R3 目錄形式** <sonnet>
  Notes:
  TAXONOMY 規定 plans 採目錄形式（每個 plan 一個資料夾，內含同名 md 與 evidence 子目錄），但實際 8 份全是扁平 md、0 個目錄形式。
  而且 lint.ps1 只檢查 a 到 g 規則，不檢查 R3，所以這條規則從 P0 訂下到現在從未被驗證過。
  P7-A 做完後確認：這不是 P7 的實際前置（17 條義務沒有一條屬於某次具體工作），所以不阻塞任何事，但規範與現況不符仍應收斂。
  兩件事要一起做：遷移現有 8 份，以及讓 lint 涵蓋 R3，否則會再度漂移。

- [ ] **[maintenance][Claude] 4 個 skill frontmatter 損壞，停放在 _inbox 待修** <sonnet>
  Notes:
  game-automation-ops、game-sikulix-gf2、game-sikulix-nikke：frontmatter 只有 version，缺 name 與 description。
  game-scheduler：SKILL.md 本身就是 PowerShell 原始碼（deploy.ps1 會把它產生成 ps1），結構特殊。
  現況：已移到 skills 的 _inbox，registry 卡片已移除，Skill 工具叫不到（兩層深不被掃描）。game-sikulix-index 的工具表已標示為 Parked、改用路徑讀取。
  修好後要重新 promote 回正式區並加回 registry 卡片。

- [ ] **[maintenance][Claude] wiki-save 仍是 candidate，未 ACCEPT** <haiku>
  Notes:
  唯一還沒 ACCEPT 的 skill。P5 已為它建立 YAML frontmatter（原本 routing 文字放在 markdown 粗體）。
  剩餘動作：處理掉 wiki-save 的 CHANGELOG.md（lint rule f 唯一殘留項），registry 卡片狀態改成 active。

- [ ] **[maintenance][Claude] runtime log 被 git 追蹤造成 status 噪音** <haiku>
  Notes:
  CommuteWeatherApp 的 error.log、ask-gemini-web 的 gui-error.log 等是執行期產物，每次查 git status 都會出現。
  已追蹤的檔案要先解除追蹤（保留本機檔案的那種模式）才會停止出現，並補上 gitignore pattern。
  注意先確認這些 log 沒有被任何 SOP 當成除錯依據需要跨機器共享。

- [ ] **[maintenance][Claude] P6 Bucket 維度收斂（計畫標可無限期延後）** <opus>
  Notes:
  skill-registry-migration-plan.md 的 P6。計畫原文自己標「可無限期延後」，30 個 skill 目前扁平放置沒有實際痛點。
  記錄在此只為完整性，不代表需要現在做。

- [ ] **[maintenance][Claude] P7-B execute 系列重新定位（需先討論）** <opus>
  Notes:
  execute-division、execute-item、execute-item-design、execute-item-verify、ECC、hooks、Plan Admission 目前互相搶責任。
  計畫原文明文：「這部分需要重新討論後才執行，不要自行展開。」
  討論題目：哪些是 capability、哪些是 workflow、哪些其實是 Contract、哪些只是 wiki knowledge。

- [x] **[maintenance][Claude] memory 資料夾規劃退場，跨機參考價值低**（2026-08-27 完成）
  Notes:
  執行結果：memory 資料夾已刪除。內容保存兩處——知識面 llm-wiki/inbox/session-20260827-2058-memory-full-archive.md（55 份逐字，含 MEMORY.md 索引），原始檔 archive/memory/memory-20260827.zip（100 份，SHA256 驗證 100/100 相同）。
  刪除前比對：52 份母本對照 llm-wiki/sources，46 份逐字相同、5 份僅差交互參照路徑、1 份 wiki 完全沒有；另發現 2 份根目錄孤兒與 MEMORY.md 索引未曾 ingest，這 4 項已補進 inbox。
  相依項已收尾：asset.ps1 v1.3.0 移除 memory-* 四個 action、DELEGATION-INDEX 移除四列 verb、claude-backup SKILL 改為退場註記、settings.json 移除 memory-index-size hook 與 3 條 stale allow rule、junction 已移除、hook 與 7 支測試移入 work-script/_retired/memory-retirement-2026-08-27/。
  未處理（使用者 2026-08-27 決定另議）：26 份 feedback/workflow 行為規範的強制力替代機制，另開項目追蹤。
- [ ] **[maintenance][Claude] NAS git hook 規劃退場，不做備份** <sonnet>
  Notes:
  使用者 2026-08-27 表態：`<NAS-WORK-SHARE>\claude-workflow-backup.git\hooks\update` 不需要備份進 git，之後會要求移除。此項先記錄方向，實際執行等使用者指示。
  現況：這支 hook 只存在 NAS 端，不在 git 裡。本 session 曾兩次修改它（補 core.quotepath=false 解決中文檔名誤判、把 project 加進 root 白名單）。
  移除後會失去的東西（決策時要知道代價）：
  - CONTRACT.md 的 I-1 強制層——規則 1（Contract 必須先於 Evidence）與規則 5（Evidence 存在後改 Contract 需 contract-amend 前綴）目前是靠這支 hook 在 push 時擋下，移除後整套 Contract 只剩文件約束、無技術強制
  - TAXONOMY 的 root 目錄檢查——本 session 它實際擋下兩次：commands 未宣告、中文檔名誤判。移除後新增未宣告的 root 目錄不會有任何阻力
  移除前要決定的事：I-1 與 TAXONOMY 的檢查要不要換個位置實作（例如本機 pre-push hook、或併進 workflow-backup-git.ps1 的 push 前檢查），還是接受降級為純文件約束。
  相關：CONTRACT.md 的 Enforcement 段、CONTRACT.rules.json、TAXONOMY.rules.json 都描述了這些規則，hook 移除後那些描述會與實況不符，要同步更正。

- [ ] **[maintenance][Claude] llm-wiki lint 固化成腳本** <sonnet>
  Notes:
  2026-08-27 這輪跑了兩次 lint，兩次都是臨時寫的 inline PowerShell，跑完就沒了。下次還要再重寫一遍。
  TODO 既有項目「llm-wiki ingest SOP 加強制 lint 語氣」只處理語氣，但沒有腳本的話，語氣再強每次都還是要重寫，實際上不會被執行。
  要涵蓋 llm-wiki CLAUDE.md 定義的六項檢查：孤兒頁、死索引項、斷交叉引用、無來源引用的 claim 段落、矛盾標記、過期 stub。
  已知要處理的細節：交叉引用掃描要排除 code span，否則 wiki-save-skill 說明語法用的那個雙括號範例會被誤報成斷引用（本輪實際踩到）。
  落點建議 llm-wiki 底下的 scripts 資料夾，走 meta-crystallize-workflow 方法論。

- [ ] **[maintenance][Claude] repo 自身的 git index.lock 逾時殘留無自動復原** <sonnet>
  Notes:
  2026-08-27 本輪兩次因指令逾時被砍，留下 workflow-backup 的 .git 目錄下 index.lock，導致後續 add 與 commit 全部失敗，每次都要手動確認沒有 git 行程在跑、再清掉。
  TODO 既有那項「workflow-backup-git.ps1 NAS index.lock 卡死無自動復原」處理的是 NAS worktree 那一份，**不含 repo 自己這一份**，兩者是不同路徑。
  建議比照既有 push-owner 鎖的 TTL 過期判斷邏輯：偵測到 lock 存在且 mtime 超過安全門檻（例如 5 到 10 分鐘）就自動清除後重試一次，仍失敗才報錯。
  安全前提：清除前必須先確認沒有 git 行程存在，且查詢時要排除自身 PID（見 feedback-ciminstance-self-match-filter）。

- [x] **[maintenance][Claude] project 的 repeatable 分類目前沒有成員**（已完成 2026-10-15：commit 2a24af6、88a313b、ad1364e；project 分類已於 2026-09-08 重整為 one-shot／repeatable 兩桶且 repeatable 已有成員；下列 Notes 為 2026-08 撰寫時的歷史描述） <haiku>
  Notes:
  2026-08-27 建立 project 三分類後，12 份內容全部落在 longterm（9）與 onetime（3），repeatable 是空的。
  當初的定義是「同一套動作會反覆跑，記的是做法與狀態」。這 12 份沒有一份符合，我沒有硬塞。
  要確認的是：這個分類是否真的需要存在，還是三分法其實兩格就夠。若要保留，可以想想有哪些既有內容其實屬於它（例如反覆執行的維護流程、定期盤點作業），或它本來就是為未來預留。

- [ ] **[maintenance][Claude] 行為規範失去自動載入強制力，需決定替代機制** <opus>
  Notes:
  memory 資料夾 2026-08-27 退場後，原本 26 份 feedback/workflow 類行為規範（每次對話自動注入 context）改為只存在於 llm-wiki，而 wiki 是「要主動查」的庫，等於失去強制力。
  使用者當下決定本次不處理、之後另議。候選方向：併進 settings/CLAUDE.md（保持自動載入，代價是 CLAUDE.md 變長）、改寫成自動載入的 skill 或 hook（工作量最大）、或接受降級。
  完整清單見 llm-wiki/inbox/session-20260827-2058-memory-full-archive.md 的 common/ 與 home/ 段落。

- [ ] **[maintenance][Claude] SKILL 內殘留 memory 前置步驟，載入後無法照做** <sonnet>
  Notes:
  2026-08-27 memory 退場當下實測：todo-management SKILL 的「Sync Target Setup」要求先讀 MEMORY reference_todo_sync_target.md 才能操作，該檔已隨 memory 刪除，SKILL 的前置步驟直接斷掉（本次靠 session context 裡殘留的 MEMORY.md 索引才知道是 local-folder 指向 workflow-backup/TODO.md）。
  要做的事：盤點所有 SKILL 裡「先讀 MEMORY xxx」型的前置步驟，改成直接寫入 SKILL 或指向 knowledge asset。todo-management 是已確認的一個，其他未盤點。

- [ ] **[maintenance][Claude] asset.ps1 的 asset 存放路徑解析早已失效** <sonnet>
  Notes:
  2026-08-27 順手發現（既有問題，非 memory 退場造成）：asset.ps1 的 Get-MemoryDir / Read-MemoryForSlug / Resolve-StoragePath 靠讀 reference_asset_storage_path_*.md 來解析 chatgpt-ask / gemini-ask / geminiweb-ask 的後端 script 路徑，但這類檔案在 memory 資料夾 100 份裡一份都沒有，機器上其他地方也搜不到。
  現象：asset.ps1 -Action describe 回傳的 domain_defaults 是空的 {}（Get-DomainDefaults 用 try/catch 吞掉錯誤，所以不會報錯，只會在沒帶 -Slug 時丟「No default slug for domain」）。
  要做的事：確認這三個 ask 動作現在是否真的還能不帶 -Slug 使用；若不能，決定是把路徑解析改成 knowledge asset、直接寫死，還是移除這段死碼。

- [ ] **[maintenance][Claude] permission-lifecycle audit — allow rule 數量超出 watermark** <sonnet>
  Notes:
  2026-08-27 SessionStart hook Signal B 觸發：allow rule 總數 424、watermark 115、delta 309（threshold 30）。
  處理方式：載入 permission-lifecycle SKILL Section C，跑 audit flow，跑完更新 watermark.json。
  待確認的落差：本 session 實測 settings.json permissions.allow 是 112 條、settings/global-permissions-allowlist.json 是 103 條，與 hook 回報的 424 不一致，audit 時要先釐清 hook 的計數口徑（可能跨多個 settings 來源或含 deny/ask）。
  hook 協定要求：新增本項後刪除 <USER-HOME>\.claude\hooks\permission-lifecycle\pending-audit.json，下次 SessionStart 才會在仍超標時重新標記。

- [ ] **[maintenance][Claude] todo-management SKILL 解析鏈斷裂** <sonnet>
  Notes:
  2026-08-30 發現：SKILL 規定 sync target 與 asset script 路徑一律從 MEMORY 解析、明令不可硬編，但這條鏈上每一環都不存在。
  - memory 目錄 <USER-HOME>\.claude\projects\C--ClaudeCode\memory\ 是空的（2026-08-28 由另一 session 連同 MEMORY.md 一起刪除）
  - reference_todo_sync_target.md 與 reference_asset_storage_path_asset_script 兩份 MEMORY 都不存在
  - SKILL 的 KNOWLEDGE INDEX 指名的現役工具 script-steward 全機搜尋不到
  - skills\todo-management\script\todo-manager.ps1 存在（v4.0.0，2026-08-03 重寫），但 SKILL 自己的 KNOWLEDGE 已標為 retired
  後果：SKILL 的 remote-git 路徑目前不可執行。2026-08-30 這次改 TODO.md 是經使用者當場裁示，改走 local-folder 直寫 <LEGACY-BACKUP-REPO>\TODO.md ＋ workflow-backup-git.ps1 commit。
  待決（三選一，需使用者決定）：補回 MEMORY 兩份 reference；或建 script-steward 讓 SKILL 回到可執行；或直接改寫 SKILL 成「TODO.md 就在 workflow-backup repo 內，走 workflow-backup-git.ps1」，移除 MEMORY 解析與 SSH backend 那整套。
  相關：llm-wiki\inbox\session-20260830-1040-git-asset-audit.md 記錄了同日的固化 script 稽核。

- [x] **[maintenance][Claude] 修正 TODO.md 兩處指向已刪檔案的路徑** <sonnet>
  Notes:
  原文：因為 TODO.md 依規定要走 todo-management skill 不能直接改，我沒動——說一聲我就順手改掉（純路徑字串，不動項目內容）。
  決議（2026-08-30 使用者裁示）：直接移除路徑字串，改寫成不帶路徑的描述。已執行。
  結果：兩處描述（[遊戲點擊] VM 評估、[遊戲點擊] Semaphore 卡死）的路徑片段已移除，改為不帶路徑的敘述。TODO.md 內已無指向 ef5e6c6 之前舊單一 .md 的路徑；前後對照見 `git log -p TODO.md`。

- [ ] **[maintenance][Claude] permission-lifecycle audit -- delta 312 new rules (total: 424)** <sonnet>
  Notes:
  Signal B: allow rule count grew past watermark.
  Current: 424 | Watermark: 112 | Delta: 312 (threshold: 30)
  Load permission-lifecycle SKILL Section C -> run audit flow -> update watermark.json.

## [家用]

- [ ] **[家用][Claude] 評估通勤天氣 App 的開發流程是否值得比照固化 script 模式改善（家用機）**：參考現有 SKILL/memory/git 這幾支固化 script（`todo-manager.ps1`／`memory-manager.ps1`／`workflow-backup-git.ps1`／`work-sync.ps1`／`skill-manager.ps1`，方法論見 `meta-crystallize-workflow`）的運作模式，回頭檢視通勤天氣 App（`<WORK-SCRIPT>\CommuteWeatherApp\app.ps1`）的開發流程，發現兩個可以比照改善的地方：

  **1. 開發/除錯的測試循環是固化候選**：這次開發過程中，同一套動作序列重複跑了非常多次——語法檢查 app.ps1 → 關掉舊的執行中視窗 → 清空 error.log → 透過桌面捷徑重新啟動 → 等幾秒 → 查行程清單確認視窗有沒有開起來 → 看 error.log 確認執行到哪一步。用 `meta-crystallize-workflow` 的四個判斷問句檢視：「每次動作完全一樣」「跟情境無關」都成立，是固化候選（判斷層留給 Claude 的是「這次改了什麼、要驗證什麼」，不是這個測試序列本身）。可以做一支 `commute-weather-dev.ps1`，比照其他固化 script 的 Action 設計，例如：
     - `check-syntax`：parser 語法檢查 app.ps1，錯誤直接印出來（比照陷阱 3 halt 原則）
     - `restart`：關舊視窗 + 清 log + 用捷徑重啟 + 等待 + 回報視窗有沒有開起來 + 印 error.log 內容
     - `fetch-test-data -Date <日期>`：抓指定日期的北投/士林/蘆洲/三重/板橋 CWA 資料存到固定暫存位置，取代每次重寫 curl/WebClient 樣板碼

  **2. 權限摩擦可能也適用「bare Bash/PowerShell 專案層級 allow」前例**：這次開發過程中陸續加了好幾條窄範圍 wildcard 規則（`Bash(*CommuteWeatherApp*)`、`PowerShell(*parse_cwa.ps1*)`、`Bash(*work-script*)` 等），跟 `stock-query` 那邊踩過的「窄 pattern 一直加、一直漏」是同一種摩擦模式，`stock-query` 後來改用專案層級 bare `"Bash"`/`"PowerShell"` allow 解決。可以評估要不要對 `<CLAUDECODE-ROOT>` 專案也採用同樣的前例，減少之後迭代這支 app 時的權限彈窗。

  尚未實作，也還沒跟使用者確認要不要做、做到什麼程度——下一步：跟使用者提方案討論是否要建這支 script、範圍多大。

- [ ] **[家用][Claude] 通勤天氣 App 延伸到手機/平板（Android APK 或 Home Assistant 整合）（家用機）**：使用者對現有的通勤天氣 App（桌面 PowerShell/WPF，`<WORK-SCRIPT>\CommuteWeatherApp\`，詳見 memory `project_commute_weather_app.md`）介面很滿意，想延伸成手機/平板都能看到，尚未決定方向、也還沒開始動工。目前想到兩條路：
  1. 做成 Android APK，裝在 Android 平板上用
  2. 整合進使用者既有的 Home Assistant，做成一張卡片/儀表板——這樣 Android 平板跟 iPhone 都能透過 Home Assistant App 看到，不用另外裝 APK
  兩個方向可能都要重寫資料抓取/呈現層（目前的 WPF GUI 綁在 Windows 桌面，沒辦法直接搬）。下一步：跟使用者確認想先做哪個方向，或是否兩個都要。

- [ ] **[家用][Claude] NAS SMB 對外網路曝露（家用機負責）**：目前 NAS 的 SMB 服務有對外網路開放（port forward），會被嘗試連線。需要評估風險並收斂（例如關閉對外 port forward、改用 VPN 存取、或限制來源 IP），待處理。NAS 實體在家用機這邊，使用者已明確指出這點。

- [ ] **[家用][Claude] iPad 2 相容型極簡 Todo List 系統（FastAPI+SQLite+Docker，Synology NAS 部署）**：使用者提供完整規格書，目標打造私有部署、類似 Google Tasks 操作體驗的 Web Todo List，主終端是 iPad 2（iOS 9.3.5 Safari），前端須嚴格限定 ES5（禁用 fetch/let/const/箭頭函式/CSS Grid）。
  完整規格書：workflow-backup/plans/ipad2-todo-app-spec.md
  四階段：(1) FastAPI+SQLite REST API，PATCH 標記完成時若為重複任務要自動算下次 due_date 並建立新任務 (2) iPad 2/iOS 9 相容前端（原生 ES5 JS + XMLHttpRequest，Google Tasks 風格 UI）(3) Dockerfile + docker-compose 部署到 Synology NAS (4) README 附外部 AI Agent 直接呼叫 API / 讀寫 SQLite 的說明
  尚未開始，待後續排程實作

- [ ] **[家用][提醒] 升級電視音響（已購入，待安裝確認）** <sonnet>
  Notes:
  電視（Sony BRAVIA 50吋 Y-50S20M2）與音響皆已確定購入。2026-09-22 使用者回報最終購入 **Sony HT-S40R**（5.1實體環繞聲霸），跳過中途討論的 Bar 6/EDIFIER M90/KINYO+AVR/卡拉OK擴大機等路線，回頭選擇最初首選。
  待確認（尚未回報）：後環繞喇叭是否已布線安裝完成、電視 HDMI ARC 連動是否正常。已知耐用度風險：重低音約1年後常見無線斷線（Walmart評論），保固僅1年，安裝後可留意。
  KINYO 20年被動5.1喇叭路線現況不明——本次購入是否已取代這個需求，或仍要日後並行處理，待使用者說明。
  完整決策過程與比較文件：`project/repeatable/home-assistant/audio-system/agent/PROJECT.md`

## [待處理]

- [ ] **[待處理][提醒] TAIPEI提袋背帶斷裂需重做**
  原文：
  TAIPEI 的提袋帶子斷掉了，要重新做

- [ ] **[待處理][提醒] 抓星際效應和極限返航**
  原文：
  抓星際效應和極限返航

## [長期任務]

- [ ] **[長期任務][Claude] 收集 token 節省方法**（sonnet）
  用途：每次 /close 掃到有 token-saving opportunity 但未達 consolidation threshold（次數太少、還沒重演）時，把觀察 append 到這條下面。累積到同一模式反覆出現時，再決定 consolidate 成 script/SKILL 或 memoize 成 memory。
  收集規則：
  - 一次觀察一個 bullet，帶日期 `- YYYY-MM-DD：<觀察>`
  - 描述「什麼工作被重複做了幾次、如果 consolidate 成什麼形式可省什麼」，不描述解法細節
  - 同模式重複出現時，在原 bullet 後追加日期，不新增 bullet
  觀察：
  - 2026-08-13：從 NAS `<NAS-SMB>\download\ClaudeConfig\latest\...` 拉 skill/command payload 覆寫本機一次完整實例（3 個 asset 平行拉）。若未來高頻重演可 consolidate 成 pull-from-claudeconfig-nas script。

- [ ] **[長期任務][Claude] KNOWLEDGE.md 廢除改用 WIKI 替代** <opus>
  決策（2026-08-27 使用者指示）：之後各資產的 KNOWLEDGE.md 要刪除，改由 llm-wiki 承接。
  待釐清（動手前要先問使用者）：
  - 遷移範圍：只有 work-script/ 底下的資產，還是連 skills/ 的 KNOWLEDGE.md 一起
  - 對照關係：一個 KNOWLEDGE.md 對一個 wiki 頁，還是依主題拆頁
  - SKILL.md 的 `## KNOWLEDGE INDEX` 段落改成指向 wiki，或整段移除
  - asset-set SKILL 的四檔規範（README/USER-PROMPT/SKILL/KNOWLEDGE）要同步改寫
  影響面：asset-set、meta-skill-writing-guide、各資產 SKILL.md 的 Completion 第 5 步（「append 到 KNOWLEDGE.md」）都要改。

## [娛樂]

- [x] **[娛樂][Claude] Spotify 歌單分類接續（限流中斷）**（2026-09-26）
  Notes:
  文青／OldStyle／Acoustic 依語言分到 Mandarin/TWN/Eng/Jpn 再刪這三個來源（使用者已核准分類方案）。
  2026-09-25 被 Spotify 限流（/playlists/* 約 23 小時，約 2026-09-26 06:00 解封），中斷時狀態：
  - 已完成：Mandarin +29、TWN +1
  - 未完成：Eng +10、Jpn +2、O2/O3 驗證、刪除 3 個來源歌單（來源歌都還在）
  使用者：「我之後再指示」→ 等使用者說繼續才做，不要自動執行。
  接續步驟：<LEGACY-BACKUP-REPO>\project\repeatable\entertainment\spotify\runtime\RESUME.md「進行中」段
  Plan：<LEGACY-BACKUP-REPO>\plans\spotify-distribute-wenqing-oldstyle-acoustic\spotify-distribute-wenqing-oldstyle-acoustic.md
