# TODO — account1 卡在 `friend_click()`，逾時當下確認站在正確頁面（不是飄到非預期畫面，2026-09-20發現）

## 現況

2026-09-20 17:35:33 啟動的第3輪`RunSelfPVP`，account1 於 18:17:31 觸發`friend_click timeout -> STATUS_EXIT`（`FRIEND_CLICK_TIMEOUT`780秒）。即時診斷截圖（`181731_account1FCStuck.png`）顯示：**account1確實停在「他人的收藏」頁面**（畫面上看得到好友清單「BrunoCl 333」「Forever Eevee」「好空虛的人」「林橋」等，版面正常）。

## 跟今天稍早那次「長按卡牌」事故的關鍵差異

同一天稍早（16:00左右）記錄的[todo-remote-screen-frozen-card-detail-view.md](todo-remote-screen-frozen-card-detail-view.md)是「畫面飄到完全非預期的地方」（卡片預覽/長按提示畫面）——這正是`plans/pokecard-friendclick-collection-page-split/`那份Contract想補強偵測能力的情境。**這次不是同一種情況**：account1這次明確站在正確的收藏頁面上，log裡也看到`detect EnterOthersCollectionPage`正常被偵測到（代表新的PAGE-based state設計有正確運作、resume-skip機制也如預期生效）。也就是說，**這次的卡住不是「飄到非預期頁面」，而是「站在正確頁面上，但佇列處理沒有在時間內完成」**——這是一個新的、獨立的卡點型態，`pokecard-friendclick-collection-page-split`那份Contract的設計範圍不涵蓋這種情況（那份Contract明確定位為「偵測非預期頁面」，不是「加速/修復佇列處理本身」）。

## 待查證（尚未確認，不是結論）

1. 佇列處理沒有在780秒內完成，是因為佇列裡真的有很多好友請求要處理（`FRIEND_CLICK_CHUNK_SIZE=8`分段化後，若佇列項目數量夠多，理論上多輪chunk加總耗時可能逼近甚至超過780秒），還是`dragDrop()`或其他步驟卡在某個子環節沒有真正推進（重演稍早懷疑的`dragDrop()`卡住不返回情境）？兩者都會呈現「畫面停在收藏頁面、log沒有新進度」的外觀，需要更精確的log時序（例如`fc_dragged_total`累計次數的變化）才能區分。
2. 若確實是佇列項目數量過多、chunk化後總耗時單純變長，這代表`FRIEND_CLICK_TIMEOUT`（780秒）可能不再是足夠的預算——但這條路徑（調高timeout）正是使用者一路要求優先避免的方向，需要先有量測數據支持才能考慮，不能直接假設。

## 補充查證（2026-09-20 稍後）：確認迴圈本身持續有在動作，不是卡死不返回

核對Detail log（18:09:32-18:17:31整個逾時窗口），`common.pic_click("1780562428575.png", method="click_all")`這行**每隔約10秒穩定輸出一次「Clicked 2 of 2」，橫跨整整8分鐘、5-6輪chunk週期，從未間斷**——代表`dragDrop()`那一步（本身不寫log，只能用這個間接訊號推論）很可能每次都真的有被呼叫到、`fc_dragged_total`持續在累加，**不是卡死不返回**，腳本明顯還在正常運作、只是佇列一直沒有清空。

**核對兩張樣板圖的實際內容，修正了對這個函式在做什麼的理解**：`1780562428575.png`是一個**「讚」（thumbs-up like）按鈕圖示**，`1780562135525.png`是**「朋友的收藏」文字標籤**——這代表`_process_friend_queue()`實際上是在**逐一瀏覽「朋友的收藏」這個牌組展示牆、對每個項目按讚、然後拖曳/滑動到下一個**，根本不是原本命名（`friend_click`/`ProcessFriendQueue`）暗示的「好友申請清單」！畫面每次都穩定顯示「2 of 2」可讚項目，`dragDrop()`那個拖曳動作看起來像是「滑到下一批」的手勢。

