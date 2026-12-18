# pokecard-timeout-inflation-revert（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-timeout-inflation-revert`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

> 2026-09-17 兩輪 QA 計畫審核（round1 CHANGES REQUIRED D1-D15、round2 CHANGES REQUIRED A1-A8）已核對出以下事實，本段落記錄修正後的正確版本；`## Contract` 區塊只保留已核實的敘述。

使用者裁示（2026-09-17）：「先把過多的 timeout 精簡，依照我們的新方向處理問題」——承接同一天稍早使用者對 PokeCard 一系列 Contract 的批評（「加了一大堆 TIMEOUT，那只是讓程式不要卡住，對於實際運作的精準度完全沒有幫助」），已記錄為 `sikulix-maintain-method` 方法論 3（優先修圖片點擊精準度，不預設用延長 timeout 當修法）與方法論 4（預期會出現的確認用 `pic_click(method="find")`，失敗自動截圖）。

`git diff -- Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py`（在 `<DROPBOX-ROOT>\Game` 執行，HEAD=`53290f0`）核對出的**完整**未 commit 異動，分兩類：

**A. 本 Contract 處理範圍——8 個 timeout 常數裡的 4 個無佐證異動**

全檔實際共 **8 個** timeout 常數（先前草稿漏算 `ENTER_TIMEOUT`）：

| 常數 | HEAD 值 | 工作區值 | 差 | 有無佐證 |
|---|---|---|---|---|
| `ENTER_TIMEOUT` | `10*60`=600 | 同左 | 0 | — |
| `SECONDARY_TIMEOUT` | `14*60`=840 | `24*60`=1440 | **+600** | 無 |
| `FRIEND_CLICK_TIMEOUT` | `13*60`=780 | `23*60`=1380 | **+600** | 無（註解仍寫「13分鐘」，跟數值不符） |
| `BackTitle()` escalation（工作區已抽成 `BACKTITLE_TIMEOUT`） | 行內 `15*60`=900 | `25*60`=1500 | **+600** | 無 |
| `BATTLE_RESULT_TIMEOUT`（工作區新抽出） | 行內 `20*60`=1200 | `20*60`=1200 | 0 | N/A（純提取） |
| `BATTLE_FORCE_TIMEOUT`（工作區新抽出） | 行內 `30*60`=1800 | `30*60`=1800 | 0 | N/A（純提取） |
| `Battle_Return_TIMEOUT`（工作區新抽出） | 行內 `15*60`=900 | `15*60`=900 | 0 | N/A（純提取） |
| `HOME_TIMEOUT` | `20*60`=1200 | `30*60`=1800 | **+600** | 無 |

4 項（`SECONDARY_TIMEOUT`／`FRIEND_CLICK_TIMEOUT`／`BackTitle` escalation／`HOME_TIMEOUT`）**全部剛好 +600 秒**，無對應 Contract／commit／註解說明理由。**這 4 項該被還原的理由只有一件事：缺乏佐證**——不是「違反方法論3」（方法論3 修法設計原則 #5 明文：「既有已經調高的 timeout、新增的重試機制不需要現在就回頭撤銷……只是未來新的 Contract 不應該再把調高常數當第一直覺」，方法論3 是前瞻性規則，不回溯撤銷任何已通過審核的既有修復）。3 項（`BATTLE_RESULT_TIMEOUT`／`BATTLE_FORCE_TIMEOUT`／`Battle_Return_TIMEOUT`）只是把行內數字抽成具名常數、數值沒變，屬於良性重構，保留不動。

**數字出處更正**（首輪審核抓到的事實錯誤）：
- `SECONDARY_TIMEOUT=840` 出自 `plans/pokecard-friendclick-cross-account-starvation-root-fix`（commit `84489fd`）——但該 Contract 本身**尚未結案**：`git log`顯示只走了 2 輪「CHANGES REQUIRED」修正（`3fafe60`／`1e243a1`）才核准草稿進入 O1 執行，不是「5輪」；且該 Contract 自己的 O2 `independent_review` 欄位至今仍是待填 placeholder、O3 完全沒有 Evidence——引用它作為「已充分驗證的數字」時，需誠實揭露這個前情。
- `FRIEND_CLICK_TIMEOUT=780` **不是**出自上述 Contract（該份 F7 明確寫「`FRIEND_CLICK_TIMEOUT`維持780秒不動」），真正出處是 `plans/pokecard-friendclick-queue-drain-timeout`，commit `328f0db`（2026-09-11）。
- `BackTitle()`escalation 的 900 秒**從一開始就是寫死的值**（非任何 Contract「校準」出來的產物），只是後續多份 Contract（`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`）拿它當固定參照點去抓安全邊際。

