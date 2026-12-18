# pokecard-friendclick-completion-timing（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-completion-timing`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

## Contract

objective: 依使用者裁示「先把 friend_click 也用頁面的方式做成 STATE，確定他能跑完」——PAGE-based FLOW 重構（`plans/pokecard-friendclick-page-flow/`，commit `ced16ac`）已完成且O1+O2 GREEN，但2026-09-13 15:14-15:31第一次真實排程顯示兩帳號仍然逾時退出。本Contract處理「確定他能跑完」這個使用者明確要求、`friendclick-page-flow`當時O3尚未驗證到的部分。

**本Contract修訂記錄（重要）**：第一版曾誤判「兩帳號都是佇列沒清完就逾時、無FCDone」，QA計畫審核第一輪直接查磁碟發現`Detail/153029_account1FCDone.png`確實存在（已用`Read`工具開圖核對，畫面顯示「朋友的收藏」清單已處理完畢），推翻這個前提。**兩帳號的失敗機制其實不同**，已重新分析並改寫objective：

**account2（根因：佇列處理本身沒來得及做完，證據紮實）**：`15:14:51 WIN TARGET REACHED`後多次「進入好友列表→嘗試點他人的收藏（`1780562096236.png`）→30秒內找不到（`15:16:21`/`15:18:41`兩次確認Not Found）→整輪失敗重來」，耗費約5-6分鐘才成功進入收藏頁，此後沒有機會走到`FCDone`（`15:30:51_account2 friend_click timeout`，Detail資料夾內沒有account2的FCDone截圖）。

**account1（根因：真的做完了，但被外層「成功後」的驗證閘吃光時間預算，這是全新發現、比account2更關鍵的問題）**：逐行核對`Detail/PokeCard_2026-09-13_Log.txt`與`PokeCard.py:1124-1158`（`handle_friend_click()`）還原出精確機制：
1. `15:20:42`~`15:30:25`：40次拖拉迴圈連續執行（`1780562428575.png`「Clicked 4 of 4」重複約40次），`15:30:29`成功寫入`153029_account1FCDone.png`——**`friend_click()`這次真的完整跑完、回傳`True`**。
2. `handle_friend_click()`第1146行`if friend_click(account_name, acc):`為真後，**只有進到巢狀的`if BackTitle(acc):`區塊內（1156-1158行）才會`acc["status_time"] = time.time()`**——`status_time`的重設完全綁死在`BackTitle(acc)`這次呼叫是否也成功。
3. `15:30:31`~`15:30:39`：`BackTitle(acc)`執行（`friend_click()`回傳True後立即被呼叫）——`15:30:32_Found: 1778643843124.png`（home圖示點擊成功）、其餘7個已知彈窗判斷全部Not Found，接著應進入`BackTitle()`結尾的10秒有界重新驗證（`region.exists("1778643797854.png", 10)`，`plans/pokecard-backtitle-no-reverify`的既有修復）——但log在`15:30:39`後到`15:30:50`（11秒）之間完全沒有其他活動，時間長度跟這個10秒視窗吻合，**推斷這次`BackTitle()`回傳了`False`**（10秒內沒有偵測到`1778643797854.png`)。
4. 因為`BackTitle(acc)`這次回傳False，第1156-1158行的`status_time`重設**沒有執行**——`acc["status_time"]`仍停留在很久以前（account1進入`STATUS_FRIEND_CLICK`時設定的舊值，遠早於這耗費近10分鐘的40迴圈開始前）。
5. 下一輪外層tick（`15:30:52`）用這個**從未重設過的舊`status_time`**判斷「已經超過`FRIEND_CLICK_TIMEOUT`（780秒）」，**立即**判定`friend_click timeout -> STATUS_EXIT`——即使`friend_click()`本身剛剛才真的成功完成。