這帶出一個新的、更根本的可能性：**這個「朋友的收藏」牆本身可能是一個持續有新內容或近乎無限捲動的展示牆（不是一個會清空見底的有限佇列）**，若真是如此，現有(a)分支「找不到下一個項目才視為佇列清空」這個終止條件可能永遠不會被觸發——不是`dragDrop()`卡住，是**這個迴圈的「何時算做完」判準本身可能有問題**，跟稀有卡片促銷包裹（[todo-mail-receive-unswipeable-promo-pack.md](todo-mail-receive-unswipeable-promo-pack.md)）不同類，但都是「既有完成判準假設可能已經對不上實際遊戲UI」這個更大類別下的具體案例。

**待查證**：這個「朋友的收藏」牆實際上有沒有明確的終點（例如滑到底會出現「沒有更多了」之類的畫面標記），或者本質上就是可以無限捲動/會持續出現新內容——這需要真人操作或另一次即時偵察才能確認，純看log無法判斷。

## 下次現場查證清單（取代原「待查證」，來自`plans/pokecard-friendclick-collection-wall-stall-diagnosis`診斷結論）

窮盡靜態證據（log精確計數、程式碼、既有Contract假設推導、樣板圖內容、dragDrop() SikuliX語意）後確認：本次18:09:32-18:17:31事故裡，account1恰好完整跑了5個chunk（40次按讚+拖曳循環），`Clicked N of M`全程恆定「2 of 2」從未變化，`dragDrop()`本身已排除卡死/失敗（見對應Contract F3，40次全部正常完成，log全程無中斷）。真正的開放問題縮小到：**這個「朋友的收藏」牆的實際UI機制是三選一，且純靠log/程式碼無法區分**：

1. **大但有限**：牆面項目數遠超40個，滑到底之前本來就需要更長時間。
2. **冪等捲動與收藏牆機制不匹配**：既有chunk化設計（`pokecard-friendclick-dailyget-state-precision-redesign`）的「捲回頂部再捲固定量」假設清單會因為dragDrop而變短，這個假設是針對「好友申請清單」寫的；但已確認實際UI是「收藏牆按讚」，按讚不會讓項目消失，每個chunk的捲動重置可能導致重複看到同一批已處理過的項目。
3. **本質無限/持續有新內容**：展示牆本身會不斷補充新內容，沒有邏輯上的終點。

**下次真人操作或即時偵察時，具體要做**：
- 進入「他人的收藏」頁面後，先截圖記錄畫面上可見的具體項目（例如卡片圖案、使用者名稱），再讓一個完整chunk（8次按讚+拖曳，約90秒）跑完後再截圖比對。
  - 若兩次畫面顯示**完全相同的項目**（同樣的使用者名稱/卡片）→ 指向第2種可能，修法方向是改掉「每個chunk都捲回頂部」這個設計，改成累積式捲動或改用視覺去重判斷。
  - 若兩次畫面顯示**不同的項目**→ 排除第2種可能，接著持續觀察是否在合理時間內出現「沒有更多了」之類的終點畫面標記。
    - 若最終出現終點畫面 → 指向第1種可能，修法方向可能是評估`FRIEND_CLICK_TIMEOUT`是否足夠（需先有量測數據，不能直接調高秒數）。
    - 若持續很長時間都沒有終點、內容看起來會一直補充 → 指向第3種可能，這種情況下「找不到下一個項目才算清空」這個完成判準本身需要重新設計（例如改用「累計已處理數量達到某個上限」或「連續N次看到重複項目」這類跟時間無關的終止條件，需要另開Contract設計並走QA審核，不是本次可以單方面決定的事）。

另有一個**跟本次事故無直接因果關係、但查證過程中發現的獨立結構性風險**：830行`dragDrop()`呼叫沒有try/except保護，理論上可能讓整個`Game_run()`當機（影響兩個帳號），已另立`todo-dragdrop-uncaught-findfailed-crash-risk.md`追蹤，不在此項目範圍內處理。

## 2026-09-20 20:56 第4次重演：新增一項對F2假設不利的直接證據

