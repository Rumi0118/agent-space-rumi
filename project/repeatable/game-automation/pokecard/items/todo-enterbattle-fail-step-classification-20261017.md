# 10-17 `RunPool(limit)` 的 42 次 `Enter_battle FAIL`：逐步驟分類與 BackTitle 恢復路徑核對（2026-10-17）

> 純事實＋規劃。`PokeCard.py` 是使用者 WIP，**未改**；未連遠端、未實跑。依據：`Ankulua\0AutoLog\Detail\PokeCard_2026-10-17_Log.txt`（detail log）＋同目錄 `*EBStuck.png`／`*_pvp_s1_ready_wa.png` 截圖＋程式碼 `PokeCard.py:330–396`（`BackTitle`）、`:511`（`Enter_battle`）、`:641`（`PersonalEnterLimit`）。
> 上層脈絡：[segment-e](done-run-segment-e-runpool-limit-sequential-accounts-20261017.md)（42 張截圖已全看，無主導型態，當時缺步驟資料）、[overview](todo-run-time-breakdown-20261017-overview.md)、使用者 2026-10-17 裁示（並行 `RunPool` 的前置條件是 `Enter_battle` 要可靠）。與 10-15 長迴圈的 [item](todo-account1-runpool-limit-enterbattle-fail-loop-20261015.md) 分開記，不合併。

## 一、42 次 FAIL 是哪一步失敗（detail log）
`Enter_battle` 三步：①找底部導覽「對戰」分頁圖示 `1778119210457.png`（未選取外觀，`PersonalEnterLimit` 給 15 秒）→②找 `pvp_s1_ready_wanfa.png`（「玩法」？鈕，10 秒）→③找 `pvp_others_battle_btn.png`（14 秒）再 `wait(10)`。

| 失敗步驟 | 次數 | FAIL 當下的畫面（EBStuck 截圖＋導覽列亮度取樣） |
|---|---|---|
| ① 導覽圖示 15 秒內沒找到 | 23 | 對戰分頁（牌組列表，第 4 個導覽圖示已是選取外觀）20；牌組「對戰規則／對戰！」確認頁 3 |
| ② 圖示找到、點了，10 秒內沒出現「玩法」 | 19 | 首頁（導覽圖示點了沒切過去）19 |
| ③ 找不到「對戰」按鈕 | 0 | — |

- 取樣方法：`scratchpad\navlum.ps1` 量底部導覽首頁／對戰圖示 29×29 區塊平均亮度（account1 位移 −821），再人工開圖核對；樣本值（首頁 home≈129/battle≈180、對戰分頁 home≈187/battle≈147、確認頁 235/228）在全部 EBStuck 內一致。
- 之前 segment-E 的「牌組列表約 20／首頁約 19／確認頁 3」就是這個分類：**20＝步驟①、19＝步驟②、3＝步驟①**——之前看不出的「沒有主導型態」其實是兩種不同的失敗步驟混在一起。