**B. 明確排除在本 Contract 範圍外的其餘既有 WIP**（同一份 `git diff` 逐 hunk 核對，非本次處理）：
1. `pool_target`/`pool_team_check`/`pool_team_select`/`self_pvp_win` 樣板圖與旗標調整
2. `BackTitle()` 廣告點擊順序調整（332-336行附近）+ 新增彈窗判斷分支（`1789178531343.png`）
3. `PersonalEnterLimit()` 的 `Enter_battie_limit` 步驟新增 `region.exists("1789386974332.png", 90)`、`WheelToTarget_level` 步驟樣板圖座標更新（`1789386974332.png`，check/action 兩個 lambda 的 `targetOffset` 不一致：`(-94,-1)` vs `(-96,-2)`，這個不一致本身也不在本次處理範圍，僅記錄供使用者知悉）
4. `daily_reward()` 新增條件分支跳過4個分頁點擊
5. `main()` 收尾 dispatch 邏輯調整 + 新增 `utility.RebootRemote()` workaround

以上 5 點連同其 `git diff` 完整 hunk 內容已核對過**不含**任何 timeout 常數異動，跟本 Contract 的 O1/O2 無交集，執行時原樣保留不動。

**C. 已經是本次任務自己上一輪對話產生、尚未 commit 的變更**：`PersonalEnterSelfPVP()` 的 `Enter_PVP` FLOW 步驟已改成 `common.pic_click("pvp_private_pvp_btn.png", sec=90, method="find")`（取代裸 `region.exists(..., 90)`）——這是方法論4建立時當場套用的，尚未 commit。本 Contract 的 O2 會把這個既有待 commit 的異動，跟 O1 item(6) 新找到的其他候選點，一併納入同一批「method="find"重構」commit。

**D. `region.exists(img, N>0)` 候選點總量核對**（用於 O1 item6 的可稽核總數，**round2 A1 更正**：先前草稿誤把 `PersonalEnterLimit()` 的偵測邏輯鏡射到 `PersonalEnterPool()`，經用 `git show HEAD:...` 逐函式邊界重新枚舉後更正）：僅核對 **HEAD 已存在**的呼叫（工作區獨有、只存在於未 commit WIP 裡的呼叫點，例如上面B-3提到的那一行，明確排除在外，因為 O2 的 git-isolation 手法以 HEAD 為 base，套不到只存在工作區的行）。`Enter_battle()`（HEAD 449-465行）/`PersonalEnterPool()`（543-582行）/`PersonalEnterLimit()`（583-635行）/`PersonalEnterRandom()`（636-671行）/`PersonalEnterSelfPVP()`（690行起）五個函式內，`N>0` 的裸 `region.exists()` 呼叫，HEAD 版本共 **6** 個：
1. `Enter_battle()`：`region.exists("pvp_s1_ready_wanfa.png", 10)`
2. `Enter_battle()`：`region.exists("pvp_others_battle_btn.png", 14)`
3. `PersonalEnterSelfPVP()`「Enter_PVP」：`region.exists("pvp_private_pvp_btn.png", 90)`（已是上面C，本次一併commit）
4. `PersonalEnterSelfPVP()`：`region.exists("pvp_use_password_btn.png", 90)`
5. `PersonalEnterSelfPVP()`：`region.exists("pvp_private_room_header.png", 90)`
6. `PersonalEnterLimit()`：`region.exists("1778140915508.png", 15)`（CRD-gone 錯誤偵測用途）
（`PersonalEnterPool()` 內對應同一張圖 `1778140915508.png` 的呼叫實際是 `common.pic_click("1778140915508.png", region=region, delay=14)`——**是 `pic_click`，不是 `region.exists`**，不計入本組總量；`PersonalEnterRandom()` 內查無任何 `region.exists` 呼叫，貢獻 0。）

---

## Contract