同一份Detail log（20:38-20:56區間）：這次**account1與account2在同一輪RunSelfPVP裡都各自觸發`friend_click timeout -> STATUS_EXIT`**（account1 20:53:24、account2 20:56:19），兩者皆確認`detect EnterOthersCollectionPage`正常（站在正確頁面），觸發`RebootRemote()`（20:56:21-24，今天第4次同類重開機）。

**新資訊，跟先前18:09-18:17窗口的觀察不一致，需要記錄**：這次`Clicked N of M`**不是**恆定的「2 of 2」——account1的三個連續chunk（20:39:11/20:40:43/20:42:24起）仍然是穩定「2 of 2」，但account2的chunk（20:44:09起）卻是「6 of 6」「5 of 5」「6 of 6」交替出現，account1稍後的chunk（20:46:59起）又變成「6 of 6」「6 of 6」「5 of 5」「6 of 6」，最後一個chunk（20:50:31起）出現「8 of 8」「7 of 7」，20:53:26起的chunk穩定「6 of 6」。**同一個「收藏牆」機制在不同時間點/不同帳號會顯示不同的可讚項目數，不是一個永遠固定的數字**。

這對現況的F2候選解釋（「冪等捲動每次都顯示同一批固定不變的少量項目」）是一項**不利**的新證據——如果真是每次都捲回去看到一模一樣的靜態內容，數字應該像account1早上那次一樣恆定不變，而不是在2/5/6/7/8之間變動。比較支持F5的(i)或(iii)（牆面內容本身有變化，不是死板重播同一批），但這仍然只是log層級的間接推論（不知道是同一批項目數量變動、還是真的換了不同項目），**沒有推翻F5仍需現場查證才能定案的結論，只是讓「單純是冪等捲動bug」這個解釋的可能性下降**。下次現場查證時，除了原訂的「比對chunk前後項目是否重複」，也應該一併記錄「可讚項目數本身在不同chunk/不同帳號之間是否本來就會自然變動」這個現象，這可能單純是遊戲UI設計如此（不同時間查看collection看到的張數本就不同），不代表bug。

## 2026-09-20 21:2x 使用者即時真人觀察：確認畫面上沒有下滑也沒有左滑，純粹在原地重複按讚（關鍵新證據，證據等級A）

使用者本人即時盯著遠端畫面觀察後回報：**這次執行期間，畫面上沒有出現下滑（817-823行`wheel(WHEEL_UP,20)`+`wheel(WHEEL_DOWN,5)`）、也沒有出現左滑（830行`dragDrop()`）這兩個動作**，程式只是在同一批可見項目上重複按讚（呼應同一時段log顯示的「Clicked N of N」持續but無變化/緩慢變化），使用者判斷這是「在做白工」，已手動關閉SikuliX process（對應前面查到的21:20:16之後log完全沉默、java process消失——**現在確認這不是崩潰，是使用者主動關閉的**，先前懷疑的「830行dragDrop()未捕捉例外導致當機」推測就此排除，不是本次process消失的真正原因）。

**這是本項目累積至今最關鍵的一手證據**，直接回答了先前「下次現場查證清單」要問的核心問題，且比原訂的「比對截圖項目是否重複」更進一步——**不是「捲動/拖曳有執行、但看到同樣的內容」（F2原始假設），而是「捲動/拖曳這兩個動作本身在畫面上根本沒有發生」**。這跟(6)已查證的「程式碼有執行到817-830行、且沒有拋出例外」（log持續穩定寫入`click_all`、process直到使用者手動關閉前都還活著）放在一起看，代表：**`wheel()`/`dragDrop()`這兩行SikuliX呼叫本身有被執行到，但沒有在遠端畫面上產生任何可觀察到的效果**。這排除了F2/F5原本鎖定的「牆面內容/捲動位置語意」這個層次的問題，把懷疑方向轉移到**輸入事件有沒有真的送達遠端裝置**這個更底層的問題——跟今天稍早[todo-remote-screen-frozen-card-detail-view.md](todo-remote-screen-frozen-card-detail-view.md)記錄的「遠端畫面疑似凍結/CRD連線異常」是同一個懷疑方向，但**兩者是不同時段的個別觀察，尚未有證據證明是同一次連線異常事件延續，不能未經查證就合併成同一個根因**（比照方法論5）。