## 二、循環結構（15 個進場循環）
- 13 個循環以步驟① FAIL 開始（戰鬥結束後畫面停在對戰分頁）；另 2 個以步驟② 開始（新啟動遊戲）。
- **15 個循環都至少含 1 次步驟② FAIL（1–2 次），下一次才 OK**（OK 時圖示點下去→「玩法」約 4 秒內出現，例 18:55:44→18:55:48）。
- 每次 FAIL 的固有成本：步驟① 15 秒＋`BackTitle`＋約 15 秒主迴圈間隔；步驟② 10 秒＋`BackTitle`＋間隔。`BackTitle` 在首頁（`1778643797854.png`＝首頁「商店／兌換處」圖示可見）會在 `PokeCard.py:343` 直接回 True，所以步驟② FAIL 的恢復很快；在對戰分頁則要走 `:364–395` 整條路徑。
- 範例循環（account1 18:53:26→18:55:58，約 2 分 30 秒；log 與截圖逐筆核對過）：

  | 時間 | 事件 | 畫面（截圖） |
  |---|---|---|
  | 18:53:26–41 | 步驟① 15 秒找不到導覽圖示 | 對戰分頁，牌組列表第一列有載入圈圈（185342） |
  | 18:53:44–45 | `BackTitle`：「ad found」＋找到並點 `1778643843124`（首頁圖示） | — |
  | 18:54:05–21 | 再試，步驟① 又找不到 | **對戰規則／對戰！確認頁**（185421） |
  | 18:54:22–28 | `BackTitle`：首頁圖示 Not Found；`PassClick` 內 `1778061107345` Found | — |
  | 18:54:43–59 | 再試，步驟① 又找不到 | 對戰分頁牌組列表（185459） |
  | 18:55:00–02 | `BackTitle`：「ad found」＋首頁圖示 Found（同一組動作，這次成功） | — |
  | 18:55:13 | 導覽圖示 Found、點 | — |
  | 18:55:23 | 步驟② 10 秒沒出現「玩法」 | 首頁，卡包區中央載入圈圈、左上縮圖空白（185523） |
  | 18:55:28→39 | 圖示 Found、點；步驟② 又沒出現 | 首頁，載入圈圈已消失、縮圖已出現（185539） |
  | 18:55:44→48 | 圖示 Found、點；「玩法」4 秒後出現 → OK | — |

## 三、`BackTitle` 在對戰分頁的路徑（程式碼＋樣板圖核對）
- 樣板圖（已開圖確認內容）：`1790755161824.png`＝**底部導覽最右邊的「≡」圖示**（註解寫「MUMU 的強制廣告」）；`1778643843124.png`＝首頁圖示（外框房子）；`1790500001001.png`＝放大的「對」字；`1790500001002.png`＝首頁圖示；`1778643797854.png`＝首頁「商店／兌換處」。
- `BackTitle :364` 先找 `1790755161824`（相似度 0.85）命中就點 `targetOffset(-216,394)`；接著找 `1790755102280`，找不到就寫 `BackTitle ad found`。**樣板圖本身就是導覽列的「≡」**：對戰分頁、規則頁都有這個圖示，所以「ad found」在這些畫面上都會命中，不一定是廣告。證據：E 區段 `BackTitle ad found` 20 次＝同區段「步驟① FAIL 且畫面是對戰分頁」20 次；規則頁（導覽列被蓋住）那次 `1790755161824` 是 Not Found（18:54:23）。
- 偏移點：若匹配中心是導覽列的「≡」（account1 約 (747,959)），則點擊點約 (531,1353)，**超出 1080 高的螢幕截圖範圍**；這一下點到哪裡（第二螢幕／沒有東西）**沒有證據**。這是算術推算，匹配座標 log 沒印。
- 之後無條件點 `1778643843124`（首頁圖示），再跑一串對話框處理、2026-09-29 加的「對」字規則（`1790500001001`→點 `1790500001002`）、`PassClick`，最後 10 秒內找 `1778643797854` 確認回到首頁。範例循環中 `1790500001001` 規則沒有出現任何 log（該段 `region.exists(...,0)` 無 log，所以只能說「沒有證據它有觸發」）。

## 四、E 區段 20 次「對戰分頁 → 首頁」恢復的結果（每次 `ad found` 之後的第一次導覽圖示檢查）
- 13 次下一輪就 Found（約 11–14 秒內）；**7 次 Not Found**（18:47:32、18:53:44、19:18:05、19:24:43、19:35:10、19:41:12、20:01:01）。
- 那 7 次的畫面：仍在對戰分頁 4（184810、191842、193548、194151）、跳進「對戰規則／對戰！」確認頁 3（185421、192520、200137）。
- 這 7 次**全部**在下一個 `BackTitle`（同一組動作：`ad found`＋首頁圖示 Found）後成功，第二次 7/7 Found。
- 所以：對戰分頁→首頁的第一次嘗試成功率 13/20；失敗的都要多繞一圈（每圈約 37–40 秒：步驟① 15 秒＋`BackTitle`＋間隔）。
- 規則頁怎麼跳出來：**沒有證據**。能確定的是 `BackTitle` 同一組樣板序列在同樣的起點畫面（對戰分頁）有時回首頁、有時進規則頁、有時沒動；範例循環第一次 `BackTitle` 的 log 序列與第三次完全相同（ad 命中→首頁圖示 Found），結果不同。