objective: 將 `PokeCard.py`（`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`）工作區裡缺乏 Contract／commit／註解佐證的 4 項 timeout 常數 +600 秒異動（`SECONDARY_TIMEOUT`／`FRIEND_CLICK_TIMEOUT`／`BackTitle()` escalation／`HOME_TIMEOUT`）還原為最後一次有 Contract 佐證的數值，修正對應已過期的程式碼註解；並依方法論4，把 O1 item6 實際枚舉並判定屬於「預期會出現」類型的裸 `region.exists(img, N>0)` 呼叫改用 `common.pic_click(img, sec=N, method="find")`，讓下次真實執行對這些檢查點的失敗留下自動截圖，取代繼續猜測合理的 timeout 數字。**本 Contract 明確不做**：真正的圖片精準度排查（裁切/閾值/座標比對真實畫面）——這需要即時連線畫面才能進行，目前 process 未執行、MuMu 未在跑，無法取得；本次的 `method="find"` 轉換只是「先把診斷工具準備好」，等下次真實執行產生新截圖後，精準度排查才是後續 Contract 的工作，不在本次範圍內宣稱完成。本 Contract 也**不**處理 Background B 段列出的其餘既有 WIP。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論3：精準度優先，前瞻性規則不回溯撤銷已審核修復；方法論4：`pic_click(method="find"/"wait")`取代裸`region.exists()`）、`project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則2禁止`git add -A`、規則9程式碼註解紀律）、`plans/pokecard-friendclick-cross-account-starvation-root-fix/`（`SECONDARY_TIMEOUT=840`出處，該Contract本身O2/O3尚未結案）、`plans/pokecard-friendclick-queue-drain-timeout/`（`FRIEND_CLICK_TIMEOUT=780`真正出處，commit`328f0db`）

targets:
  - project/repeatable/game-automation/pokecard/**
  - project/repeatable/game-automation/sikulix-maintain-method/**
  - plans/pokecard-timeout-inflation-revert/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照既有先例）。

outcomes:
  - id: O1
    kind: audit
    statement: 核對工作區 8 個 timeout 常數與 HEAD（`53290f0`）已 commit 值的差異、每項差異有無 Contract／commit／註解佐證；核對 4 項無佐證異動旁的程式碼註解是否已過期；核對還原後既有安全邊際不等式是否仍成立；用 `git show HEAD:...` 重新逐函式邊界枚舉 `region.exists(img, N>0)` 呼叫點（不得只抄 Background D 的既有清單），逐一判定屬於「預期會出現」或「不確定會不會出現」（依方法論4判準）。
    scope: >
      本 outcome 分兩組稽核，各自總量明確：
      **第一組：8 個 timeout 常數**（1）用 `git diff` 逐一列出 8 個常數的 HEAD 值／工作區值／差值（Background 表格已列出，此處需重新獨立跑一次核對，不可只抄 Background）；（2）對差值不為 0 的 4 項，grep `plans/` 目錄與程式碼註解，確認有無佐證，查無需明確記錄「無佐證」；（3）核對這 4 項旁邊的中文註解（`SECONDARY_TIMEOUT`旁 117-122行、`FRIEND_CLICK_TIMEOUT`旁 124-125行）目前是否與工作區數值相符，並分別記錄「若依本 Contract 還原後，這些註解是否需要同步修正」（例如 `BackTitle()` 內部escalation現在已抽成`BACKTITLE_TIMEOUT`具名常數，註解裡「內部15\*60」這個寫死數字的表述方式即使數值還原後仍為真、也應該一併改成引用常數名稱，避免下次常數改了但註解沒改的同款問題重演）；（4）核對還原後（即比照 HEAD 值）`SECONDARY_TIMEOUT`（840）與`BACKTITLE_TIMEOUT`（900）、`FRIEND_CLICK_TIMEOUT`（780）與`BACKTITLE_TIMEOUT`（900）兩組安全邊際是否符合`pokecard-friendclick-queue-drain-timeout`/`pokecard-friendclick-cross-account-starvation-root-fix`兩份Contract原本設計要求的不等式（前者嚴格小於後者），並列出邊際秒數；（5）核對`HOME_TIMEOUT`（還原後1200）與`BackTitle()`escalation（還原後900）之間是否存在類似的既有設計關係（`PokeCard.py` `HOME_TIMEOUT`旁註解所引之F7、原始commit`fdfcc59`的設計意圖是否隱含這個順序）。
      **第二組：`region.exists(img, N>0)` 候選點**（6）**不得直接沿用 Background D 的既有清單**，必須用 `git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'`（在 `<DROPBOX-ROOT>\Game` 執行）取乾淨版本，對 `Enter_battle()`/`PersonalEnterPool()`/`PersonalEnterLimit()`/`PersonalEnterRandom()`/`PersonalEnterSelfPVP()` 五個函式逐一切出函式邊界（用下一個 `^def ` 作為終點），重新 grep 一次 `region.exists`、手動排除 `N=0` 與非本函式範圍內的命中，回報**實際枚舉出的總數**（若跟 Background D 目前列的數字不同，以本次重新枚舉為準，並在 Evidence 說明差異）。對枚舉出的每一個候選點，判定「預期會出現」或「不確定會不會出現」：判準是「這個檢查點依照設計，正常/健康的執行路徑走到這裡就應該要找到」（前者）vs「這個檢查點本質是偵測異常/錯誤狀態，正常運作時預期常態不出現」（後者），每項判定需附一句理由，**不得預先假設任何一個候選點的判定結果**（包括本 Background 段落裡提到的任何候選點）——本 item 是本次 audit 的核心工作，不是確認既有結論的形式檢查。
    verification: >
      第一組5項全部要有明確結果；item1需重新獨立核出跟Background表格一致（若不一致以本次重新核出的為準，需在Evidence說明差異原因）；item2對4項逐一明確回答有/無佐證；item3對2個常數的註解逐一回答是否過期、還原後是否仍需修正；item4/item5給出還原後的邊際秒數與是否符合設計的不等式；item6需先回報自己重新枚舉出的候選點總數（若與Background D不同需說明差異來源），再對每一個逐一給出「method=find候選」或「維持region.exists」的判定+理由，判定為「維持」的每一筆都要在Evidence標註`disposition: accept`（不修，但已審查過的既有finding，符合doctrine #4）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      依 O1 結論，用**兩個獨立的 git commit**（不合併成一個）依序完成：
      **Commit 1（純還原）**：把 `SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`/`BACKTITLE_TIMEOUT`/`HOME_TIMEOUT` 改回 HEAD 已 commit 值（`14*60`/`13*60`/`15*60`/`20*60`），同步修正 O1 item3 判定需要更新的過期註解；`BATTLE_RESULT_TIMEOUT`/`BATTLE_FORCE_TIMEOUT`/`Battle_Return_TIMEOUT` 三個純提取的具名常數不動。**此 commit 不得包含任何 `method="find"` 相關修改**，確保 O3 拿這個 commit 對照 `53290f0` 時，行為差異只可能來自數值還原本身。
      **Commit 2（method="find"重構）**：依 O1 item6 實際枚舉並判定為「method=find候選」的呼叫點，改用 `common.pic_click(img, sec=N, method="find")`，`N` 數值維持不變，只換呼叫方式；判定「維持region.exists」的呼叫點不動。
      **兩個commit都必須先確保工作區的實際檔案**（`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`本身，folder mode下這就是下次真正會被執行的檔案）**內容跟本次修改一致**——Background C 提到的 Enter_PVP 那筆工作區已經是轉換後版本，不需要再編輯，只需確認內容跟即將隔離出的 commit 一致；其餘尚未套用的修改需先直接編輯工作區檔案。**再**用git-isolation手法把每個commit各自隔離出只含該次修改的版本進commit：**Commit 1 的乾淨 base 是 `git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'`（即 `53290f0`）；Commit 2 的乾淨 base 必須是 Commit 1 完成後的新 HEAD（`git show 'HEAD:./...'` 在 Commit 1 之後重新取一次），不得誤用 `53290f0` 當 Commit 2 的 base——否則 Commit 2 疊加 `method="find"` 修改時會連帶把 Commit 1 剛還原的 4 個常數蓋回膨脹值**。不得夾帶Background B段列出的既有WIP。commit、push到origin+nas；同步在`project/repeatable/game-automation/pokecard/agent/PROJECT.md`的「Contract修復索引」表格各補一筆（兩個commit各一列），並更新`runtime/RESUME.md`/`runtime/PROCESS_LOG.md`記錄本次還原決策與理由。經獨立subagent審核通過。
    verification: >
      兩個commit hash + push記錄（origin+nas均核對remote HEAD等於本地）；核對Commit 1的diff只含4個常數還原+對應註解修正、不含任何method="find"改動；核對Commit 2的diff只含O1 item6判定的呼叫點轉換、不含任何常數數值改動；核對兩個commit合計的diff都不含Background B段列出的既有WIP；核對工作區實際檔案內容跟兩個commit疊加後的內容一致（即folder mode下次執行會讀到已還原+已轉換的版本，不是只有git歷史記錄改了但工作區沒真的套用）；核對PROJECT.md索引表格與RESUME.md/PROCESS_LOG.md確實已更新。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      Commit 1部署後，PokeCard下一次真實排程執行，核對以下**具體、可判定**的項目（不使用「是否符合已知模式」這種模糊描述）：
      (a) 若這次執行期間某個handler觸發timeout退出，依其類型核對對應的常數與計時錨點：`daily_get`/`daily_reward`/`mail_receive`吃`SECONDARY_TIMEOUT`（還原後840秒，錨點為`acc["status_time"]`）；`friend_click`吃`FRIEND_CLICK_TIMEOUT`（還原後780秒，錨點為`acc["status_time"]`）；`home`吃`HOME_TIMEOUT`（還原後1200秒，**錨點為`acc["home_since"]`，不是`status_time`**——若這次執行期間曾觸發`RebootRemote()`，`home_since`會依`BackTitle()`既有設計（約333-336行註解）重設成重開機當下的時間，此時應以重設後的時點起算，不能用原始進入`home`狀態的時間戳去算）。逾時觸發時間戳與對應錨點時間戳的差，若落在對應常數值±30秒內，直接視為新code已載入的證據；**若明顯大於常數值**，需先核對是否符合`pokecard-friendclick-cross-account-starvation-root-fix`Evidence F1已確立的既有機制（`handle_*()`的逾時檢查只在呼叫之間執行、不會在單次長呼叫執行期間中斷，所以一次跨越期限的長呼叫——例如`friend_click()`的40-loop耗時可達600秒級——會讓實際偵測到逾時的時間點明顯晚於常數值本身，這是既有正確行為不是還原失敗）——符合這個機制的長延遲不算異常，需在Evidence引用F1並說明；只有完全對不上任何已知機制、且遠遠偏離所有候選解釋的情況才算異常記錄；若這次執行完全沒有任何handler觸發timeout，本項記為「未觸發，無法判定」；
      (b) 掃描這次執行的log，除了本次對話已知的既有錯誤/例外類型清單（`timeout -> STATUS_EXIT`／`RED LIGHT - FLOW failed`／`find_games TIMEOUT`／`RunCMD Fail`／`CapturePic Error`）之外，有沒有出現**新的、先前未見過的**錯誤或例外訊息類型——若有，記錄下來但不歸咎於本次還原（除非能具體說明因果關係），若無，明確記錄「無新增錯誤類型」。
      Commit 2部署後，若O1 item6判定為method=find候選、實際被轉換的檢查點在這次執行裡曾經失敗（log出現對應「Not Found」），核對`Ankulua\0AutoLog\Detail\`是否確實產生對應的新截圖檔案；若這次執行這些檢查點全部成功、一次都沒失敗，本項記為「未觸發，無法判定」，不算失敗也不算成功。
      明確聲明範圍邊界：本outcome不要求「不再發生任何timeout」，只要求「常數還原確實生效」與「沒有引入本次對話已知清單之外的新錯誤類型」；本outcome的Evidence**不得**宣稱藉此了結O1任何一項finding的disposition——O1的稽核範圍是常數帳目與呼叫點分類，不包含「真實執行行為基準」，本outcome是獨立驗證O2部署結果，不是回頭關閉O1的項目。
    verification: >
      下次真實排程執行的log，逐項核對(a)(b)兩點與截圖核對點；依賴下一次真實排程/手動觸發，尚未發生前本outcome維持RED，誠實記錄。

completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "第一組5/5項；第二組6/6個候選點（用git show HEAD重新枚舉，與Background D一致，無差異需和解）"
  enumeration: "<DROPBOX-ROOT>\\Game 這個git repo的git diff/git show輸出（HEAD=`53290f0`）；PokeCard.py工作區檔案；plans/目錄grep結果"
  findings:
    - id: F1
      location: "item1——PokeCard.py 116-136行（工作區異動前）"
      issue: >
        重新獨立執行`git diff -- Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py`，8個timeout常數核對結果與Background表格完全一致：`ENTER_TIMEOUT`(600，無差)、`SECONDARY_TIMEOUT`(840→1440，+600)、`FRIEND_CLICK_TIMEOUT`(780→1380，+600)、`BackTitle()`escalation(行內900→具名常數`BACKTITLE_TIMEOUT`=1500，+600)、`BATTLE_RESULT_TIMEOUT`(1200，純提取無異動)、`BATTLE_FORCE_TIMEOUT`(1800，純提取無異動)、`Battle_Return_TIMEOUT`(900，純提取無異動)、`HOME_TIMEOUT`(1200→1800，+600)。無差異需和解。
      disposition: N/A（audit-only確認）
    - id: F2
      location: "item2——plans/目錄+程式碼註解"
      issue: >
        `grep -rl "1440\|1380\|24 \* 60\|23 \* 60" plans/`僅命中本Contract自己的檔案與一份無關檔案（`game-wait-click-fail-reduction`，數字巧合不相關）。4項異動（`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`/`BackTitle`escalation/`HOME_TIMEOUT`）**均無任何Contract、commit、或程式碼註解佐證**。
      disposition: fix（還原，見O2）
    - id: F3
      location: "item3——PokeCard.py 117-127行（工作區異動前）註解"
      issue: >
        `SECONDARY_TIMEOUT`旁：緊鄰的行內註解「24分鐘」與異動後的值(24*60)一致（不衝突），但下方118-122行的區塊註解仍寫「840秒」「900秒escalation」「60秒邊際」，引用的是舊值，與行內註解形成內部矛盾。`FRIEND_CLICK_TIMEOUT`旁：緊鄰的行內註解「13分鐘」與異動後的值(23*60=23分鐘)**直接不符**。判定：兩處註解在異動後都已過期；還原數值後，`SECONDARY_TIMEOUT`的區塊註解會自動變回正確（840秒/900秒/60秒都對得上還原後的值），`FRIEND_CLICK_TIMEOUT`的行內註解「13分鐘」同樣會自動變回正確——**純數值還原即可修好兩處過期註解，不需要額外編輯註解文字**。另外決定：`BackTitle()`escalation現已抽成`BACKTITLE_TIMEOUT`具名常數，`SECONDARY_TIMEOUT`與`HOME_TIMEOUT`兩處註解裡「內部15*60」這個寫死數字的表述，即使數值上仍為真，也一併改成引用常數名稱「內部BACKTITLE_TIMEOUT」，避免下次常數改了但註解沒同步更新的同款問題重演。
      disposition: fix（數值還原自動修正部分過期註解；另外主動更新2處"15*60"引用為常數名稱，見O2）
    - id: F4
      location: "item4——SECONDARY_TIMEOUT/FRIEND_CLICK_TIMEOUT vs BACKTITLE_TIMEOUT"
      issue: >
        還原後：`SECONDARY_TIMEOUT`(840) vs `BACKTITLE_TIMEOUT`(900)，邊際60秒，符合`pokecard-friendclick-cross-account-starvation-root-fix`Contract設計的「嚴格小於」不等式與該Contract校準出的60秒邊際。`FRIEND_CLICK_TIMEOUT`(780) vs `BACKTITLE_TIMEOUT`(900)，邊際120秒，符合`pokecard-friendclick-queue-drain-timeout`Contract設計的既有120秒慣例。兩組不等式在還原後都成立。
      disposition: N/A（audit-only確認）
    - id: F5
      location: "item5——HOME_TIMEOUT vs BackTitle() escalation"
      issue: >
        還原後：`HOME_TIMEOUT`(1200) **大於** `BACKTITLE_TIMEOUT`(900)——這跟F4的兩組關係方向相反（`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`都要求嚴格小於）。核對`PokeCard.py` `HOME_TIMEOUT`旁註解所引之F7（commit`fdfcc59`原始設計意圖）：`HOME_TIMEOUT`是獨立於`BackTitle()`內部escalation的**外層保底**，用獨立欄位`acc["home_since"]`計時（刻意不沿用`status_time`，避免被`BackTitle()`內部重試打斷）——設計上就是要比`BackTitle()`自己的escalation門檻更晚觸發，讓`BackTitle()`自己的重開機恢復機制優先有機會生效，`HOME_TIMEOUT`才是最後一道防線。`HOME_TIMEOUT > BACKTITLE_TIMEOUT`是這個設計意圖底下**預期且正確**的關係，不是不等式錯誤。
      disposition: N/A（audit-only確認）
    - id: F6
      location: "item6——region.exists(img, N>0)候選點重新枚舉，5個函式"
      issue: >
        用`git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'`取乾淨版本，依`^def `切函式邊界逐一核對：`Enter_battle()`(449-465行)2個、`PersonalEnterPool()`(543-582行)0個、`PersonalEnterLimit()`(583-635行)1個、`PersonalEnterRandom()`(636-671行)0個、`PersonalEnterSelfPVP()`(690行起)3個，**合計6個**，與Background D記載一致，無差異需和解。逐一判定：
        1. `Enter_battle()`：`region.exists("pvp_s1_ready_wanfa.png", 10)`——點擊進入PVP tab動作後，確認畫面轉場到位的第一層標記，正常/健康路徑必定要找到 → **預期會出現**
        2. `Enter_battle()`：`region.exists("pvp_others_battle_btn.png", 14)`——同一次轉場確認的第二層標記 → **預期會出現**
        3. `PersonalEnterLimit()`：`region.exists("1778140915508.png", 15)`（搭配`not region.exists(...,0)`判斷「CRD gone」，觸發`STATUS_EXIT`）——這是偵測「畫面被強制中斷」的錯誤狀態，正常運作時CRD應該持續存在，這個標記正常不該出現 → **不確定會不會出現（錯誤偵測用途）**
        4. `PersonalEnterSelfPVP()`「Enter_PVP」：`region.exists("pvp_private_pvp_btn.png", 90)`——FLOW正常前進路徑的下一步到位確認 → **預期會出現**
        5. `PersonalEnterSelfPVP()`「Enter_private_pvp」：`region.exists("pvp_use_password_btn.png", 90)`——同上，FLOW下一步到位確認 → **預期會出現**
        6. `PersonalEnterSelfPVP()`「Enter_private_pvp_pwd」：`region.exists("pvp_private_room_header.png", 90)`——同上 → **預期會出現**
        結論：5個判定為method=find候選（#1/#2/#4/#5/#6），1個判定為維持`region.exists`（#3）。
      disposition: "#1/#2/#4/#5/#6 = fix（改用method=\"find\"，見O2）；#3 = accept（維持現狀，錯誤偵測用途不適用方法論4的『預期會出現』判準）"