**待查證（新，取代原本三選一框架，已被這次觀察大幅限縮範圍）**：
1. 這次`wheel()`/`dragDrop()`「有執行但沒效果」，是SikuliX對遠端裝置的滑鼠/鍵盤事件模擬本身失效（例如CRD視窗焦點不在遊戲畫面上、或座標系統跟遠端解析度對不齊），還是遠端裝置畫面本身處於某種不接受手勢輸入的狀態（例如彈出了看不見/沒被辨識的系統對話框蓋住互動層）？純靠log無法判斷，需要下次即時發生時，直接檢查CRD連線焦點狀態＋比對`wheel`/`dragDrop`呼叫當下的即時螢幕截圖。
2. 這個「輸入送不到位」的問題是不是本次事故從頭到尾都存在（意味著今天所有friend_click卡住事故，包含18:xx跟20:xx兩輪，可能從一開始就是同一個輸入層問題，而不是先前以為的佇列/捲動邏輯問題），還是只發生在使用者這次觀察到的21:xx這個時間點（意味著是這個時間點才發生的新狀況，例如CRD連線在這之後才劣化）？這個問題本身也需要現場查證才能回答，不能直接假設涵蓋範圍。

## 2026-09-21 00:4x 第二次連續重現：同一症狀立即再現（升級為可重現問題，不是單次偶發）

使用者重新啟動process後，**立即在下一次friend_click()嘗試裡再次觀察到完全相同的症狀**（依舊沒有下滑、依舊沒有左滑、依舊在原地重複按讚做白工），已再次手動關閉。對應log：00:38-00:42時段，account1/account2同輪再次雙雙觸發`friend_click timeout`（`Clicked 4 of 4`全程穩定不變），00:42:35再次觸發`RebootRemote()`（今天第5次同類重開機，含跨日到00:42這次）。

**這把上面第(2)點的待查證問題部分回答了**：問題**不是單次偶發**，是重啟後立即、可靠地重現，代表這不是一次性的CRD連線瞬斷，比較像是一個**持續存在、尚未自行恢復的狀態**（連線品質持續劣化、或某個持續存在的畫面/焦點障礙）。第(1)點（究竟是輸入模擬失效、還是遠端畫面本身有東西擋住互動層）仍然需要直接查看當下畫面/連線狀態才能確定，光靠log的可重現性本身無法回答「是哪一層」，只能確認「這不是碰運氣的偶發，值得優先處理」。

## 2026-09-21 21:41-22:00：FLOW結構bug修復後重新觀察，隊列timeout本身依然存在（跟結構bug是兩個獨立問題）

背景：同一天稍早`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`把`friend_click()`
換頁FLOW改寫成terse風格時，中途一度引入真正的迴圈regression（method="find"誤用、多餘guard、
一度誤合併成單一state，三輪修正見該Contract Evidence），跟這裡記錄的原始「佇列780秒內不清空」
問題是**不同的bug**，已在該Contract修完。修完後這次21:41-22:00重新觀察：

- **結構性bug確認已修復**：log顯示`EnterFriendListEntry`/`EnterOthersCollectionPage`兩步各自正確
  運作（`[pic_click][find] Found: 1780840242900.png`／`1780562135525.png`都正常找到），中途一次
  真實導覽失敗（21:41:50 `Not Found: 1780562135525.png`→`EnterOthersCollectionPage fail`）也正確
  觸發`recover()`並繼續，沒有卡死循環。
- **`click_all`的「N of N」數字這次明顯會變動**（今天整個log分布：8of8×21、4of4×20、7of7×18、
  6of6×9、2of2×9、3of3×8），不是9/20那次觀察到的恆定「2 of 2」——但**佇列依然在780秒內沒有清空**，
  account1（21:44:58進入→22:00:51逾時）、account2（21:47:48進入→22:00:54逾時）雙雙觸發
  `friend_click timeout -> STATUS_EXIT`，`RunSelfPVP`仍然「daily_reward NOT locked」。
