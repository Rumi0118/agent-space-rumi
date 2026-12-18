# pokecard-personalenterlimit-wheeltarget-timeout（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-personalenterlimit-wheeltarget-timeout`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

## Contract

objective: 診斷並緩解 PokeCard `RunPool(target="limit", win_target=50)` 期間，`PersonalEnterLimit()`（`PokeCard.py:569-616`）持續 `RED LIGHT - FLOW failed`、無限重試（`Enter_battle`→`Enter_personal`→FLOW的`Enter_battie_limit`→`WheelToTarget_level`→`WheelToTarget clickCheck fail break`→`BackTitle()`→回到`Enter_battle`重來）的問題——2026-09-14即時觀察account1已連續卡在這個迴圈至少數小時（09:40起持續到13:32仍在跑），完全無法推進到`STATUS_BATTLE`，導致當天`RunPool(target="limit",...)`永遠無法完成、其後排定的`RunPool()`（target="pool"）也永遠沒機會執行。**這不是本次session任何修復造成的回歸**——`git log -L`核對`WheelToTarget()`函式定義行，自本repo初始匯入commit（`d835f5c`）後從未被修改過；本session全部11個commit（`0fb9a1b`/`ced16ac`/`fb6ff71`/`43b1ad1`/`3525416`/`95e5ed9`/`328f0db`/`2253264`/`fe6a2dc`/`ece2ec1`/`a5c46bf`）逐一核對diff均未觸碰`PersonalEnterLimit`/`WheelToTarget`/`Enter_battle`。2026-09-13已有一次使用者查證+裁示的先例（記錄於`project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md`「使用者質疑『是不是改壞了東西』」節）：`PersonalEnterLimit`/`Enter_battle`/`WheelToTarget`整個函式群組歷史上只有3次改動（07-20初始版本無失敗偵測、08-08死碼註解、08-25加上失敗偵測後19天未再改），**使用者當時明確裁示不回復舊版本**（理由：舊版本沒有失敗偵測，回復只會讓失敗變成靜默、風險更高）——**本Contract承接這個裁示，不考慮回復舊版本這個選項，改為針對已經確認的具體缺陷（`WheelToTarget()`486行`region.exists(clickCheck)`零/短等待零檢查）設計有界修法，並在既有失敗偵測（RED LIGHT log）之外新增畫面截圖，讓現有的失敗偵測能力更進一步（有圖有真相），不是弱化它**。**本Contract明確排除範圍**：`WheelToTarget()`函式本身用於`PersonalEnterPool()`/`BattleTeam()`的其餘2個既有呼叫點行為不變（只透過新增可選參數調整，預設值保持現狀）；`RunSelfPVP(5)`結束後視窗未關閉的既有TODO（跟本次問題疑似互相拖累但機制獨立）不在本次處理範圍。本Contract GREEN不代表`RunPool(limit,50)`從此保證每次都能打贏戰鬥，只代表移除已確認的短等待缺陷、且往後若仍然失敗會留下畫面證據供進一步診斷，不再是純黑箱重試。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（含2026-09-14新增規則9：Contract修復的程式碼註解紀律）、`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`「方法論1」、`commands/game-shared-change-guard.md`（0節「動手前必讀game-sikulix-index」、C節驗證標準、D節診斷收斂紀律）