- outcome: O2
  status: GREEN
  evidence: >
    game-automation repo（`<DROPBOX-ROOT>\Game`）三個commit（Commit 1/2為原始執行，Commit 3為post-execution QA抓到F7回歸後的修正），均已push origin（`git@github.com:<GITHUB-ACCOUNT>/game-automation.git`）+ nas（`<NAS-WORK-SHARE>/claude-game-automation.git`），三方（本地/origin/nas）HEAD核對一致（`572f0c96879f6223a47774b5fd485a30f91f723c`）。

    **Commit 1（純還原）**：`2a9dd06`。git-isolation手法：`git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'`（base=`53290f0`）取乾淨副本，先直接編輯工作區實際檔案套用4項常數還原+F3決定的2處註解常數名稱引用，再對照scratchpad乾淨副本套用同組編輯、`hash-object`+`update-index`建blob、commit。`git show --stat 2a9dd06`核對只有`PokeCard.py`一個檔案、9 insertions/3 deletions；`diff -u`核對疊加後的scratchpad版本與HEAD只有一個hunk（常數區塊117-139行）+一處`BackTitle()`函式內`timeout = 15*60`→`timeout = BACKTITLE_TIMEOUT`（因為引入這個新常數必須同步更新其唯一讀取點），無其他差異。**不含**任何method="find"改動，符合O3要拿這個commit單獨對照的要求。

    **Commit 2（method="find"重構）**：`1607709`，base為Commit 1後的新HEAD（`2a9dd06`，**不是**`53290f0`，已核對避開A4指出的回捲風險）。同樣先編輯工作區實際檔案，再疊加到scratchpad乾淨副本上、`hash-object`+`update-index`+commit。`git show --stat 1607709`核對只有`PokeCard.py`一個檔案、4 insertions/4 deletions；`diff -u`核對只有F6判定的5個候選點被轉換（`Enter_battle()`2處＋`PersonalEnterSelfPVP()`3處），`N`數值全部維持不變（10/14/90/90/90），**不含**任何常數數值改動。F6的#3（`PersonalEnterLimit()`）維持`region.exists`不動，未被誤觸碰。

    **工作區內容一致性核對**：兩個commit依序commit後，`git diff`顯示工作區剩餘差異只含Background B段列出的既有WIP（`pool_target`/`self_pvp_win`/`BackTitle()`廣告點擊順序/`PersonalEnterLimit()`的`1789386974332.png`與`WheelToTarget`座標/`daily_reward()`條件分頁/`main()`收尾與`RebootRemote()`workaround/`BATTLE_RESULT_TIMEOUT`等3個純提取常數），逐行核對均與Background B原始記錄相符，**沒有殘留任何本次Commit 1/2的內容未被committed**，也沒有意外夾帶其他人的WIP進commit。

    **Commit 3（F7回歸修正）**：`572f0c9`，base為Commit 2後的新HEAD（`1607709`）。修正Commit 2的5個`method="find"`呼叫全部遺漏原本`region.exists()`帶的`region=region`參數這個問題（見F7）——`git show --stat 572f0c9`核對只有`PokeCard.py`一個檔案、4 insertions/4 deletions，`diff -u`核對只補上`region=region`參數，`sec`/`method`皆未變動。三方HEAD核對一致為此commit。方法論4文件本身的範例（含使用者提供的原始範例）同樣遺漏這個參數，已同步更正並新增修法設計原則第5點。

    **PROJECT.md/RESUME.md/PROCESS_LOG.md更新**：`project/repeatable/game-automation/pokecard/agent/PROJECT.md`的Contract修復索引表格已補兩列（Commit 1/Commit 2各一列，Commit 3屬同一批method=find重構的修正、不另立新列）；`runtime/RESUME.md`/`runtime/PROCESS_LOG.md`同步更新（見下方本session記錄）。
  checked: "N/A（fix outcome，非audit）"
  findings:
    - id: F7
      location: "post-execution QA發現——PokeCard.py Enter_battle()/PersonalEnterSelfPVP()，Commit 2引入的5處method=\"find\"呼叫"
      issue: >
        **回歸（阻斷級，post-execution審核抓到）**：Commit 2的5處`method="find"`轉換全部遺漏原本`region.exists()`帶的`region=region`參數。`common.pic_click()`的`region`參數預設`None`，內部`reg = SCREEN if region is None else region`——遺漏後這5個檢查從「限定該帳號516×965子區域」變成「搜尋整個螢幕」。PokeCard兩帳號視窗同時在螢幕上（`find_games`預期找到2個），這會讓account1的檢查誤命中account2視窗裡的同一顆按鈕（反之亦然），造成FLOW誤判已推進、畫面實際沒轉場；且誤命中時`pic_click`走Found分支不會觸發`CapturePic`，恰好在最該留證據的情境下沒有截圖，直接牴觸本Contract的目的。根因追溯到`sikulix-maintain-method`方法論4的範例本身（含使用者提供的原始範例）就漏了這個參數，不只是這次執行的個案疏失。
      disposition: fix（見下方新增commit `572f0c9`；方法論4範例與修法設計原則已同步更正）
    - id: F8
      location: "post-execution QA發現——O1 F6 #3的判定理由精確度"
      issue: >
        F6 #3判定`PersonalEnterLimit()`的`region.exists("1778140915508.png", 15)`為「不確定會不會出現」，理由聚焦在同一個if判斷式裡**第二個**子句（`not region.exists("1778135768612.png", 0)`，N=0本不在本次scope內）的錯誤偵測用途，但`1778140915508.png`本身在`PersonalEnterPool()`（574行）是被當作正常導航目標直接點擊的按鈕，613行是在`Enter_personal()`成功之後才檢查，健康路徑上理應存在。判定結果（維持`region.exists`不轉換）本身保守、影響小（健康路徑上會被找到、不誤觸發截圖，只有真的異常時才會截圖，低雜訊高資訊），不修改判定結果，但記錄這個理由精確度落差供未來參考。
      disposition: accept（判定結果維持不變，理由記錄此落差）