- **結論**：這確認了原本記錄的F2/F5開放問題（收藏牆機制三選一：大但有限／冪等捲動不匹配／本質無限）
  依然沒有解決，今天的FLOW結構修復只解決了「會不會卡死循環」，沒有解決「佇列能不能在780秒內處理完」
  這個更根本的問題——兩者是獨立問題，不能因為結構bug修好了就誤以為根因也一起解決了。

## 2026-09-21 22:xx `plans/pokecard-friendclick-queue-drain-live-evidence-refresh`：精確帳號歸屬量化，排除F2最強版本但無法進一步定案

用chunk邊界的帳號標記行重新精確歸屬（`click_all`本身不含帳號標記，粗略時間範圍grep會把兩帳號交錯的
chunk混算——這個陷阱這次被QA計畫審核抓到並修正methodology）今晚21:41-22:00窗口：

- **account1總計118**（3個chunk、24次迭代）：前兩個chunk（21:42:01、21:44:59起）N值穩定在2-4，
  第三個chunk（21:52:22起）N值突然穩定在7-8。
- **account2總計122**（2個chunk、16次迭代）：兩個chunk（21:48:06、21:56:41起）N值都穩定在7-8。

**能排除的**：跟09-20那次「40次迭代恆定2 of 2、從未變化」相比，這次證實N值確實會隨時間/chunk改變，
排除了「系統結構上就是每次固定只顯示2個項目」這個F2的最強版本。

**不能排除的**：account1自己內部從低N（2-4）到高N（7-8）的規律轉換，同樣可以用「冪等捲動把畫面帶到
同一個固定池子的不同區段」解釋（弱化版F2），不是只有「牆面內容本身持續變化」才能解釋。F2弱化版／
F5(i)大但有限／F5(iii)本質無限三者權重沒有被這批證據明確調整，仍然三足鼎立。

**下次現場查證新增待辦**：除了原訂「比對chunk前後項目是否重複」，這次特別要留意**chunk邊界前後的
畫面內容是否真的改變**（呼應account1這次觀察到的低N→高N轉換）——如果現場觀察到「捲動後只是移到
同一批內容的不同部分」，直接證實弱化版F2；如果「捲動後看到全新的項目」，才能真正排除F2、聚焦到
F5(i)/F5(iii)的區分（是否會出現終點畫面）。

## 2026-09-21 09:56 再次重演（跨日，第6次同款逾時）

同一晚稍後又一輪`RunSelfPVP`：account1（09:56:07）、account2（09:56:10）再次雙雙觸發
`friend_click timeout -> STATUS_EXIT`，`daily_reward NOT locked`，觸發`RebootRemote()`
（09:56:16）。log核對：FLOW結構（`current stage = EnterOthersCollectionPage`resume-skip正常運作）
與click_all的N值變動模式（6~8）跟前一次觀察一致，**沒有新的質性差異**，純粹是同一個已定案為「待現場
查證」問題的又一次重現，不重複展開分析。純記錄此次發生時間，強化「這是持續性、每輪必發生」的既有
結論，不代表有新進展。

## 2026-09-22 15:06-15:12 即時截圖蒐證（第7次重演，首次有即時screenshot而非事後log推論）

`/project-run`（Tier-1）執行前置暫停期間，PokeCard剛好正在跑，log/screen live監控時當場逮到account2卡住：