## 五、已知與未知（分開記，不連成單一因果）
已知（有 log＋截圖）：
- A. 42 次 FAIL 的步驟分類（23＋19＋0）與畫面對應（見一）。
- B. 每個循環至少 1 次步驟② FAIL；下一次點圖示後 4 秒內成功。
- C. `1790755161824` 是導覽列「≡」，「ad found」在非首頁頁面幾乎必命中。
- D. 對戰分頁→首頁的第一次嘗試 13/20 成功，失敗的第二次 7/7 成功。

假設（**未證明**，各自獨立）：
- H1（步驟②）：首頁載入中點導覽圖示會被忽略。支持：185523 顯示首頁載入圈圈＋縮圖空白，且既有程式註解（`Enter_battle` 末段）本來就記錄「圖出來了、點了沒反應」；反例／不確定：185539 的首頁已載完（拍照時，也就是點圖示後 10 秒），但**點圖示當下**是否已載完沒有證據。
- H2（步驟①）：對戰分頁牌組列表載入中時 `BackTitle` 的首頁點擊被忽略（185342 有載入圈圈）。證據不足：失敗的 7 次裡只有範例的那一張我看過載入圈圈，另外 6 次沒逐張核對。
- 這兩個假設有同一種形狀（「載入中點擊無效」），但目前證據只能說「可能相關」，不能併成同一個原因。

不能說：點擊無效的真正原因；規則頁怎麼跳出來；「≡」偏移點點到什麼；並行 `RunPool` 在修好這些後是否可行；為什麼 10-15 的長迴圈沒有恢復（那個是另一個 item）。

## 六、可能的修法方向（僅規劃；`PokeCard.py` 是使用者 WIP，動手前要走 `/project-run`）
核對 `commands/sikulix-maintain-checklist.md` 群組 3（精準度優先於加長等待）、5（不編因果）、10（單執行緒長呼叫）：
- 不建議只加長步驟②等待或把步驟①的 15 秒加長——這是群組 3 要避開的做法，也沒有證據說明等待多久才夠。
- 候選 1（精準度）：步驟② 失敗時，直接用「首頁是否載入完成」的**畫面證據**決定要不要重點導覽圖示，而不是盲點＋等 10 秒。前提：需要一個「首頁載入完成」的穩定訊號（例如左上縮圖不是空白、卡包區沒有圈圈），目前沒有這個樣板圖；要先拍樣板圖、核對相似度。
- 候選 2（偵測誤報）：`BackTitle :364` 的「≡」偵測在非首頁畫面誤命中，點到的位置不明；若要處理，應用更精準的廣告特徵（真實廣告畫面的圖）取代，或限制它只在首頁驗證失敗且畫面非導覽列時才執行。前提：需要一張真正的 MUMU 強制廣告截圖，**目前沒有**證據知道它長什麼樣，所以這一項只能先列。
- 候選 3：對戰分頁→首頁的 `BackTitle` 路徑本身——在點首頁圖示前先確認「是對戰分頁（`1790500001001` 命中）」或「是規則頁（對戰！按鈕）」，各走明確分支（規則頁先關閉再回首頁），避免靠 `PassClick` 偶然關掉規則頁。需先驗證 `1790500001001` 在這些畫面上是否真的命中（目前沒有 log）。
- 診斷用小改動（零風險性質）：在 `BackTitle` 的首頁點擊前後各 `CapturePic` 一張，累積「點擊前畫面、點擊後畫面」成對樣本。**這也是改程式**，要走 Contract；使用者之前說過「最小幅度」，所以先問要不要做。