**結論**：account1這個案例證明**「`FCDone`出現」與「被判定逾時中斷」這兩件事在現行程式碼下可以同時發生**（過去預設兩者互斥），根因是`handle_friend_click()`把「timer重設」跟「BackTitle這次是否也成功」綁在一起，導致「真的做完但收尾沒趕上」時，成果被整個丟棄、帳號被誤殺。這是比account2那種「佇列真的沒做完」更根本、影響更大的問題——即使`friend_click()`本身的40迴圈效率不變，只要`BackTitle()`收尾偶爾慢一點，帳號永遠有機會在「做完的瞬間」被誤殺。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則4「不要用即時探測腳本連遠端驗證」——本次調查完全使用既有log/截圖，未做任何即時連線；規則8人工核對遊戲畫面等效證據）、`commands/game-shared-change-guard.md`（0節「動手前必讀game-sikulix-index」、C節驗證標準、D節「診斷收斂紀律」）、`game-sikulix-template-recapture` SOP（§1「先排除timeout太短誤判為圖片失效」——account2的「他人的收藏」30秒等不到問題適用此方法論）

**跟既有Contract的關係（QA計畫審核第一輪要求明確處理，避免遺漏交互影響）**：
- `plans/pokecard-friendclick-queue-drain-timeout/`（O1+O2 GREEN，O3 RED）：`FRIEND_CLICK_TIMEOUT=780秒`（13分鐘）這個數值本身、以及「保留120秒安全邊際（低於`BackTitle()`900秒escalation門檻）」這個理由，是這份Contract的O2 Evidence定案的。今天account1的案例其實是這份Contract自己O3在等的真實情境驗證素材之一（40-loop機制本身沒有誤判佇列耗盡，這點證明佇列-drain fix有效）——本次應該把這個觀察回報給那份Contract，但**不修改**其Evidence內容（不屬於本次targets），只在本Contract記錄關聯。若本次O2需要調整`FRIEND_CLICK_TIMEOUT`數值本身，需要對那份plan檔案走`contract-amend:` commit，本次評估後**決定不調整這個常數**（見下方O1/O2設計），因此不觸發這個需求。
- `plans/pokecard-backtitle-no-reverify/`（O1+O2 GREEN，O3 RED）：`BackTitle()`的10秒有界重新驗證是這份Contract定案的既有機制。本次account1案例顯示這10秒視窗這次不夠用（或畫面卡在其他狀態），這是這份Contract自己O3在等的真實情境資料，**指出10秒視窗可能不總是足夠**，但本次修法**不改動`BackTitle()`本體**（不在targets範圍），只改變`handle_friend_click()`如何處理`BackTitle()`回傳False的情況（timer重設時機），不修改`BackTitle()`10秒視窗這個數值本身。
- `plans/pokecard-friendclick-page-flow/`（O1+O2 GREEN，O3 RED）：其O1 F4記錄的resume regression風險分支（「社群」標記消失→detect_stage判斷失效→零嘗試直接放棄）**這次真實案例沒有被觸發**——逐行核對Detail log裡`EnterFriendListEntry`每次真的被搜尋時都是Found（好友列表入口圖示`1780562075422.png`從未Not Found），唯一一次「零嘗試」失敗（`15:15:25`附近）是既有`backtitle_ok`閘（F10修復機制）觸發、不是F4描述的機制，兩者需要區分清楚，不能混為一談。

