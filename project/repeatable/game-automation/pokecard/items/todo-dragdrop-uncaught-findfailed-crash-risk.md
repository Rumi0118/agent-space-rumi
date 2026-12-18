# TODO — `friend_click()`第830行`dragDrop(Pattern,Pattern)`無try/except，理論上可讓整個`Game_run()`當機（2026-09-20發現，非事故成因）

## 現況

在`plans/pokecard-friendclick-collection-wall-stall-diagnosis`診斷account1佇列不清空事故時，順帶查核`dragDrop()`卡死不返回這個假設是否成立，過程中發現一個**獨立、範圍更廣**的結構性風險，跟該次事故本身無關（該次事故已排除dragDrop卡死/失敗，見對應Contract F3）。

## 發現內容

`PokeCard.py`第830行：
```python
dragDrop(Pattern("1780562135525.png").targetOffset(344,403), Pattern("1780562135525.png").targetOffset(75,402))
```
直接把兩個`Pattern`物件傳給SikuliX內建`dragDrop()`，沒有外層`try/except`。對照本codebase自己在`libs/common.py`第495-542行`ExistDragDropRandom()`建立的安全模式：該函式先個別呼叫`exists(pic, sec)`把`Pattern`解析成具體`Location`，找不到就`return False`，找到才用`Location`呼叫`dragDrop(start, end)`，整段包在`try/except FindFailed`裡。

830行沒有採用這個既有安全模式。呼叫鏈`Game_run()`(第1312行`handler(account_name, acc)`)→`common.run_flow()`(第766行`step["action"]()`)→`_process_friend_queue()`→830行`dragDrop()`，**全程沒有任何一層try/except**。SikuliX的`dragDrop(Pattern, Pattern)`內部會對兩個Pattern各自做一次隱含`find()`，若失敗會丟出`FindFailed`。這代表：如果829行`region.exists(...,3)`確認通過之後、830行`dragDrop()`實際執行之前的極短時間內，畫面剛好變化導致830行的Pattern搜尋失敗，會有一個未被捕捉的`FindFailed`往上傳，讓整個`Game_run()`的`while True`主迴圈中斷——**同時影響account1與account2**，不像現有guard①②那樣把失敗侷限在單一帳號的單次呼叫內。

## 為什麼不在發現當下順手修

修這個需要決定「捕捉到FindFailed之後應該做什麼」（例如要不要視同(d)分支呼叫`BackTitle`、要不要清空`fc_dragged_total`、要不要留下自己的log標記），這是一個需要獨立設計推導與QA審核的決定，不適合在一份範圍是「診斷佇列為何不清空」的Contract裡順手夾帶。比照方法論5「一個症狀一個獨立item」，不與該次診斷的F2/F5混為一談。

## 待裁示

這是一個**理論上存在、但迄今未觀察到實際發生過**的風險（純程式碼推論，證據等級B），不是任何一次已知當機事故的已確認成因。是否要投入一個獨立`/project-run`去補這個try/except、以及要用什麼樣的例外處理語意，待使用者裁示優先順序。本項純記錄，未修復，未評估優先順序。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 10-30～12-14 沒有任何 `FindFailed` 當機（主 log Exception 10 筆均為其他原因）。無發生紀錄。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