- outcome: O3
  status: RED
  evidence: >
    尚未發生。Commit 1（`2a9dd06`）／Commit 2（`1607709`）／Commit 3（`572f0c9`，修正F7回歸）部署當下PokeCard process未在執行（folder mode需要真正重啟才會載入這次修復），需等下一次真實排程/手動觸發全新啟動。誠實記錄維持RED，不勉強判定。下次真實情境需核對：(a) 依handler類型對應常數與正確錨點核對逾時秒數是否落在還原後數值附近，長呼叫跨期限的情況需核對是否符合F1機制而非直接判異常；(b) 有無本次對話已知清單之外的新錯誤類型；(c) Commit 3修正後的5個檢查點若曾失敗，`Ankulua\0AutoLog\Detail\`是否有對應新截圖（以Commit 3修正後的版本為準，不是Commit 2原始版本）。

    **補充說明（回應post-execution defect 4）**：Commit 1/2/3的`git show`本身只看得到「新增/修改的行」，還原的實際效果（例如`SECONDARY_TIMEOUT`從1440變回840）**發生在工作區檔案內容**，不是在單一commit的diff裡直接可見——因為base取自`53290f0`（該commit本來就已經是840/780/1200），commit記錄的是「相對於乾淨HEAD的異動」，不是「相對於異動前工作區的異動」。要看到真正的還原效果，需比對還原前的工作區內容（本Contract Background A表格）與Commit 1之後的工作區內容，或直接讀取部署檔案本身（已於O2 Evidence記錄grep結果）。