- 15:06:33 account2進入`friend_click`，15:06:34 `check ProcessFriendQueue`（detect_stage()的reverse-scan第一項，恆為`lambda: False`）。
- 之後**5分42秒**（到15:12:16為止，持續核對中）detail log**完全沒有任何新行**——不只沒有`run ProcessFriendQueue`，連照理應該緊接著出現的`check EnterOthersCollectionPage`都沒出現。這跟09-20那次「40次迭代`Clicked 2 of 2`每10秒穩定輸出、從未間斷」的訊號模式**明顯不同**——這次是完全靜默，不是「迴圈在跑但佇列不清空」。
- 15:09:30與15:11:53兩次截圖（間隔2分23秒）：account2畫面**逐像素完全相同**——停在「他人的收藏」頁面，可見「Norman」（讚2,085）、「普林斯先生」（讚~27xx）等具體項目，畫面工整、無錯誤彈窗、無「長按卡牌」提示、無廣告蓋版。account1同時顯示PVP對戰模式選擇畫面（「與他人對戰」/「級別對戰賽」/「私人對戰賽」/「隨機對戰賽」），跟log說account1剛結束一輪`friend_click`不完全對得上（account1應該還在friend_click鏈路上，卻顯示PVP畫面）——這點還沒查證，可能是battle循環（`win_target`未達成前的enter→battle→battle_end迴圈）跟friend_click交錯執行造成，不是矛盾，只是尚未逐行核對account1這段log。

**新增的問題定位訊號**：這次的靜默發生在「進入`friend_click`狀態」與「`EnterOthersCollectionPage`的check被記錄」之間——比先前所有案例卡住的位置都更早（先前案例都是佇列迴圈本身`Clicked N of N`跑得動但清不空佇列；這次連第一個`region.exists()`check都沒有log出結果）。若`detect_stage()`的check-scan真的是逐項同步記錄（每查一個step的check就寫一行log），這代表卡點可能在`region.exists("1780562135525.png", 0)`這個呼叫本身沒有返回——但這是純SikuliX/Java層級的呼叫，理論上`wait=0`的`exists()`應該是毫秒級的畫面比對，不應該卡住；也可能是log寫入本身被什麼東西delay了（不太像，因為前後其他帳號的log都正常即時寫入）。這個新訊號**跟F2/F5(i)/F5(iii)三個既有假設都不直接對應**（三者都預設是佇列迴圈本身跑得動、只是清不空/清得慢），需要在下次重演時，用`game-sikulix-run-validate`§B-4等級的細粒度debug（不只是截圖，需要能看到`detect_stage()`每個check的即時結果）才能進一步定位，純screenshot只能確認「畫面正常、沒有異常彈窗」，無法看到卡在哪一行程式碼。

**待確認**：這次是否最終會在`FRIEND_CLICK_TIMEOUT`(780秒，預估15:19:33前後)自行逾時，或在那之前自行恢復——待觀察，結果待補。

## 待裁示

這是今天第3次獨立觀察到的卡點型態，跟同一天的「長按卡牌」畫面與account2的「daily_get空白畫面」（見[done-dailyget-blank-screen-app-reload.md](done-dailyget-blank-screen-app-reload.md)）是三個獨立問題，不合併討論。截至09-22 15:12，FLOW結構bug已修復，但佇列780秒逾時的根本問題已連續7次重現、依然是「待現場查證」狀態，尚未真正解決。09-22這次即時截圖首度證實畫面本身完全正常（不是飄到錯誤頁面），卡點訊號比先前紀錄的都更早（連第一個PAGE check都沒有結果），純screenshot已經榨不出更多資訊，下一步需要更細粒度的即時debug（log等級或code層級），不是再多截幾張圖就能推進。是否要投入`/project-run`調查、或使用者想先自行檢查CRD連線/畫面狀態，待使用者裁示。

## 2026-09-22 後續：即時查到的3個具體發現（都已直接驗證，不是推測）

### 發現1：使用者當天稍晚把`friend_click()`整個FLOW重寫成4步，新設計本身帶了一個已知反模式的bug，已修正

14:16:30 使用者把FLOW從3步（`ProcessFriendQueue`唯一一步check恆為`lambda:False`）改成4步，拆成`_dropdown_page`（重置捲動，check=讚數按鈕>2）+`_process_friend_queue`（loop 3次拖曳，新增`fc_dragged_total>40`強制結束）。新版第4步**沒有寫`check`欄位**，且跟第3步**同名**都叫`ProcessFriendQueue`。