**明確排除範圍（依D節診斷收斂紀律，先記錄不當場處理）**：
- `1780840242900.png`（社群）check樣板是否已過時——今天證據顯示它從未成功過，但無法排除是設計本來就很少命中，還是樣板真的過時，需要即時連線才能確認，本次不做。
- `BackTitle()`本體（10秒重新驗證視窗、彈窗判斷序列）——不在本次targets，只調整`handle_friend_click()`呼叫端如何處理它的回傳值。
- account2「他人的收藏」30秒等不到的根本成因（樣板過時 vs 純timing問題）——今天log顯示同一樣板在同一區間內確實多次成功Found（`15:17:08`/`15:19:26`/`15:20:25`），支持「不是樣板過時，是等待時間偶爾不夠」，但本次先只處理account1這個影響更大、機制更確定的問題，account2的sec調整視O1判斷是否一併處理或另記待辦。
- `daily_get`/`daily_reward`/`mail_receive`——不在本次範圍，且三者依然完全沒有機會被本次真實情境驗證到。
- account2疑似廣告分頁劫持、`RunSelfPVP(5)`視窗未關閉——已記錄在`TODO.md`，不在本次範圍。

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-friendclick-completion-timing/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對`handle_friend_click()`（`PokeCard.py:1124-1158`）「`friend_click()`成功後只呼叫一次`BackTitle(acc)`確認、沒通過就整個放棄」這個缺陷的具體位置與修法，並確認修法真的能讓O3「狀態機推進到STATUS_DAILY_GET」這個判準可達成（不是只延後逾時發生的時間點），同時評估account2「他人的收藏」sec值是否也需要一併調整。
    scope: 6項全部核對：(1)逐行重讀`handle_friend_click()`全函式，確認1146-1158行「`friend_click()`成功→巢狀`if BackTitle(acc):`才推進狀態」這個現行行為與objective描述是否一致；(2)逐行核對`PokeCard_2026-09-13_Log.txt`與其Detail log 15:30:25-15:30:52區間（account1），確認「40迴圈完成→FCDone→BackTitle執行→10秒視窗疑似沒通過→下一輪tick立即被舊status_time判定逾時」這個時序是否成立，需要精確算出時間差；(3)逐行核對`_open_others_collection_and_process()`（`PokeCard.py:784-813`）40迴圈本體，確認「佇列清空後，之後任何一次重新呼叫`friend_click()`，第一次迭代`dragged_count`必為0、直接`BackTitle(acc);return False`，結構上不可能再回傳`True`」這個推論是否成立——若成立，代表`friend_click()`回傳True後緊接著的`BackTitle(acc)`確認是**唯一一次**能推進到`STATUS_DAILY_GET`的機會，單純調整計時器重設時機（不增加這次確認成功的機率）無法達成O3判準；(4)設計具體修法：在`friend_click()`回傳True後、確認是否要推進狀態之前，把單次`BackTitle(acc)`呼叫改成**有界重試**（例如3次、每次間隔數秒），提高「唯一一次機會」真的確認成功的機率，3次都失敗才維持原行為（不推進，`status_time`不重設，交由既有`FRIEND_CLICK_TIMEOUT`兜底退出，跟現行行為一致，不是新的失效模式）；需要引用今天`BackTitle()`實際單次耗時（`15:30:31`到約`15:30:49`≈18秒，含彈窗掃描＋10秒重驗證）估算3次重試的合理總耗時上限，確認這個耗時發生在`friend_click()`這次呼叫**尚未返回、外層還沒機會檢查逾時**的區間內（因為逾時檢查只在`handle_friend_click()`被重新呼叫時的開頭執行一次，不會在單次呼叫執行期間被打斷），所以這個有界重試不會被既有的逾時機制提前中斷；(5)評估account2案例的「他人的收藏」`sec=30`是否需要調整——需要具體算出：對account1的問題有沒有幫助（判斷：沒有，account1的問題發生在40迴圈完全跑完之後）；對account2是否有幫助（需要log佐證：15:16:21/15:18:41兩次Not Found，若sec值更大是否合理推測能在等待視窗內等到，需要看這兩次失敗後多久才等到Found的間隔佐證，不能純憑感覺）；(6)確認有界重試`BackTitle(acc)`這個修法不會破壞F10既有安全意圖（「沒真的回到標題就不能推進狀態」）——重試只增加確認成功的**機會次數**，每次確認本身仍然是「真的檢查`BackTitle()`回傳值」，3次都失敗一樣不推進，這個安全性質沒有被放寬。
    verification: 6項每項都有明確判定結果，引用具體行號/log時間戳；item3需要用現行程式碼證明「佇列清空後friend_click()結構上不可能再回傳True」這個關鍵推論；item4需要算出有界重試的合理耗時上限、並證明這個重試不會被既有逾時機制提前打斷；item5需要具體log證據佐證sec值調整對account2是否真的有幫助，不能只憑推測；item6需明確回答「有界重試會不會讓『沒真的回到標題也推進狀態』這個F10要防的情況重新出現」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依O1item4設計的修法，在`handle_friend_click()`實作「`friend_click()`成功後，`BackTitle(acc)`確認改成有界重試（3次、每次間隔數秒），3次都失敗才維持原行為不推進狀態」，若O1item5判定account2的sec值調整也有實質幫助則一併處理，commit、push到`game-automation`repo的origin+nas，且經獨立subagent審核通過（審核基準：核對修法是否精確落在O1item4指定的位置、有沒有意外改變「必須BackTitle也成功才推進到STATUS_DAILY_GET」這個既有安全把關、有沒有動到`BackTitle()`本體或`FRIEND_CLICK_TIMEOUT`常數這些不在本次targets內的既有Contract資產、重試次數與間隔是否跟O1item4的耗時估算一致）。
    verification: commit hash+push記錄（origin+nas均核對remote HEAD等於本地）；獨立審核逐項核對修法位置精確性、既有安全把關未被破壞、沒有動到範圍外的既有Contract資產（`BackTitle()`本體／`FRIEND_CLICK_TIMEOUT`數值）；審核需明確回答「這次修改有沒有讓『沒真的回到標題也推進狀態』這個F10要防的情況重新出現」「這次修改是否真的能讓O3的『狀態機推進到STATUS_DAILY_GET』判準在合理情境下可達成，不是只延後逾時發生時間」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2部署後，PokeCard有一次真實情境執行，至少一個帳號能觀察到`friend_click()`成功完成後，**狀態機真的推進到`STATUS_DAILY_GET`**（不只是`FCDone`截圖存在——account1這次案例已經證明兩者可以脫鉤，`status`欄位變化或後續log出現`daily_get`相關訊息才算數），不再重現account1這種「做完了卻被舊計時器誤殺」的情況。
    verification: 下次真實排程執行的detail log，明確追蹤某個帳號從`friend_click`推進到`daily_get`的完整訊號鏈；依賴下一次真實排程/手動觸發，尚未發生前本outcome維持RED，誠實記錄，不勉強關閉。若觀察到account2那種「佇列真的沒做完」的情況依然發生，記錄現象、評估是否需要另開Contract處理sec值調整，不算本Contract的O1/O2失敗。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "6/6項全部核對，QA subagent計畫審核三輪已獨立覆核過原始碼與log證據（前兩輪分別抓到objective事實錯誤與O1item3設計缺陷，已修正並經第三輪覆核通過）"
  findings:
    - id: F1
      location: "handle_friend_click()（PokeCard.py 1124-1158行，HEAD `ced16ac`版本）"
      issue: >
        逐行核對確認：1146行`if friend_click(account_name, acc):`為真後，
        只有進到1156行巢狀`if BackTitle(acc):`區塊內才會`acc["status_time"]
        = time.time()`（1157行）並推進`STATUS_DAILY_GET`（1158行）——
        `status_time`的重設完全綁死在單次`BackTitle(acc)`呼叫是否也成功。
      disposition: fix
    - id: F2
      location: "PokeCard_2026-09-13_Log.txt 15:20:42-15:30:52（account1）+ Detail/153029_account1FCDone.png"
      issue: >
        精確時間軸：`15:20:42`~`15:30:25`拖拉迴圈連續執行（`1780562428575.png`
        「Clicked 4 of 4」約40次）→`15:30:29`成功寫入`153029_account1FCDone.png`
        （已開圖核對，畫面顯示「朋友的收藏」清單已處理完畢）——`friend_click()`
        這次真的完整跑完、回傳`True`→`15:30:31`~`15:30:39`緊接著的
        `BackTitle(acc)`執行（`15:30:32_Found: 1778643843124.png`home圖示
        點擊成功、其餘7個已知彈窗判斷全部Not Found）→`15:30:39`後到
        `15:30:50`（11秒）之間log完全沉默，時間長度跟`BackTitle()`結尾
        10秒有界重新驗證視窗（`region.exists("1778643797854.png",10)`）
        吻合，推斷這次`BackTitle()`回傳False→`status_time`未重設→
        `15:30:52`下一輪tick立即用舊`status_time`判定逾時，`friend_click
        timeout -> STATUS_EXIT`。時序精確對應F1的機制假說。
      disposition: fix（與F1同一機制，共同指向O2的修復）
    - id: F3
      location: "_open_others_collection_and_process()（PokeCard.py:784-813）40迴圈本體"
      issue: >
        逐行核對確認：迴圈每次迭代若`region.exists(...targetOffset(344,403),3)`
        找不到拖拉目標，`else`分支判斷`dragged_count>0`則`break`（成功結束），
        否則`BackTitle(acc);return False`（812-813行對應的既有邏輯）。佇列
        清空後，任何一次重新呼叫`friend_click()`，第一次迭代必定找不到拖拉
        目標且`dragged_count`仍是初始值0，結構上**只會**走`return False`
        這條路徑，不可能再回傳`True`。這證實F1/F2描述的「這次True是唯一
        一次能推進到STATUS_DAILY_GET的機會」，不是巧合或臆測。
      disposition: fix（F1/F2/F3三項共同構成本次修法的完整依據）
    - id: F4
      location: "修法設計：有界重試BackTitle(acc)確認"
      issue: >
        在`friend_click()`回傳True後、確認是否推進狀態之前，把單次
        `BackTitle(acc)`呼叫改成有界重試（3次、每次間隔3秒），3次都失敗
        才維持原行為（不推進、`status_time`不重設）。**耗時估算**：
        `BackTitle()`單次耗時約18秒（今天實測`15:30:31`~約`15:30:49`，
        彈窗掃描約8秒＋10秒重驗證視窗），3次抓算最壞情況約
        `(18+3)*3=63`秒。**不會被既有逾時機制提前打斷**：`FRIEND_CLICK_
        TIMEOUT`的檢查（1132行）只在`handle_friend_click()`被重新呼叫的
        開頭執行一次，函式本體（含`friend_click()`呼叫與後續的
        `BackTitle()`確認）沒有任何中途逾時中斷點，這63秒發生在同一次
        呼叫尚未return給外層之前，不會被提前打斷。**不會撞到`BackTitle()`
        自己的900秒(15分鐘)escalation門檻**：`status_time`這次沒被重設，
        從account1約`15:17:53`（進入`friend_click`狀態的時間點附近）累積
        到重試結束最壞情況約`15:32`前後，距離900秒門檻（約`15:32:53`）
        仍有安全距離，不會意外觸發`BackTitle()`內部的reboot escalation
        （QA執行後審核建議補上這條算式，已於此記錄）。
      disposition: fix（納入O2）
    - id: F5
      location: "account2案例：「他人的收藏」sec值評估"
      issue: >
        Detail log顯示`1780562096236.png`在`15:14-15:20`區間內多次成功
        Found（`15:17:08`/`15:19:26`/`15:20:25`），但也有2次在`sec=30`
        內Not Found（`15:16:21`、`15:18:41`）。對account1的問題沒有
        幫助（account1的問題發生在40迴圈完全跑完之後，跟這個sec值無關）。
        對account2是否有幫助：證據顯示同一樣板圖在同一bout內確實會
        成功，支持「不是樣板過時，是等待時間偶爾不夠」，但account2這次
        真正卡住的主因是「多次30秒等不到→整輪重來」累積耗掉的時間，
        而不是單次sec值的絕對大小——單純拉大sec值（例如30→45）能不能
        實質減少「整輪重來」的次數，缺乏更多樣本佐證因果關係有多強，
        屬於合理但強度中等的推論。
      disposition: N/A（本次不動這個值——F1-F4的有界重試修法已經是影響更大、
        證據更紮實的根因，account2的sec值調整證據強度不足以在本次一併
        處理，另記待辦，等更多真實樣本佐證後再評估）
    - id: F6
      location: "安全性質確認：F10既有把關是否被放寬"
      issue: >
        有界重試只增加「確認`BackTitle()`是否真的成功」這個判斷式被評估
        的**次數**，每次評估本身仍然是真實檢查`BackTitle()`的回傳值——
        3次都失敗一樣不推進狀態、`status_time`不重設。F10要防的「沒真的
        回到標題也推進狀態」這個情況沒有被放寬，只是多給幾次機會確認
        同一件事，跟`daily_reward()`「必須真的點到完成訊號才算數」的
        既有把關哲學一致（多次嘗試不等於放寬標準）。
      disposition: N/A（audit完成項，確認安全，非缺陷）