## 待使用者裁示
1. 是否起草 `/project-run` Contract，範圍限定「診斷截圖＋`1790500001001` 命中記 log」（最小、純觀察），下一輪實跑後再決定修法？
2. 或直接做候選 3（規則頁／對戰分頁分支）？依證據它只影響對戰分頁恢復的 7/20 繞圈（每次約 37–40 秒，10-17 E 區段約 7×40 秒≈5 分鐘上界，未驗證）。
3. 步驟② 的 19 次（每循環 1–2 次、每次約 10 秒＋間隔）是更大的固定成本，但需要「首頁載入完成」的畫面證據，要不要先蒐集？

## 2026-10-18 已加診斷截圖（使用者裁示：不影響流程，直接加）
- 使用者 2026-10-18：「先加診斷截圖，不影響運作流程直接加就可以了」（未走 `/project-run` Contract，由使用者裁示）。
- 工作副本 `PokeCard.py`（未 commit，檔案內有使用者其他 WIP hunk）：
  - `BackTitle(acc, force=False, diag_label=None)`：新參數，預設 `None`，其他呼叫點行為完全不變。
  - 只有 `PersonalEnterLimit` 在 `Enter_battle FAIL` 後的那次 `BackTitle` 傳 `diag_label=<account_name>`（`PokeCard.py:654`）。
  - 有 `diag_label` 時：在「≡」偵測點擊前 `CapturePic("HHMMSS_<account>BTpre")`（首頁提早 return 的情況不截）；`1790500001001` 命中時寫 `BackTitle diag: stuck-tab rule hit`；結尾 10 秒首頁驗證後寫 `BackTitle diag: home verify=True/False` 並 `CapturePic("HHMMSS_<account>BTpost")`。
  - 沒有新增等待、沒有改任何回傳值或點擊；`CapturePic` 內部有 try/except。首頁（`1778643797854` 已在）與 `force`／重開機分支提早 return 的情況不截圖。