重新讀`libs/common.py`的`detect_stage()`實際邏輯（不是憑記憶）：
```python
checker = step.get("check", step["action"])  # 沒check就退回用action本身當check
```
沒有`check`的step，`detect_stage()`在「只是想確認現在跑到哪」的reverse-scan階段就會**真的完整執行一次`_process_friend_queue()`**（含hover/wheel/dragDrop，這些都不寫log）——這正是`sikulix-maintain-method`已經記過的「方法論2：check-fallback雙重呼叫陷阱」，這次是使用者自己在移除guard/重寫時又踩了一次。

**直接在活生生的log裡抓到證據**（15:22:00→15:22:30，兩行`check ProcessFriendQueue`中間隔了30秒、完全沒有其他log）：這30秒就是`_process_friend_queue()`被當作check悄悄執行一次的時間。這個bug目前觀察到的後果是每輪多花~30秒，還沒導致真正鎖死（重啟後的幾輪都有正常跑完、帳號有交替）。

**已修復**：在使用者要求下，於第4步補回`"check": lambda: False,`（跟這個codebase自己一路以來、包含我先前commit過的3步版本一致的既有寫法——「同一頁面、純執行動作」的step本來就該用`lambda:False`，不該留空). **這次修復尚未commit**（整個4步重寫本身也還沒進git history，兩者疊在一起沒辦法切開單獨commit，待使用者決定是否要一起commit）。

### 發現2：使用者已經把`FRIEND_CLICK_TIMEOUT`整個機制拿掉了（不是我做的，使用者自己動手，已生效）

`handle_friend_click()`裡原本「13分鐘沒完成就`STATUS_EXIT`」那段判斷已經被使用者整段刪除，`FRIEND_CLICK_TIMEOUT`常數定義本身也已經不存在。**這個異動尚未commit**。

有了這個異動之後的真實觀察（09-22 17:53:47啟動的那輪`RunSelfPVP`）：
- account1從進入friend_click到轉入daily_get，花了**25分45秒**。
- account2花了**43分25秒**。
- 兩者都遠超過原本13分鐘的門檻，如果timeout還在，這兩次都會被強制中斷、daily_reward永遠鎖不上——**這輪最終daily_reward有成功鎖上、`RunPool(limit)`後續也正常完成**，是今天唯一一次完整走完整條每日鏈路的紀錄。

這對F2弱化版/F5(i)大但有限/F5(iii)本質無限三個假設有實質推進：**排除了「本質無限、永遠不會結束」的最強版本**——佇列確實會在有限時間內清空，只是這個「有限時間」可能長達40分鐘以上，遠超過原本假設的13分鐘量級。F5(i)（大但有限）目前是三者裡最有支持證據的一個，F2弱化版（冪等捲動導致重複瀏覽）跟F5(iii)最強版本一樣還沒被排除，但F5(iii)已經被這次證據大幅削弱。

### 發現3：friend_click卡住不只是「等很久」，已經確認過至少一次真的造成當日任務完全沒做成、還多燒一次重開機

09-22 17:01:39/17:01:42，account1與account2同時撞上（當時還存在的）`FRIEND_CLICK_TIMEOUT`，daily_reward沒鎖上，觸發`utility.RebootRemote()`，重開機流程本身燒了約5.5分鐘（`RunCMD cmd: C:\Tools\Reboot.bat`到`EnterGame Reboot.bat`中間17:01:49→17:07:17）。這證實友click卡住的代價不只是「這輪daily任務比較晚做完」，在timeout還生效的舊設計下，是會直接造成**當天任務目標沒達成+額外觸發一次不必要的重開機**，不是單純的效能問題。

### 尚未解決的核心問題

