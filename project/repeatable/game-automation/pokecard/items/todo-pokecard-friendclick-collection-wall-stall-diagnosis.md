# pokecard-friendclick-collection-wall-stall-diagnosis（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-collection-wall-stall-diagnosis`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# pokecard-friendclick-collection-wall-stall-diagnosis

## Contract
objective: 窮盡現有靜態證據（log、code、既有Contract文件、樣板圖內容、SikuliX dragDrop已知語意），釐清account1 friend_click()在確認站在正確頁面（EnterOthersCollectionPage）情況下，為何`_process_friend_queue()`在780秒（FRIEND_CLICK_TIMEOUT）內始終無法讓佇列標記消失，並在有低風險、非臆測性證據支持修法時才修正對應設計缺陷；不允許在缺乏現場即時查證（真人操作或另一次即時偵察）的情況下，對遊戲UI實際運作機制做未經證實的假設性程式碼修改。
inherits: project/repeatable/game-automation/pokecard/items/todo-friendclick-stuck-on-correct-page.md
note: PokeCard.py 位於 <DROPBOX-ROOT>\Game（另一個git repo），不受本repo I-1 hook保護，若O2判定需要修改此檔，修改內容僅在Evidence文字聲明＋附diff，不列入本Contract targets（比照 pokecard-friendclick-dailyget-state-precision-redesign／pokecard-friendclick-cross-account-starvation-root-fix 先例）。
targets:
  - project/repeatable/game-automation/pokecard/items/todo-friendclick-stuck-on-correct-page.md
  - project/repeatable/game-automation/pokecard/items/todo-dragdrop-uncaught-findfailed-crash-risk.md   # contract-amend（執行後審核發現遺漏）：O1的checkpoint(6)發現獨立結構性風險，另立此todo追蹤，不影響任何outcome/scope/verification的實質內容
  - project/repeatable/game-automation/pokecard/STATE.md
  - plans/pokecard-friendclick-collection-wall-stall-diagnosis/**
  - project/repeatable/game-automation/sikulix-maintain-method/**   # 僅當O1確認為可歸納的通用新Pattern時才會觸及
outcomes:
  - id: O1
    kind: audit
    statement: >
      針對2026-09-20 18:09:32-18:17:31 account1 friend_click()逾時事故，窮盡核對下列6類既有靜態素材，
      列出「為何fc_dragged_total持續累加但佇列標記(1780562135525.png的targetOffset(344,403))從未消失」
      的所有候選解釋。每項候選解釋必須同時標註：
      (甲) 證據等級——A=有直接log佐證／B=僅程式碼或既有Contract文件推論／C=需要現場即時查證才能確認，
      不得偽裝成A或B；
      (乙) disposition——fix/accept/defer。**映射規則**：只有證據等級C的候選解釋才允許給defer；
      證據等級A或B的候選解釋，若判定為真因需給fix，若判定非真因或已有既有機制正確處理需給accept並附
      明確理由，不得因為想規避修改而把A/B級證據的finding降級標成defer。
      並對「dragDrop()卡死不返回」這個先前懷疑，依SikuliX dragDrop已知語意與本codebase既有的
      ExistDragDropRandom()先例，明確給出排除或維持的結論與依據。
    scope: |
      6個檢查點，逐一列出檢查結果並回報實際檢查數，不得只挑部分：
      (1) Detail log於18:09:32-18:17:31區間，`_process_friend_queue()`相關的全部行，用
          `grep -c`分別核對`[pic_click][click_all]`、`ProcessFriendQueue fail`、`run ProcessFriendQueue`、
          `detect`、`check`各類行在此區間的實際總行數，Evidence需回報這些總數，並核對每個chunk邊界
          `Clicked N of M`的N/M數值是否有任何變化。
      (2) `_process_friend_queue()`現行程式碼（PokeCard.py 797-850行）逐行核對(a)/(b)/(c)/(d)四分支與guard①②。
      (3) 既有Contract對「冪等捲動」設計假設的原始推導，分開核對兩份文件各自的內容，不得混為一談：
          (3a) `plans/pokecard-friendclick-dailyget-state-precision-redesign`Evidence中「模擬走查範例2」
          （含「因為前一個chunk已經把8筆項目實際拖走，遊戲清單本身內容已經變短，捲到同樣的相對位置現在
          看到的是空清單畫面」這段具體推理）是否仍然成立於「收藏牆」UI；
          (3b) `plans/pokecard-friendclick-cross-account-starvation-root-fix`F4/F5討論的「捲動位置語意風險／
          跨呼叫佇列判定風險」是否為獨立於(3a)的另一層風險，兩者不得合併成單一結論。
      (4) `1780562428575.png`與`1780562135525.png`兩張樣板圖的實際圖片內容（已用Read工具核對過，本次需明確
          記錄核對結論：前者為「讚」按鈕圖示、後者為「朋友的收藏」文字標籤）。
      (5) 830行`dragDrop()`呼叫的兩個`targetOffset`座標((344,403)→(75,402))之相對位移方向與量值
          （dx≈-269、dy≈-1），核對這個位移的幾何特徵（水平為主、垂直近乎零）與817-823行
          `wheel(WHEEL_UP/DOWN,...)`（垂直捲動）是否作用於同一種UI互動邏輯，或可能是兩種不相干的手勢
          分別對應到現在已確認的「收藏牆」畫面的不同/不存在的UI元素。
      (6) SikuliX `dragDrop(Pattern, Pattern)`的內部find/timeout/exception語意，對照
          `libs/common.py` `ExistDragDropRandom()`（495-542行）為何要先用`exists()`把Pattern解析成具體
          `Location`再呼叫`dragDrop(start, end)`、並整段包在`try/except FindFailed`裡這個既有先例，
          核對830行直接把兩個Pattern傳給`dragDrop()`、且外層沒有try/except，若第二個Pattern的內部搜尋
          失敗會發生什麼；同時核對`Game_run()`（約1297-1330行）呼叫各帳號handler的迴圈本身有沒有
          try/except，若沒有，一次未被捕捉的FindFailed對整個帳號的while迴圈/其他帳號的round-robin
          會有什麼影響。
    verification: >
      Evidence需附上每個檢查點的實際核對內容（log行號區間＋grep -c實際輸出數字、程式碼行號、既有Contract
      文件行號引用、圖片內容文字描述），以及最終候選解釋清單（每項附證據等級A/B/C＋disposition＋兩者依
      映射規則是否一致的自我核對），checked數與scope的6個檢查點一致，不得只用自述文字帶過而未附實際引用。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      O1中標記disposition=fix的finding，若存在，對應的程式碼/文件修正已落實，且修正內容只依賴O1已確立的
      證據等級A或B的結論，不引入任何等級C（需現場查證才能確認）的臆測性假設。若O1判定為可歸納的通用新
      Pattern（例如「既有設計假設可能已對不上實際遊戲UI」這類跨函式的教訓），需同步更新
      `sikulix-maintain-method`。若O1所有候選解釋的disposition皆為defer（需要現場查證才能定案），則O2
      以「本次不修改遊戲程式碼，`todo-friendclick-stuck-on-correct-page.md`已更新為具體、可執行的
      『下次現場查證要做什麼』清單」作為完成證據，不得為了交差而做出未經證實的臆測性修改（比照方法論3
      「精準優先於延長timeout／盲目假設」）。
    verification: >
      逐條核對O1中disposition=fix的finding是否有對應commit/diff且未引入等級C假設；若有可歸納新Pattern，
      核對sikulix-maintain-method是否已更新；若全數為defer，核對todo檔案是否已更新為具體查證步驟清單
      （例如「真人操作時觀察X」而非空泛的「待查證」重複字句）。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      若O2屬於「全數defer、未修改程式碼」分支，或O2僅對PokeCard.py做純命名/註解修正（不影響執行期行為，
      例如修正`friend_click`/`ProcessFriendQueue`等命名暗示與實際「收藏牆按讚」行為不符之處），本outcome
      視為N/A（Evidence需明文記錄N/A之判定理由與依據）。若O2對執行期行為有實質修改，本outcome在下一次account1
      真實遇到「站在收藏頁面但佇列未在780秒內清空」這個情境之前維持RED；待真實排程重現後，核對修法是否
      真的讓佇列在780秒內清空（或至少讓(a)分支的完成訊號被正確觸發），並附當次的log行號與/或截圖佐證，
      不得僅憑「commit已套用」或「code review通過」宣稱本outcome完成。
    verification: >
      N/A分支：核對O2確為defer-only分支，或核對O2對PokeCard.py的diff只有註解／docstring／字串命名行
      變動、沒有任何非註解程式碼邏輯行變動（純命名/註解修正分支）。修改分支：核對是否有下一次真實排程
      的log/截圖佐證佇列在780秒內清空，佐證缺席則本outcome維持RED，不得宣稱完成。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 6
  enumeration: |
    (1) `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\PokeCard_2026-09-20_Log.txt` 第237-365行
        （涵蓋18:09:00-18:17:37，含18:09:32-18:17:31目標窗口）。用`grep -c`實際核對結果：
        `[pic_click][click_all] Clicked` = 40行（全部為`Clicked 2 of 2: 1780562428575.png`，用
        `grep -o "Clicked [0-9]* of [0-9]*" | sort -u`確認全窗口只有唯一一種數值組合`2 of 2`，從未出現
        `0 of 2`／`1 of 2`／任何非2的M值）；`ProcessFriendQueue fail`=6行（其中1行為18:09:31，屬於
        18:09:32窗口起點**之前**的前一次friend_click嘗試收尾，不計入本次窗口內的chunk數）；
        `run ProcessFriendQueue`=6行（同樣1行為18:09:00屬於前次嘗試）；`detect`=4行；`check`=14行。
        逐行核對chunk邊界後，**本次18:09:32-18:17:31窗口內實際完整跑了5個chunk**：
        18:09:46→18:11:21、18:11:23→18:12:53、18:12:55→18:14:25、18:14:27→18:15:57、18:15:59→18:17:30，
        每個chunk恰好8次`click_all`（5×8=40，與grep總數吻合），每個chunk結尾都落在(b)分支
        （`ProcessFriendQueue fail`，chunk上限到但佇列標記仍在），**沒有任何一個chunk落到(a)或(c)分支**。
        另外核對到`PokeCard.py`第1085-1086行：18:09:32進入`STATUS_FRIEND_CLICK`當下`fc_dragged_total`
        確實被歸零（見1085行），故本次窗口是從乾淨的0開始累加，5個chunk結束時`fc_dragged_total`理論上
        應為40（假設每次`region.exists(targetOffset,3)`成立就真的執行了`dragDrop()`並累加，此點由(6)
        進一步核對dragDrop本身有無失敗可能）。
    (2) `PokeCard.py`797-850行逐行核對：guard①(804-805行，backtitle_ok為False時靜默回傳False)、
        guard②(806-816行，30秒`region.exists`重新確認頁面，找不到才呼叫`BackTitle`)、冪等捲動
        (817-823行)、chunk迴圈(826-844行，8次迭代)、分支(a)(833-837行)/(b)(847-850行，函式尾端
        `return False`)/(c)(838-843行)/(d)(809-816行)。程式碼現狀與Contract objective引用的行為描述
        一致，沒有發現程式碼本身跟既有註解描述不符之處。
    (3a) `plans/pokecard-friendclick-dailyget-state-precision-redesign/pokecard-friendclick-dailyget-state-precision-redesign.md`
        Evidence「模擬走查範例2」原文（Contract Evidence段落，逐字引用）：「冪等捲動重跑（先捲回頂部、
        再捲固定5格，回到跟chunk1開始時相同的相對捲動位置——但因為chunk1已經把8筆項目實際拖走，遊戲
        清單本身內容已經變短，捲到同樣的相對位置現在看到的是『空清單』畫面，不是重複看到已處理過的
        項目）」。**這段推理的前提是「dragDrop()會讓項目從清單永久消失、清單本身變短」**——這個前提對
        「好友申請清單」（接受/拒絕後項目從清單移除）成立，但對(4)已確認的「朋友的收藏」（按讚+滑動
        的收藏展示牆）**不必然成立**：按讚一個收藏項目通常不會讓該項目從收藏牆上消失，因此「捲到同樣
        位置現在看到空清單」這個具體推論在收藏牆UI下的成立與否，無法單從程式碼/文件推論確定
        （見下方候選解釋F2/F5，需要現場查證）。
    (3b) `plans/pokecard-friendclick-cross-account-starvation-root-fix/pokecard-friendclick-cross-account-starvation-root-fix.md`
        F4/F5核對：這兩項討論的是「捲動位置語意本身若不冪等會導致假陽性完成/假陽性卡住」這個獨立於
        (3a)的風險（即使清單性質判斷正確，捲動疊加本身仍可能出錯），跟(3a)「清單是否真的會變短」是
        兩個不同層次的問題，本次核對確認兩者未被本次任何一份文件混為一談，維持分開陳述。
    (4) 已用Read工具直接開啟核對（本次僅重申先前查證結論，不重複開檔）：`1780562428575.png`確認為
        「讚」（thumbs-up like）按鈕圖示；`1780562135525.png`確認為「朋友的收藏」文字標籤。
    (5) 830行`dragDrop(Pattern("1780562135525.png").targetOffset(344,403), Pattern("1780562135525.png").targetOffset(75,402))`：
        位移量dx=75-344=-269、dy=402-403=-1，幾何上是**近乎純水平（向左）的拖曳/滑動手勢**，垂直分量
        可忽略。相對地，817-823行的`wheel(WHEEL_UP,20)`+`wheel(WHEEL_DOWN,5)`是**垂直捲動**手勢。兩者
        方向正交，核對後**沒有發現這兩個手勢作用於同一組座標軸**的證據——830行的水平拖曳更符合
        「卡片式收藏牆逐張向旁滑開」的互動方式，817-823行的垂直捲動則像是延續舊「好友申請清單」設計
        遺留下來、對現在的收藏牆UI而言**用途未經證實**（可能仍有效、可能是對牆面某個不相干元素的
        無效操作、也可能誤觸其他UI）——此點無法純靠程式碼判定，歸入候選解釋F2/F5，需現場查證。
    (6) `libs/common.py`第495-542行`ExistDragDropRandom(pic1, sec, pic2, similar=0.9)`：先對pic1/pic2
        個別呼叫`exists(pic, sec)`取得`Location`，若任一方找不到則`return False`（511-521行）；找到
        兩者後才用解析出的具體`Location`座標呼叫`dragDrop(start, end)`（524-536行）；整段函式包在
        `try/except FindFailed`（503行、540-542行）。對照`_process_friend_queue()`第830行：**直接把
        兩個`Pattern`物件傳給`dragDrop()`**（不是先解析出`Location`），且**外層完全沒有try/except**。
        SikuliX的`dragDrop(Pattern, Pattern)`內部會對兩個Pattern各自呼叫一次隱含的`find()`（使用
        `Settings.AutoWaitTimeout`當作等待秒數，此codebase未見對此設定值的覆寫），任一次find失敗會
        丟出`FindFailed`例外。核對呼叫鏈：`Game_run()`第1312行`handler(account_name, acc)`、
        `common.py`第742-769行`run_flow()`第766行`step["action"]()`、直到830行`dragDrop()`本身，
        **全程沒有任何一層try/except**——若某次830行第二個Pattern的內部搜尋失敗，`FindFailed`會一路
        往上傳，導致整個`Game_run()`的`while True`主迴圈中斷，**同時影響account1與account2**（不只
        當下正在執行的帳號）。
  findings:
    - id: F1
      location: "PokeCard_2026-09-20_Log.txt 237-365行；PokeCard.py 826-844行"
      issue: >
        本次18:09:32-18:17:31窗口內，`_process_friend_queue()`完整跑了5個chunk、共40次
        `click_all`+`dragDrop()`循環，`Clicked N of M`的N/M數值全程恆定為「2 of 2」，從未變化，
        每個chunk都落在(b)分支（尚未完成，繼續下個chunk），從未觸發(a)（清空完成）或(c)（真的卡住）。
        這是描述性事實，本身不是「原因」，是後續F2/F5要解釋的核心症狀。
      disposition: accept
    - id: F2
      location: "pokecard-friendclick-dailyget-state-precision-redesign Evidence「模擬走查範例2」；PokeCard.py 817-823行"
      issue: >
        既有chunk化設計的「冪等捲動每次回到同一相對位置」這個機制，其正確性明確建立在「dragDrop()會
        讓項目從清單永久消失、清單變短」這個假設上；(4)已確認實際UI是「朋友的收藏」（按讚展示牆），
        按讚通常不會讓項目從牆上消失——這個原始假設現在有理由被懷疑不成立，但「懷疑不成立」跟「確認
        導致本次卡住」中間還缺一個環節：**捲動後每個chunk看到的是不是SAME 2個已經處理過的項目**這件
        事無法單從log（log只記錄按讚次數，不記錄按到的是誰／哪張卡）判斷，也無法單從程式碼判斷（不
        知道捲動20格vs牆面實際內容高度的關係）。證據等級：假設本身動搖=B級；假設動搖是否為本次卡住
        的真因=C級（需現場查證：例如比對捲動前後截圖裡的具體卡片/使用者名稱是否重複）。
      disposition: defer
    - id: F3
      location: "PokeCard_2026-09-20_Log.txt 237-365行"
      issue: >
        「dragDrop()卡死不返回」（源自今天稍早`todo-remote-screen-frozen-card-detail-view.md`長按卡牌
        事故的懷疑）**在本次18:09:32-18:17:31事故裡明確排除**：40次循環在8分鐘內以穩定約10秒/次的
        節奏持續進行、log書寫從未中斷、5次chunk邊界的狀態轉換（重新導覽、重新確認頁面）都正常完成，
        這個模式與「某一次dragDrop()呼叫卡住不返回」不符——真正卡住不返回會讓log在卡住那一行之後
        完全沉默，而不是持續穩定輸出到780秒逾時為止。`FRIEND_CLICK_TIMEOUT`作為最後防線，在本次事故
        裡是正確地因為「佇列真的沒有在780秒內清空」而觸發，不是因為某次呼叫卡死才觸發。證據等級A
        （直接log時序佐證）。
      disposition: accept
    - id: F4
      location: "PokeCard.py 830行；libs/common.py 495-542行；PokeCard.py 1297-1330行、742-769行"
      issue: >
        830行`dragDrop(Pattern, Pattern)`直接呼叫、無try/except包裹，跟本codebase自己在
        `ExistDragDropRandom()`建立的「先exists()解析Location、find失敗回傳False、整段try/except
        FindFailed」安全模式不一致；`Game_run()`(1312行)、`run_flow()`(766行)兩層呼叫鏈上也都沒有
        try/except。這是一個真實存在、且經(6)查證確認的結構性脆弱點——若未來某次830行的Pattern搜尋
        真的失敗（例如頁面在`region.exists`確認之後、`dragDrop()`實際執行之前的極短暫時間內發生變化），
        會有未被捕捉的`FindFailed`讓整個`Game_run()`主迴圈中斷、影響兩個帳號，而不是像現有guard①②
        那樣被限制在單一帳號的單次呼叫內。**但這個風險不是本次18:09:32-18:17:31事故的成因**（F3已
        排除dragDrop卡死/失敗，本次全程40次dragDrop都正常完成，沒有任何一次觸發FindFailed）——這是
        (6)這個檢查點在排除F3假設的過程中，額外發現的一個獨立、範圍更廣的結構性風險，跟「佇列為什麼
        不清空」是兩個不同問題。證據等級B（程式碼推論，本次事故中未實際發生，比照方法論5不與F1/F2/F5
        混為一談，記為獨立finding、獨立成一個新todo項目，不在本Contract的O2範圍內修復——幫例外處理
        補try/except涉及「捕捉之後應該做什麼」這個需要獨立設計與審核的決定（例如要不要視同(d)分支呼叫
        BackTitle、要不要清空fc_dragged_total），不適合在一份範圍是「診斷佇列為何不清空」的Contract裡
        順手夾帶修改。
      disposition: accept
    - id: F5
      location: "PokeCard.py 817-823行、830行；1780562135525.png/1780562428575.png"
      issue: >
        「朋友的收藏」這個展示牆，其UI實際運作機制（(i)大但有限、40次還沒滑到底；(ii)冪等捲動重置
        導致每個chunk都重新看到同一批已按過讚的項目；(iii)本質上是會持續出現新內容或近乎無限捲動的
        展示牆，沒有會清空見底的終點）三者會產生完全相同的log外觀（穩定「2 of 2」、fc_dragged_total
        持續累加、從未觸發(a)分支），純靠現有log與程式碼**無法區分這三者**，也因此無法判斷817-823行
        垂直捲動手勢對這個已確認是水平滑動為主的UI到底有沒有實際作用（見(5)）。這是本次診斷的核心
        待決問題，證據等級C，需要現場即時查證（真人操作或另一次即時偵察）才能定案。
      disposition: defer
- outcome: O2
  evidence: |
    O1的5項finding中，disposition=fix：0項；disposition=accept：3項（F1描述性事實、F3已排除的假設、
    F4範圍外的獨立結構性風險）；disposition=defer：2項（F2、F5，皆為證據等級C，符合映射規則）。
    **本次不修改PokeCard.py。** 已將F4另立為獨立todo項目
    `project/repeatable/game-automation/pokecard/items/todo-dragdrop-uncaught-findfailed-crash-risk.md`
    （不在本Contract targets內修復，僅記錄+登記，比照方法論5「一個症狀一個獨立item」，避免跟本次
    「佇列為何不清空」的診斷結果混為一談）。`todo-friendclick-stuck-on-correct-page.md`已更新為具體
    的「下次現場查證清單」（F2/F5各自對應的觀察步驟與判讀依據），取代原本「待查證」的空泛字句，見該
    檔案「## 下次現場查證清單（取代原「待查證」）」段落。本次未發現可歸納進`sikulix-maintain-method`
    的通用新Pattern等級教訓（F2/F5的教訓仍侷限在這個特定函式的特定歷史假設，尚未達到「同類問題已出現
    第二次、值得沉澱成通則」的門檻），故未修改`sikulix-maintain-method`，targets中的條件式項目本次
    未觸及。
- outcome: O3
  evidence: |
    O2屬於「全數defer、未修改程式碼」分支，依statement判定本outcome為N/A。判定依據：核對本次執行
    未對`<DROPBOX-ROOT>\Game`下任何檔案做任何修改（僅新增/修改workflow-backup repo內
    的todo文件與本Contract檔案本身），O2 evidence已如上述明確記錄0項fix。