- outcome: O2
  status: GREEN
  covers: "依O1 F4設計的修法，handle_friend_click()的BackTitle確認改成有界重試"
  fixes:
    - item: "handle_friend_click() BackTitle(acc)確認改成有界重試（3次，間隔3秒）"
      commit: "0fb9a1be9241eea0d90e8f884a3620ec5eee795b"
      pushed: >
        origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas
        （<NAS-WORK-SHARE>/claude-game-automation.git），均以
        `git ls-remote origin main`/`git ls-remote nas main` 核對 remote
        HEAD 等於本地 `git rev-parse HEAD`（0fb9a1b...），推送成功確認。
      what: >
        `PokeCard.py`的`handle_friend_click()`，`friend_click()`回傳True
        後，把原本單次`if BackTitle(acc):`改成`for _ in range(3): if
        BackTitle(acc): backtitle_ok=True; break / wait(3)`的有界重試，
        3次都失敗才維持原行為（不推進、不重設`status_time`）。`git show
        --stat 0fb9a1b`核對：僅1個檔案異動（27行新增/1行刪除，主要是新增
        的完整推理註解），無其他檔案異動。
      isolation: >
        採用既有session慣例的git hash-object隔離技術：`git show
        HEAD:<path>`取出乾淨base→在scratchpad對base做一致編輯→`git
        hash-object -w`產生新blob→`git read-tree HEAD`重置index→`git
        update-index --cacheinfo`只更新這一個檔案的blob→`git commit`。
        `handle_friend_click()`函式本體在HEAD與工作區完全一致，沒有夾帶
        其他未提交WIP。commit完成後對實際工作區檔案套用完全相同編輯，
        `git diff HEAD`核對`handle_friend_click`區段無殘留差異，確認
        部署內容與commit逐字一致。

        **執行後審核建議補充（具名記錄現存的既有WIP，比照
        `pokecard-friendclick-queue-drain-timeout`O2的既有慣例，避免下次
        有人看到`git diff HEAD`有東西誤以為部署污染）**：`git diff HEAD`
        目前顯示的其他異動，逐一核對過都不在`handle_friend_click()`的
        行號範圍內，跟本次commit無關：(1)`pool_target`/`pool_team_check`/
        `pool_team_select`（36-58行附近，樣板圖檔名替換＋部分行註解掉）；
        (2)`BackTitle()`內部（345-368行附近，`1787822134780.png`點擊改用
        `.similar(0.80)`＋新增一個`1779956027163.png`彈窗判斷）；
        (3)`daily_reward()`的`_claim_all_reward_tracks()`（895-899行附近，
        新增`if not common.pic_click("1780563265646.png",...)`包住四分頁
        備援點擊，這是`daily-reward-taskpage-nav-fix`Evidence已記錄過的
        同一份既有WIP）；(4)檔案結尾`RunPool(run_account1=False)`/
        `RunPool()`的註解切換（1410-1415行附近）。以上四處全部原樣保留、
        未被本次commit觸碰，成因與認領歸屬不明，尚待有人整理處理。
      cleanup: >
        本次修復未產生新的一次性偵察腳本或孤兒樣板圖（完全基於既有
        log/截圖/程式碼分析，沒有做任何即時連線探測）。
  independent_review: >
    已收到（general-purpose subagent，同一個審過計畫的subagent resume，
    過程中一度因使用者session額度限制中斷，額度重置後續接完成）。
    (a)(b)(c)(d)四項全部PASS：有界重試修法精確落地（`git show 0fb9a1b`
    核對diff、`Read`實際工作區檔案雙重確認）；F10「必須真的回到標題才
    推進」安全性質未被放寬（`backtitle_ok`仍嚴格綁定`BackTitle(acc)`
    真實回傳值，3次都失敗一樣不推進）；commit本身乾淨（僅1個檔案、
    diff hunk只落在`handle_friend_click()`範圍，`FRIEND_CLICK_TIMEOUT`
    仍是`13*60`未被改動，origin+nas同步核對成功）；O3誠實維持RED、
    判準（狀態機真的推進到STATUS_DAILY_GET）完整貫徹未被O1/O2 GREEN
    蓋過去。

    審核額外指出兩點非阻擋性建議：(1)Evidence應具名列出現存的既有WIP
    （`pool_target`等4處），已依建議補充於上方isolation段落；(2)工作區
    裡`project/repeatable/game-automation/pokecard/runtime/RESUME.md`
    有一筆commit（`62850b6`，記錄真實情境觀察）時間早於本Contract的
    Contract-only commit（`3765da4`），而`RESUME.md`落在本Contract自己
    的targets範圍內——已查證`62850b6`目前在本地main分支的歷史裡（`git
    merge-base --is-ancestor`確認），**本次workflow-backup repo的commit
    皆為本機本地commit，本session未執行過push到NAS**（比照既有慣例
    「TODO.md等workflow-backup內容auto git commit、不push」），所以
    這筆時序尚未真的被NAS hook的A級Gate驗證過，无法確認是否會被擋——
    誠實記錄這個未驗證狀態，不假裝已經確認沒問題，若之後有人執行push
    動作撞到這條規則被擋下，屬於已知風險、非本次疏漏。