即使有了以上3個發現，**F2弱化版跟F5(i)/F5(iii)哪個是根因，依然沒有定案**——這次25-43分鐘的完成只證明「有限時間內能清空」，沒有直接證據判斷是「清單真的很大」還是「冪等捲動繞了很多重複路徑才巧合清空」。下次要推進，需要在一次chunk前後截圖比對具體項目內容是否重複（[前面小節](#下次現場查證清單取代原待查證來自plans-pokecard-friendclick-collection-wall-stall-diagnosis診斷結論)已經寫過的查證清單依然有效，還沒執行過）。

## 2026-09-23：account1改在daily_get卡住（不是friend_click），但可能是同一個根因家族的下游效應

09-23 15:31:16-15:44:50，account1改在`daily_get()`卡住13分34秒後撞`SECONDARY_TIMEOUT`（見[done-dailyget-blank-screen-app-reload.md](done-dailyget-blank-screen-app-reload.md)「2026-09-23 15:44:50 第2次重演」章節，有即時截圖）。這不是friend_click本身的問題，記在對應todo，這裡只做交叉引用——但因為`FRIEND_CLICK_TIMEOUT`已被拿掉、`SECONDARY_TIMEOUT`(daily_get/daily_reward/mail_receive共用)還在，未來若friend_click本身變成不會逾時、卡住的位置可能會轉移到鏈路後段的daily_get/daily_reward/mail_receive——這是純粹的觀察，沒有直接證據證明兩者有因果關係，不假設。

## 2026-10-02 量測（RunSelfPVP完成後的friend_click階段）

主log時間線：account2自17:41:54起進入friend_click，至18:07:45切到daily_get（約26分鐘）；account1自17:46:56起，至18:33:29切到daily_get（約47分鐘）。兩帳號全程交錯輪詢（每輪約65秒），未觸發`SECONDARY_TIMEOUT`。這是整輪daily鏈中單段最長的耗時，與先前記錄的「佇列780秒不清空」是同一量級現象；本次沒有新增證據，純量測記錄。

## 2026-10-04 量測（遊戲日10-03 這輪 RunSelfPVP，win_count 開始即為5/5）

account1 friend_click 10:33:02→10:56:02（約23分），account2 10:36:33→11:16:24（約40分）；兩帳號交錯輪詢，未觸發 `SECONDARY_TIMEOUT`，之後 daily_get／daily_reward／mail_receive 均完成，11:29:02 `daily_reward` 鎖上。與前幾日同量級，無新證據，純量測記錄。

## 2026-10-06 量測（遊戲日10-05 第4輪，16:15 起；RunSelfPVP 5 勝於 17:10:16 達成）

account2 friend_click 17:11:25→17:39:14 切到 daily_get（約28分），account1 17:14:05→18:02:53 切到 daily_get（約49分）；兩帳號交錯輪詢（每輪約65秒），未觸發 `SECONDARY_TIMEOUT`，之後 daily_get／daily_reward／mail_receive 完成，18:08:59 `daily_reward` 鎖上。detail log 當日 `ProcessFriendQueue fail` 共 42 次（只涵蓋這一輪；10-05 檔 3 輪合計 44 次）。friend_click 階段約占這輪總長（16:15:07→18:12:09，約117分）的 4 成，與 10-02（47分）、10-04（40分）同量級，純量測記錄，無新證據。`FRIEND_CLICK_TIMEOUT` 仍未恢復（見 [todo-friendclick-no-timeout-exit-breaks-secondary-invariant.md](todo-friendclick-no-timeout-exit-breaks-secondary-invariant.md)）；本輪 friend_click 最長 49 分未出口、最後自然結束。

## 追加（2026-10-23 B 輪 account2）
同上方 [todo-friendclick-no-timeout-exit-breaks-secondary-invariant.md](todo-friendclick-no-timeout-exit-breaks-secondary-invariant.md) 同日追加：10-23 B 輪 account2 在 riend_click／ProcessFriendQueue 停約 74 分鐘，三張截圖（22:04:53、22:07:13、22:31:43）皆為「他人的收藏」畫面。
**事實**：是否「畫面正確、樣板沒命中」（本項既有假設方向）沒有逐張比對樣板；只確認畫面三次相同。
**不能說**：是否同本項的成因；是否同 10-05「run 中途無聲結束」那種（[todo-run-ended-silently-mid-friendclick-2109.md](todo-run-ended-silently-mid-friendclick-2109.md)，那次沒有 Stop 記錄）。
**待裁示**：無新增；沿用既有。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §10

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 10-30～12-14 `friend_click timeout` 0 筆。最後發生日 09-20。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