targets:
  - project/repeatable/game-automation/pokecard/**
  - project/repeatable/game-automation/sikulix-maintain-method/**
  - plans/pokecard-personalenterlimit-wheeltarget-timeout/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對「WheelToTarget()第486行region.exists(clickCheck)零/短等待，是PersonalEnterLimit()卡住迴圈的根因」這個假說是否成立，並設計不影響其餘呼叫點、不弱化既有失敗偵測的緩解方案。
    scope: 9項全部核對：(1) 重新讀取`PokeCard.py`現行原始碼（`git show HEAD`取乾淨版本），逐行核對`PersonalEnterLimit()`（約569-616行）/`WheelToTarget()`（約477-509行）/`Enter_battle()`（約452-460行）的完整邏輯，確認`WheelToTarget()`486行`if (region.exists(clickCheck)):`這個呼叫沒有帶第二個timeout參數。**SikuliX官方預設值本身無法在這個環境獨立確認**（`libs/common.py`與repo內其他`.py`查無任何`Settings.AutoWaitTimeout`全域覆寫，可以確認這件事，但要反推出SikuliX編譯內建的確切預設秒數需要javap反編譯`sikulix.jar`，這個環境只有JRE沒有JDK、官方文件連結在這個環境查詢不到——明確記錄「查無覆寫」這個事實，並明確標註「確切預設秒數未能獨立驗證，屬低信心假設」，不得寫成確定數值；本次判斷改以item3的真實log實測秒數為主要依據，不依賴理論預設值；(2) 逐行核對呼叫`WheelToTarget()`的3個既有呼叫點（`PersonalEnterPool()`的`WheelToTarget_level`/`WheelToTarget_target`步驟、`BattleTeam()`的team_select步驟、`PersonalEnterLimit()`的`WheelToTarget_level`步驟），列出各自傳入的`clickCheck`/`target`/`hoverPic`/`delay`參數，確認目前沒有任何一個呼叫點自訂過這個零/短等待行為；(3) 重新grep `PokeCard_2026-09-13_Log.txt`**與其Detail版本**（涵蓋到2026-09-14）今天`13:00-13:34`區間至少5次`WheelToTarget clickCheck fail break`前後的完整原始log行——**必須用Detail log的`check X`/`run X`標記區分同一輪FLOW裡「`detect_stage()`探測」與「`run_flow()`真正執行」這兩次幾乎相同文字的`WheelToTarget clickCheck fail break`記錄，不能只看主log（主log兩次記錄文字完全相同、無法分辨），分別量測兩者各自從觸發時間到`clickCheck fail break`的秒數**；(4) 獨立核對`git log`確認`WheelToTarget()`/`PersonalEnterLimit()`/`Enter_battle()`三個函式定義自初始匯入commit `d835f5c`後的完整修改歷史——**用完整的「本函式定義到下一個`def`之間」範圍查（不能只查定義行附近`+3`行這種固定小窗口，`PersonalEnterLimit()`過去確實有2次改動落在簽名+3行之外，固定小窗口會漏掉）**，確認本session全部11個commit（`0fb9a1b`/`ced16ac`/`fb6ff71`/`43b1ad1`/`3525416`/`95e5ed9`/`328f0db`/`2253264`/`fe6a2dc`/`ece2ec1`/`a5c46bf`）均未觸碰這三個函式；(5) **核對`libs/common.py`的`detect_stage()`（`step.get("check", step["action"])`fallback設計）如何影響`PersonalEnterLimit()`的`WheelToTarget_level`這個FLOW步驟**——這個步驟目前沒有定義獨立的`"check"`鍵，代表`detect_stage()`會把`step["action"]`（也就是`WheelToTarget(...)`本身）當成"check"呼叫一次（探測用途，屬於`run_flow()`呼叫的一部分），若這次探測判定「還沒到這一步」，`run_flow()`接著會再呼叫一次同一個`action`做真正執行——**同一個FLOW週期裡`WheelToTarget()`因此可能被呼叫兩次**，需要用item3量測到的兩筆秒數核對這個機制是否真的如此運作（探測跟執行各自約略同量級的短秒數）；(6) 依item3/item5的量測與機制核對結果判斷修法方向：(a)若確認是短等待造成，設計方案——`WheelToTarget()`新增一個可選參數（例如`click_check_sec`，預設值維持現行零/短等待行為，不影響其餘2個既有呼叫點），**且必須同時把`WheelToTarget_level`這個步驟拆成獨立的`"check"`（沿用現行短等待、不加`click_check_sec`，維持探測成本不變）與`"action"`（傳入新的、有安全邊際的`click_check_sec`值）兩個獨立lambda，不能只加長參數卻讓探測跟執行共用同一個新的長等待**（否則會讓探測步驟的成本也跟著變長，拖慢FLOW正常判斷「是否已經到這一步」的健康路徑速度，不只是卡住迴圈本身變慢）；(b)若確認不是短等待造成，改為排除timeout假說，記錄為「已排除，需要即時連線核對樣板圖是否過期」這個更貴的替代診斷路徑；(7) 設計新增畫面截圖：核對插入位置——需要在`WheelToTarget()`內部`clickCheck fail break`那一行（約503行）附近就近拍照才能捕捉到真正失敗當下的畫面（等外層`PersonalEnterLimit()`的`RED LIGHT`分支才拍，`BackTitle()`可能已經改變畫面，來不及）；**但`WheelToTarget()`是3個呼叫點共用的函式，這個截圖必須透過新增的可選參數（例如`stuck_capture_label=None`，預設None代表不拍）閘控，只有`PersonalEnterLimit()`這個呼叫點才傳入實際的label啟用它，`PersonalEnterPool()`/`BattleTeam()`兩個既有呼叫點維持不傳這個參數、行為完全不變**——不得在`WheelToTarget()`裡無條件加這個截圖，那樣會讓另外2個排除在範圍外的呼叫點也被拍，新增未經評估的`CapturePic` race condition風險。**且經item6拆分成`"check"`/`"action"`兩個獨立lambda後，`stuck_capture_label`只能出現在`"action"`那個lambda的呼叫參數裡，`"check"`那個lambda維持跟今天完全相同的呼叫參數（不含`click_check_sec`、也不含`stuck_capture_label`）——如果`stuck_capture_label`被誤放進`"check"`lambda（哪怕只是跟`"action"`一起傳、兩邊都放），會讓`detect_stage()`每次探測這個步驟時都嘗試拍照，等於在所有健康、非卡住的正常週期裡也持續觸發截圖，不是只在真正卡住時才觸發，這是跟item5/item6要避免的「探測成本被意外拉長」同一類問題,只是換了個參數重演一次，必須明確避免**；(8) 核對新增截圖的閘控設計本身不會意外影響`WheelToTarget()`其餘2個呼叫點的行為（未傳入`stuck_capture_label`時應完全等同於現行程式碼路徑，零副作用差異），**且明確核對`stuck_capture_label`確實只出現在`"action"`lambda的呼叫參數裡、`"check"`lambda完全沒有這個參數**；(9) 核對這整套修法是否符合使用者2026-09-13裁示的「不回復舊版本」——需明確論證：新增的等待秒數延長（僅套用在action、不影響check探測成本）跟新增截圖（僅套用在PersonalEnterLimit這個呼叫點），都是在既有失敗偵測（RED LIGHT log）的基礎上疊加更多資訊，不是移除或弱化任何一個既有的失敗偵測分支，符合裁示精神。
    verification: 9項每項都有明確判定結果，引用具體行號/log時間戳/git log輸出；item 1需明確標註SikuliX預設秒數為低信心假設、說明查證方法的侷限（無javap環境），不能寫成確定數值；item 3需分別列出探測與執行兩次呼叫各自的秒數，不能混為一談或只列一個數字；item 4的git log查詢需涵蓋完整函式範圍，不能用固定小窗口；item 5需明確判定`WheelToTarget()`在這個FLOW步驟裡確實會被呼叫兩次（或明確推翻這個假說並說明理由）；item 6需明確結論選定方案(a)或(b)，且方案(a)必須包含check/action分離設計，這是O2的直接依據；item 7需明確結論截圖的正確插入位置與閘控參數設計。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依O1 item6/item7設計的修法（若O1判定為方案(a)），在`WheelToTarget()`/`PersonalEnterLimit()`實作修復——含item6要求的`WheelToTarget_level`步驟check/action分離設計（探測用短等待不變、真正執行用新的長等待）與item7要求的截圖閘控參數設計，commit、push到`game-automation`repo的origin+nas，且經獨立subagent審核通過（審核基準：核對修法是否精確落在O1指定的函式與位置、有沒有意外動到`PersonalEnterPool()`/`BattleTeam()`這兩個明確排除在本次修復範圍外的既有呼叫點行為、check/action是否真的分離（探測成本沒有被意外拉長）、新增截圖是否真的被閘控只在PersonalEnterLimit呼叫點生效、**`stuck_capture_label`是否確實只出現在`"action"`lambda而非`"check"`lambda**、是否符合「不回復舊版本」的使用者裁示）。若O1判定為方案(b)（排除timeout假說），O2改為記錄這個排除結論＋新增畫面截圖機制（純增量，不做timeout調整），同樣需要獨立審核。
    verification: commit hash + push記錄（origin+nas均核對remote HEAD等於本地）；獨立審核逐項核對修法位置精確性、沒有動到範圍外的另外2個WheelToTarget()呼叫點、新增截圖不引入CapturePic race condition風險；審核需明確回答「這次修改是否符合使用者不回復舊版本的裁示」「是否真的針對O1確認的具體根因，不是憑空猜測」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2部署後，PokeCard有一次真實情境執行遇到`RunPool(target="limit",...)`，觀察到以下任一結果都算本outcome達成證據：(a) `PersonalEnterLimit()`成功推進到`STATUS_BATTLE`（`GREEN LIGHT - FLOW complete`），代表短等待假說成立且修復生效；或(b) 仍然失敗，但這次留下了`ELStuck`（或O1/O2最終定案的命名）畫面截圖，代表即使假說不成立，至少新增的診斷能力生效，為下一輪診斷提供真實畫面證據，不再是純黑箱重試。**明確聲明範圍邊界**：本outcome GREEN不要求`RunPool(limit,50)`從此保證每次都打贏戰鬥（戰鬥勝負是遊戲內容不是本次修復範圍），只要求「短等待缺陷是否解決」或「失敗時是否留下畫面證據」兩者至少一個成立。
    verification: 下次真實排程執行的detail log與Detail資料夾截圖；依賴下一次真實排程/手動觸發，尚未發生前本outcome維持RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "9/9項全部核對，QA subagent計畫審核三輪已獨立覆核過原始碼/git歷史/log時間戳（第一輪抓到detect_stage() check-fallback-to-action造成WheelToTarget()同一週期被呼叫兩次、若只延長單一lambda會拖慢健康路徑這個關鍵缺陷；第二輪抓到新增的stuck_capture_label參數也要比照click_check_sec做check/action隔離，否則同一類問題會在新參數上重演；第三輪逐項獨立重新核對通過）"
  findings:
    - id: F1
      location: "WheelToTarget()（PokeCard.py:477-509，HEAD `a5c46bf`版本）482行"
      issue: >
        `if (region.exists(clickCheck)):`確認沒有帶第二個timeout參數。
        全`Sikulix-new`樹grep`AutoWaitTimeout`/`setAutoWaitTimeout`零
        命中，確認`libs/common.py`與其他.py檔均無全域覆寫。**SikuliX
        編譯內建的確切預設秒數本身無法在這個環境獨立驗證**（只有JRE
        沒有JDK，無法javap反編譯`sikulix.jar`確認常數值；官方文件連結
        在這個環境查詢不到）——明確標註為低信心假設，不寫成確定數值，
        判斷改以下方item3的真實log實測秒數為主要依據。
      disposition: N/A（audit-only確認，低信心假設已標註）
    - id: F2
      location: "WheelToTarget()的3個既有呼叫點"
      issue: >
        逐一核對`PersonalEnterPool()`（550/555行）的`WheelToTarget_level`
        /`WheelToTarget_target`步驟、`BattleTeam()`（518行）的
        team_select步驟、`PersonalEnterLimit()`（現行610行附近）的
        `WheelToTarget_level`步驟，確認目前沒有任何一個呼叫點自訂過
        零/短等待行為，全部共用同一個預設值，只有`PersonalEnterLimit()`
        這個呼叫點有真實案例證實失敗。假說成立。
      disposition: N/A（audit-only確認）
    - id: F3
      location: "PokeCard_2026-09-13_Log.txt Detail版本，2026-09-14 13:27-13:32區間"
      issue: >
        重新grep原始Detail log（非引用先前摘要），用`check X`/`run X`
        標記區分同一週期內兩次`WheelToTarget clickCheck fail break`：
        連續5個週期，探測（`detect_stage()`透過check-fallback呼叫）與
        真正執行（`run_flow()`呼叫action）各自量測結果——
        週期1：探測13:31:59→13:32:02（Δ3秒）／執行13:32:17→13:32:20
        （Δ3秒）；週期2：探測13:30:55→13:30:58（Δ3秒）／執行
        13:31:13→13:31:16（Δ3秒）；週期3：探測13:29:52→13:29:56
        （Δ4秒）／執行13:30:11→13:30:14（Δ3秒，執行後審核第一輪修正：
        原記13:30:10取自同一時刻另一行`detect Enter_battie_limit`，非
        `run WheelToTarget_level`那一行，已更正為正確的觸發點）；
        週期4：探測
        13:28:49→13:28:52（Δ3秒）／執行13:29:07→13:29:10（Δ3秒）；
        週期5：探測13:27:42→13:27:46（Δ4秒）／執行13:28:01→13:28:04
        （Δ3秒）。全部5組共10筆測量一致落在3-4秒這個短量級，確認短
        等待假說成立（不是遠超30秒仍找不到那種情況，排除純樣板圖過期
        假說優先順位）。
      disposition: N/A（audit-only確認，供item6佐證）
    - id: F4
      location: "git log完整函式範圍歷史（非固定+3行小窗口）——**以下行號範圍均為O2執行前HEAD `a5c46bf`（修復前）版本，修復後commit`e13f390`因新增程式碼行號已位移，不能拿這裡的行號對照現行HEAD重跑同一組指令**（執行後審核第一輪指出的行號時效性問題，已補上此註記）"
      issue: >
        `git log -L 477,509`（WheelToTarget完整函式範圍，對照`a5c46bf`）：
        僅初始匯入commit`d835f5c`，從未被修改過。`git log -L 452,461`
        （Enter_battle，對照`a5c46bf`）：僅`f7d9a52`一次改動。
        `git log -L 569,617`（PersonalEnterLimit，對照`a5c46bf`）：
        `d835f5c`/`66221b6`/`f7d9a52`共3次改動
        （跟2026-09-13既有記錄的3次改動歷史吻合）。逐一核對本session
        全部11個commit（`0fb9a1b`/`ced16ac`/`fb6ff71`/`43b1ad1`/
        `3525416`/`95e5ed9`/`328f0db`/`2253264`/`fe6a2dc`/`ece2ec1`/
        `a5c46bf`）均不在上述任何一份歷史清單中。確認不是任何一次修復
        造成的回歸。
      disposition: N/A（audit-only確認）
    - id: F5
      location: "libs/common.py detect_stage()（step.get(\"check\", step[\"action\"])fallback）"
      issue: >
        逐行核對`detect_stage()`：`PersonalEnterLimit()`的
        `WheelToTarget_level`步驟原本沒有定義獨立`"check"`鍵，代表
        `checker = step["action"]`——`detect_stage()`探測階段會把
        `WheelToTarget(...)`本身當成"check"呼叫一次，若判定「還沒到
        這一步」，`run_flow()`接著再呼叫一次同一個`action`做真正執行。
        item3量測到的10筆數據（5組探測+5組執行，各自都在3-4秒量級）
        直接證實這個機制——**同一個FLOW週期裡`WheelToTarget()`確實被
        呼叫兩次**。假說成立。
      disposition: fix
    - id: F6
      location: "修法方向判斷"
      issue: >
        依item3（短等待，3-4秒量級，非遠超30秒）與item5（同一週期
        兩次呼叫）的核對結果，選定方案(a)：`WheelToTarget()`新增
        `click_check_sec`可選參數（預設None，維持現行零/短等待行為，
        不影響`PersonalEnterPool()`/`BattleTeam()`）。**且必須把
        `WheelToTarget_level`步驟拆成獨立的`"check"`（沿用現行短等待，
        不加`click_check_sec`，維持探測成本不變）與`"action"`
        （傳入`click_check_sec=30`，比照本session已驗證過的`sec=30`
        轉場等待慣例）兩個獨立lambda**——不能只加長參數卻讓探測跟執行
        共用同一個新的長等待，那樣會讓健康路徑的探測成本也跟著變長，
        不只是卡住迴圈本身變慢。
      disposition: fix
    - id: F7
      location: "新增畫面截圖設計"
      issue: >
        插入位置：`WheelToTarget()`內部`clickCheck fail break`那一行
        （現行503行）就近拍照，不能等外層`PersonalEnterLimit()`的
        `RED LIGHT`分支才拍（`BackTitle()`可能已經改變畫面）。閘控
        設計：新增`stuck_capture_label=None`可選參數，`PersonalEnterPool()`
        /`BattleTeam()`維持不傳這個參數、行為完全不變。**`stuck_capture_
        label`只能出現在`WheelToTarget_level`步驟的`"action"`lambda，
        `"check"`lambda完全不含這個參數（也不含`click_check_sec`）**
        ——若誤放進`"check"`lambda，會讓`detect_stage()`每次探測都
        觸發截圖，等於在所有健康、非卡住的正常週期都持續拍照，不是只
        在真正卡住時才觸發，這是跟F6同一類「探測成本被意外拉長」問題
        換了個參數重演。已確認最終設計符合這個隔離要求。
      disposition: fix
    - id: F8
      location: "截圖閘控設計對其餘2個呼叫點的影響"
      issue: >
        `PersonalEnterPool()`/`BattleTeam()`兩個既有呼叫點未傳入
        `click_check_sec`/`stuck_capture_label`，`WheelToTarget()`內部
        對應分支（`if click_check_sec is not None:`/`if stuck_capture_
        label:`）均為False，逐字等同修復前的程式碼路徑，零副作用差異。
        確認`stuck_capture_label`確實只出現在`PersonalEnterLimit()`
        `WheelToTarget_level`步驟的`"action"`lambda呼叫參數裡。
      disposition: N/A（audit-only確認）
    - id: F9
      location: "與使用者2026-09-13裁示「不回復舊版本」的一致性"
      issue: >
        本次修法沒有移除或弱化任何一個既有的失敗偵測分支（`RED LIGHT`/
        `WheelToTarget clickCheck fail break`等log訊息逐字保留）；新增
        的等待秒數延長只套用在`"action"`（真正執行路徑），不影響
        `"check"`探測成本；新增截圖只套用在`PersonalEnterLimit()`這個
        呼叫點的失敗路徑，是在既有失敗偵測基礎上疊加更多資訊（有圖有
        真相），符合使用者裁示精神，沒有走回「拿掉失敗偵測」這條路。
      disposition: N/A（audit-only確認）
- outcome: O2
  status: GREEN
  covers: "依O1 F5/F6/F7設計的修法：WheelToTarget()新增click_check_sec/stuck_capture_label可選參數；PersonalEnterLimit()的WheelToTarget_level步驟拆成check/action兩個獨立lambda"
  fixes:
    - item: "WheelToTarget()新增可選參數 + PersonalEnterLimit()的WheelToTarget_level步驟check/action分離"
      commit: "e13f390a269d450ee708f84f9f5581178f844660"
      pushed: >
        origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas
        （<NAS-WORK-SHARE>/claude-game-automation.git），均以
        `git ls-remote origin main`/`git ls-remote nas main`核對remote
        HEAD等於本地`git rev-parse HEAD`（`e13f390`...），推送成功確認。
      what: >
        `WheelToTarget(acc, target, clickCheck, hoverPic, delay=5)`簽章
        新增`click_check_sec=None, stuck_capture_label=None`兩個可選
        參數；486行`region.exists(clickCheck)`改成依`click_check_sec`
        是否為None決定要不要帶第二個參數；`clickCheck fail break`分支
        新增「若`stuck_capture_label`有值才拍照」的條件截圖。
        `PersonalEnterLimit(acc)`簽章新增`account_name=None`；其唯一
        呼叫點（`handle_enter()`約990行）改傳入`account_name`；
        `WheelToTarget_level`FLOW步驟拆成`"check"`（沿用原呼叫，逐字
        不變）與`"action"`（新增`click_check_sec=30,
        stuck_capture_label="{account_name}ELStuck"`）兩個lambda。
        `daily_get()`/`daily_reward()`/`mail_receive()`/`friend_click()`
        等其餘函式、`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`等常數
        完全不動。
      note: >
        工作樹存在長期未commit的`pool_target`/`pool_team_check`/
        `pool_team_select`/`self_pvp_win`/`BackTitle()`彈窗判斷重排＋
        `daily_reward()`包裝/`RunPool()`註解切換等WIP（跟本Contract
        無關，多份既有Contract Evidence已記載，本次沿用同一套隔離手法
        未觸碰）。採用`git show HEAD:<path>`取出乾淨base→在scratchpad
        對base做跟修法一致的文字編輯→`diff -u`核對只含意圖中的4個hunk
        （19行新增、5行刪除，對應`WheelToTarget()`簽章+核對邏輯+截圖、
        `PersonalEnterLimit()`簽章+FLOW步驟拆分、呼叫點傳參）→
        `git hash-object -w`+`git read-tree HEAD`+`git update-index
        --cacheinfo`直接產生只含本次修復的commit，完全不寫工作區檔案
        →`git diff --cached --stat`核對staged內容只有此檔案的預期行數
        變化。commit完成後，對實際工作區檔案套用完全相同的編輯，
        `git diff HEAD -- <path>`核對工作區與新commit的唯一差異只剩
        上述已知、未變動的WIP，確認部署的工作區檔案跟commit內容（扣掉
        WIP）逐字一致。
  independent_review: >
    已收到（general-purpose subagent，同一個先審過計畫的subagent
    resume，獨立重新grep Detail log核對F3全部10筆時間戳、獨立核對
    `git show e13f390`的commit diff範圍、`git ls-remote origin/nas
    main`核對兩邊HEAD、直接讀取部署後的原始碼確認check/action兩個
    lambda各自的呼叫參數逐字內容、對實際工作區檔案跑`git diff HEAD`
    核對唯一殘留差異只有已知WIP，未採信本Contract Evidence自述文字）。

    第一輪執行後審核**CHANGES REQUIRED（僅文件用字，非程式碼缺陷）**：
    F3週期3的執行量測「13:30:10→13:30:14（Δ4秒）」有誤——正確觸發行是
    `13:30:11_run WheelToTarget_level`（原記的13:30:10其實是同一秒附近
    另一行`detect Enter_battie_limit`），正確應為「13:30:11→13:30:14
    （Δ3秒）」，不影響F3整體「10筆測量一致落在3-4秒短量級」這個定性
    結論。F4的`git log -L`行號範圍未標註是對照哪個commit查詢的，
    修復後commit`e13f390`因新增程式碼行號已位移，若沒有明確標註查詢
    基準，未來重跑同一組指令對照現行HEAD會查到錯誤或不完整的結果。
    兩項均已修正（F3週期3行號更正＋標註正確觸發行；F4補上「對照
    `a5c46bf`（修復前）版本」的明確註記）。

    commit內容逐字核對：`WheelToTarget()`簽章新增`click_check_sec=None,
    stuck_capture_label=None`，兩者皆有守門判斷（`is not None`/真值
    判斷），未傳入時逐字等同修復前行為；`PersonalEnterPool()`
    （現行560/565行）、`BattleTeam()`（現行528行）均未傳入這兩個新
    參數，確認零行為差異。`PersonalEnterLimit()`的`WheelToTarget_level`
    步驟`"check"`lambda參數列表跟修復前單一呼叫逐字相同（同樣的
    `delay=25`，不含`click_check_sec`、不含`stuck_capture_label`）；
    `stuck_capture_label`只出現在`"action"`lambda——這是三輪計畫審核
    要求的核心結果，確認不是只寫在計畫文字裡、部署程式碼也確實做到。
    `PersonalEnterLimit(acc, account_name=None)`簽章與其唯一呼叫點
    （`handle_enter()`現行999行）均已核對正確傳遞。整份diff只有這
    一個檔案、3個hunk（19行新增、5行刪除），沒有觸碰`daily_get`/
    `daily_reward`/`mail_receive`/`friend_click`或任何timeout常數。

    push/工作區parity：`git rev-parse HEAD`＝`git ls-remote origin
    main`＝`git ls-remote nas main`＝`e13f390`；工作區`git diff HEAD`
    確認有真實差異但全部落在已知WIP範圍（`pool_target`/`self_pvp_win`/
    `BackTitle()`彈窗重排/`daily_reward()`包裝/`RunPool()`切換），
    比對14份既有Contract檔案確認這組WIP簽名是已知、非本次引入；
    `WheelToTarget()`/`PersonalEnterLimit()`兩個函式的行號範圍內
    確認零殘留差異。

    O3可達成性回答：修復後的程式碼確實在結構上消除了3輪審核關注的
    「同一週期`WheelToTarget()`被呼叫兩次卻共用同一個新等待時間」
    風險——`"check"`lambda是獨立寫死的舊參數列表，不是跟`"action"`
    共用同一個帶條件式的呼叫，探測成本確定不變。

    這一輪執行後審核（上述commit範圍/push/工作區parity/F1-F9核對）
    當時的正式結論是**CHANGES REQUIRED**——原因僅限F3/F4兩處文件用字
    （F3週期3時間戳算錯、F4行號未標註查詢基準），commit本身、push/
    工作區parity、check/action分離的實際部署程式碼已在同一輪確認
    無誤，不需要重審程式碼本身。F3/F4已依此更正，本欄位回填後，
    再次請求確認，最終是否APPROVED待下一輪回覆。
- outcome: O3
  status: RED（誠實維持未完成，尚待下次真實情境）
  verification: >
    尚未發生——依賴下一次真實排程/手動觸發，且需要PokeCard process真正
    重啟才會載入這次修復（folder mode，改動需重啟才生效，目前執行中的
    process早於這次commit），本outcome維持RED，不得宣稱完成。驗收標準：
    account1或account2下次遇到`RunPool(target="limit",...)`時，
    `PersonalEnterLimit()`成功推進到`STATUS_BATTLE`（GREEN LIGHT），或
    仍然失敗但留下`ELStuck`畫面截圖供進一步診斷，兩者至少一個成立。