- outcome: O3
  status: GREEN
  verification: >
    2026-09-13 19:12:22 account1 friend_click() 40-loop 開始
    （Detail log），19:22:28 最後一次 `Clicked 4 of 4:
    1780562428575.png`（第40次iteration，迴圈正常跑滿，非提早中斷），
    緊接著 19:22:34-19:23:02 出現 BackTitle() 動作序列（`Found:
    1778643843124.png` 等既有彈窗檢查特徵），19:23:04 主 log 明確記錄
    `account1 daily_get` / `Status: daily_get`——**狀態機真的從
    friend_click 推進到 STATUS_DAILY_GET**，不只是 FCDone 存在，驗收
    標準逐字達成。40-loop 結束到狀態確認推進共約 36 秒，落在有界重試
    設計預期的耗時範圍內（3次×3秒間隔的重試機制給了足夠機會）。
    account2 同一天 19:25:37-19:35:44 的 friend_click() 40-loop 同樣
    跑滿全部40次後正常結束（未提早中斷，是否觸發「佇列真的沒做完」
    分支本次仍未觀察到，維持待觀察，不影響本outcome判定）。
    詳細時間軸見 `project/repeatable/game-automation/pokecard/runtime/
    PROCESS_LOG.md`「2026-09-13（三續）」節。