- 下一輪實跑後怎麼看：`Detail\` 的 `*BTpre.png`／`*BTpost.png` 成對（pre＝BackTitle 開始時的畫面、post＝整條 BackTitle 路徑＋10 秒驗證後的畫面），配合 detail log 的 `home verify=`、`stuck-tab rule hit`、`ad found` 判斷哪個動作造成「仍在對戰分頁／進規則頁」。
- 未驗證：沒有實跑；語法沒有機器檢查（這台 `python` 只是 Store 殼），肉眼核對縮排與括號。**不能說「已驗證」，要下一輪 run 看到截圖與 log 行才算。**

## 2026-10-18 追加（`RunPool`，診斷截圖版首次執行）
詳見 [todo-run-20261018-rerun-full-timeline-and-bt-diag-evidence.md](todo-run-20261018-rerun-full-timeline-and-bt-diag-evidence.md)：`Enter_battle FAIL` 12 次＝步驟① 4＋步驟② 8；4 次步驟① 全是勝利後第一次進場；4 組 BTpre 都是對戰分頁牌組列表（第 4 顆導覽高亮）、BTpost 回首頁（3/4 仍有載入圈圈）；樣板 `1778119210457.png` 外觀是未選取樣式（未實測相似度，僅假設）。與 10-17 分類一致，成因仍未證實。

## 追加（2026-10-19 16:21–18:58 run）
selfPVP 階段 `Enter_battle` 失敗 20 次（步驟① 8、步驟② 12），`EBSP` 截圖 20 張：對戰分頁選取樣式 1、空白頁＋導覽 4、已在私人房 1、首頁 1（共抽看 8 張，其餘未看）。詳見 [todo-run-20261019-selfpvp-daily-run-ebsp-evidence.md](todo-run-20261019-selfpvp-daily-run-ebsp-evidence.md)。

## 追加（2026-10-20 15:12–17:21 run）
**事實**：selfPVP 階段 `Enter_battle` 失敗 14 次（步驟① 8、步驟② 6），`EBSP` 14 張；RunPool 階段 9 次（步驟① 3、步驟② 6，＝主 log `Enter_battle FAIL` 9）。已開 5 張 `EBSP`：首頁（另一窗在標題畫面）、對戰分頁載入畫面＋載入圈（另一窗在私人房）、空白頁＋載入圈、空白頁無圈（另一窗在私人房）×2。`BTpre` 2 張（`165456`、`171951`）都停在 AI 牌組列表頁（單窗）；`BTpost`（`165508`，13 秒後）是首頁、卡片區仍有載入圈。與 10-19 同型；程式碼自 10-19 起未變。證據見 [todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md](todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md)。
**不能說**：空白頁／載入圈是遊戲載入還是別的；為何另一窗已在私人房時此窗仍重試 `Enter_battle`；失敗的是哪個視窗對應的哪個帳號（只是假設）；本項成因。
**待裁示**：①步驟① 門檻或樣板（0.790 vs 0.80；本輪 `EBSP` 沒有一張是選取樣式主頁，不保證是唯一原因）②「已在私人房」先判斷（失敗的是另一個視窗，無證據證明失敗窗在房內）。兩項皆程式碼修改，須過 checklist 群組 3、5＋`/project-run`。

## 追加（2026-10-21 17:32–21:02 run）
**事實**：RunPool `Enter_battle FAIL` 40 次（10-20 為 9、10-18／10-19 各 12、10-17 為 42），`OK` 14，平均每次進場 2.9 次 FAIL；`PokeCard.py` 自 10-19 起未變。Detail 樣板統計：步驟① `1778119210457.png`（0.8）Not Found 22／Found 54、步驟② `pvp_s1_ready_wanfa.png` Not Found 18／Found 32（22＋18＝40）。selfPVP 階段 `EBSP` 12 張（步驟① 8＋步驟② 4）。`BackTitle diag: home verify=` 22 行（`=1` 12、`=0` 10）。已開截圖：活動詳情頁／AI 牌組列表頁 2 張（`192654_account1EBStuck`、`200703_account2BTpre`）、首頁＋載入圈 2 張（`200714_account2BTpost`、`210035_account2EBStuck`）；selfPVP `EBSP` `174918_account2EBSP` 左窗是戰後好友「謝謝」確認對話框。證據整理見 [todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md](todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md)。
**不能說**：FAIL 從 9 增到 40 的成因；`home verify=0` ＝不在首頁；載入圈＝尚未載入完成；與 10-17 的 42 次是同一原因；哪種畫面型態占多少。
**待裁示**：沿用上方；新增兩項構想（戰後進場前確認首頁載入完成、對活動詳情頁／AI 牌組列表頁補處理）見該 run item「待裁示」。皆程式碼修改，須過 checklist 群組 3、5＋`/project-run`。

## 追加（2026-10-22 `/project-run`：步驟② 盲重點，只涵蓋 18 次步驟②）
Contract：`plans/pokecard-enterbattle-fail-20261021-step2-reclick/pokecard-enterbattle-fail-20261021-step2-reclick.md`（QA 計畫審核 4 輪核准）；證據在其 `evidence/`（`o1-audit.md`、`o2-*.txt`）。
**事實**：
- 10-21 的 40 次 FAIL＝步驟① 22＋步驟② 18。步驟② 18 張 `EBStuck` 截圖全開檔核對＝首頁（13 張完整載入、5 張載入中）；樣板 `1778119210457.png` 在這 18 張以離線 Finder 都找得到（0.975–0.996，位置在第 4 顆導覽圖示），所以不是樣板問題。
- 現有機制下，步驟② FAIL 之後 `BackTitle` 因首頁圖示在而提早返回，18 次中 14 次下一次進場即成功、4 次再多一次步驟② FAIL 才成功；亦即修改的利益是縮短每個循環與減少 FAIL 計數，不一定提高最終成功率。
- 修改（game-automation repo 工作副本，`PokeCard.py` `Enter_battle`）：步驟②失敗時寫 `Enter_battle: step2 re-click n`，再點一次導覽圖示並重找「玩法」，最多 2 次；重點時找不到圖示即放棄。沒有新函式／常數／參數，沒改 timeout 或門檻。離線 harness：修改後 63 PASS、修改前 23 PASS，10 個未變路徑案例前後逐項相同。
**不能說**：這個修改已讓 FAIL 減少（尚無真實排程 log）；為何步驟② 點了圖示後 10 秒沒出現「玩法」（H1：載入中被吃掉的點擊，**未證實**）；5 張載入中的畫面是否 10 秒後會自己載完。
**已揭露取捨**：①盲重點（重點時不先確認畫面，載入中的點擊可能再次被吃掉或點到別處）；②H1 未證實；③`Detail` 的 `Not Found` 計數會因重點而增加，**與 10-21 基準不可直接比較**，之後比較應用主 log 的 `Enter_battle FAIL`／`step2 re-click` 行數。
**未處理**：**步驟① 22 次未處理**（對戰分頁選取樣式／規則頁／空白頁等，與本修改無關）。
**待裁示**：①此 `PokeCard.py` 變更（工作副本有使用者其他 WIP，ahead origin 5）何時、如何 commit／push；②步驟① 22 次是否另開 Contract；③下一輪真實排程 log 到手後再判斷有效性。

## 追加（2026-10-22 `/game-log-review`：O2 部署後第一次真實 run，14:13→16:35）
詳見 [item](todo-run-20261022-selfpvp-runpool-first-run-with-step2-reclick-fix.md)。
**事實**：本輪跑的 `PokeCard.py` sha256＝`PokeCard.after-o2.py`。`Enter_battle: step2 re-click n` 共 16 行、11 個步驟② 首次失敗事件：RunPool 8 個全在重點後找到「玩法」（重點 1 次 6、2 次 2）；selfPVP 3 個全失敗（2 個因第 2 次重點時導覽圖示 `Not Found` 而放棄、1 個重點 2 次後仍找不到）。已開 4 張截圖：失敗時為首頁完整載入或「對戰」分頁載入中。RunPool `Enter_battle FAIL` 6 次，已核對 6 次都是步驟①（導覽圖示 `Not Found`）；10-21 同一段為 40 次（步驟① 22＋步驟② 18），兩日 RunPool 長度不同（本輪約 41:39，10-21 約 2:04）。
**不能說**：盲重點有效或無效；本輪是否可當 O3 實跑證據（不是我啟動、沒有進場前畫面證據）；載入快慢與點擊是否被吃掉。
**待裁示**：見該 run item「待裁示」1–3（O3 採計與否、步驟① 是否另開 Contract、selfPVP 重點邏輯）。

## 追加（2026-11-06 使用者問「第一次 Enter_battle 都會失敗的原因是什麼」；證據：11-06 09:27–10:07 的 RunPool／RunPoolNew 單跑測試）
**事實**：
- 主 log 內每一次 `Enter_battle OK` 之前都有 `Enter_battle: step2 re-click 1`（11-06 09:27、09:37、10:02、10:06；11-05 20:03、20:12、20:25 皆同）。亦即步驟② 第一次找「玩法」（10 秒）每次都沒找到，只是多數靠重點救回。
- 11-06 第一次進場即 FAIL 的 3 次（09:36:39 account1、10:01:02 account1、10:05:58 account2；11-05 另有 20:02、20:12、20:24 的 FAIL，本次未逐筆核對路徑）；其中 10:01、10:05 兩次已用 Detail log 核對，走同一條路（09:36 的 Detail log 本次未核對）：步驟② 第一次 10 秒 `Not Found: pvp_s1_ready_wanfa.png` → `re-click` → 導覽圖示 `1778119210457.png`（0.8）**Not Found** → `for` 迴圈 `break` → `Enter_battle FAIL -> BackTitle`。Detail log：account2 10:05:41 `step2 re-click 1`→10:05:56 `[exist] Not Found: 1778119210457.png`→10:05:58 FAIL；account1 10:00:45 `re-click 2`→10:01:00 `Not Found`→10:01:02 FAIL。
- 截圖（已開檔）：`100539_pvp_s1_ready_wa`（account2 第一次找「玩法」失敗當下）＝「對戰」分頁背景圖＋中央載入圈，按鈕尚未出現；`100556_account2EBStuck`（FAIL 當下，17 秒後）＝「對戰」頁已完整載入，「玩法」「與他人對戰」「單人對戰」都在、底欄對戰圖示呈選取樣式。`100030_pvp_s1_ready_wa`（account1 第一次失敗）＝仍在主頁；`100043_pvp_s1_ready_wa`（account1 第二次失敗）＝「對戰」頁＋載入圈；`100100_account1EBStuck`（FAIL 當下）＝已完整載入。`093638_account1EBStuck` 開檔為 AI 牌組列表頁（不是對戰頁，與上述 3 張型態不同）。
- 成功的第二次進場（10:06:25–10:06:59）：10:06:38 同樣第一次 `Not Found`，10:06:41 `re-click` 時導覽圖示**找得到**並點擊，10:06:48 即 `Found: pvp_s1_ready_wanfa.png`。
- `common.pic_click(method="find")` 的 `Not Found` 只寫 Detail log（不寫主 log），所以主 log 看不到失敗那一行，只看得到 `step2 re-click`。
**不能說**：「對戰」頁為何要超過 10 秒才出按鈕（網路／雙視窗／伺服器，都沒證據；09:36 的單視窗同樣失敗，所以不能歸給雙帳號）；為何 account1 10:00:19 點了導覽圖示 11 秒後仍在主頁（點擊被吃掉或載入慢，沒證據）；09:36:38 那次的 AI 牌組列表頁與其他 3 次是否同因；`Not Found` 的導覽圖示是否就是「選取樣式與樣板不符」（上述截圖底欄對戰圖示為選取樣式，但沒有逐張離線 Finder 驗證）。
**待裁示**：①步驟② 重點前先確認「是否已在對戰頁」（例如先 `exists("pvp_s1_ready_wanfa.png", 數秒)` 或改成持續等待總長），而不是盲重點後在導覽圖示不見時放棄——這是程式碼修改，須過 checklist 群組 3、5＋`/game-fix`；②是否另把 account 的 RunPool 第一次 FAIL 計入「正常流程」不再視為異常。

### 證據截圖留存（2026-11-06 10:18）
- 上面引用的 6 張截圖已從 `0AutoLog\Detail` 另存到 [evidence-enterbattle-first-fail-20261106/](evidence-enterbattle-first-fail-20261106/)：`093638_account1EBStuck`、`100030_pvp_s1_ready_wa`、`100043_pvp_s1_ready_wa`、`100100_account1EBStuck`、`100539_pvp_s1_ready_wa`、`100556_account2EBStuck`。
- `Detail` 內同一批測試的其餘 8 張（BTpre／BTpost／093705／100638 等）已刪，未留存。


### 2026-11-08 /game-log-review 追加：11-08 那輪
- 事實：主 log 有 15 筆 `Enter_battle FAIL`（`PersonalEnterLimit: Enter_battle FAIL -> BackTitle` 型），`Detail` 有對應的 `*EBStuck.png`（20:33～21:42）；這次沒有打開任何一張，所以沒有畫面證據。另有 `RED LIGHT` 兩筆（20:54:40、20:57:25，是否與這些 FAIL 同一事件沒逐行對）。
- 結果面：這一輪兩帳號仍然打到能量用完（`Finish -> win count: 99/50`），所以這些 FAIL 沒有擋住整輪。
- 不能說：這 15 筆是否都是「第一次進場 FAIL」型（沒分類）、是否同因；不能說次數比前幾輪多或少（沒做同口徑統計）。
- 待裁示：無新增（延續前面各節）。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「合併成一件來查 (Recommended)」→ 本項併入統一追蹤項 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md);本項保留作證據,`待裁示` 標為已裁示(統一在合併項處理),不再各自追加待裁示。

## 2026-12-05 `/game-fix --all pokecard`
- 本項是證據紀錄，狀態追蹤在 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md)（11-10 裁示合併）。
- 本輪合併項有動到的是 selfPVP 進場（`EnterBattleSelfNew`，12-05 接入）；本項記的症狀不在那次改動裡。
- 現況（主 log，11-01 起）：限定戰 `PersonalEnterLimit: Enter_battle FAIL` 最後一次 11-21，`RED LIGHT` 最後一次 11-21。
