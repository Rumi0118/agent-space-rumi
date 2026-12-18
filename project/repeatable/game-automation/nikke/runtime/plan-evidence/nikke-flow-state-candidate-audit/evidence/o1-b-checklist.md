# o1-b sikulix-maintain-checklist 11 群組適用性（來源：commands/sikulix-maintain-checklist.md，已逐組讀過）

前提：本次稽核結果 fix＝0，未觸碰 Nikke.py／common.py，因此「動手類」群組實際不適用；但 Contract 要求群組 2、4、8、11 在有 fix 時必適用、群組 3、5 必須回答，
故下表對「若以 FrontlineBaseLevelUp（唯一通過 C4 且不在不做清單的假想候選）做 FLOW 化」也一併寫出假想適用結論，作為 defer 的理由之一。

| # | 群組 | 適用？ | 理由／如何回答 |
|---|---|---|---|
| 1 | Contract 修復的程式碼註解紀律 | 不適用（0 修改） | 無程式碼註解可寫。若未來有 fix：僅留一行 `# plans/nikke-flow-state-candidate-audit（日期）：<摘要>`。 |
| 2 | detect_stage check-fallback 導致步驟被呼叫兩次 | 假想適用（必適用群組） | 假想 LevelUp FLOW 的每個 stage 都必須有獨立 `"check"`（後點標記零等待探測），新參數 sec/delay 只放 `"action"`；否則 detect_stage 會以 action() 當偵測而真的點擊（參見 o1-c [4]；現行 RecycleRoomUpdateEnter FLOW 即缺 check）。本次不修改，故僅作為 C3(d) 的評估依據。 |
| 3 | 先修精準度，不預設延長 timeout | 已回答：適用於判讀，結論「不延長 timeout」 | LevelUp 在 11 日 log 中有 4 個早晨窗口（10-02 05:37、10-04 06:15、10-06 05:43、10-07 05:50）出現同一組 5 筆 Failed（順序 1753454523555→1777959787193→P(1777959815126) T:38,-1→1777960092026→1777960070810，約 15 秒間隔），其餘 15 個窗口 0 Failed。失敗截圖（10-02 053939／054040、10-04 061750、10-06 054527、10-07 055225）皆顯示停在「前哨基地」基地頁、看不到「進入」按鈕，屬「未到達預期頁面」而非單一圖片精準度問題；依規則不以延長 timeout 當修法，也不在本 Contract 內設因果結論（見 5）。 |
| 4 | 預期出現用 method="find"，探測用裸 exists | 假想適用（必適用群組） | 假想 FLOW 的 `check` 為「常態性零等待探測」→ 維持裸 `exists(img,0)` 並原樣保留 `region=`（C6(a)）；LevelUp 現有各圖皆無 `region=`，故保留為無 region。純確認但「預期出現」的點可用 `method="find"`，但 4 個 stage 的 check 屬零等待探測，不適用。未修改。 |
| 5 | 多個同時症狀分開記錄 | 已回答：適用 | 本次觀察到的各項分開記錄、不合併因果：(i) LevelUp 4 個早晨窗口同款 5 筆 Failed；(ii) InfinitePassGetCheck 被呼叫卻未定義（→ items/todo-infinitepassgetcheck-undefined.md）；(iii) SimulationRoom 0 個活躍 caller；(iv) GetHeart「finish + 1」無作用（既有 todo）；(v) 本機 10-11 04:41 captures 顯示卡在好友對話框（Contract 外，只記錄）。以上彼此無 log 證據證明因果，不編因果故事。 |
| 6 | HEAD 快照隔離 commit | 不適用（無 commit，O3 N/A） | fix＝0，且 AGENT.md 規則 6 要求 commit 需使用者在 chat 明確同意；本程序不 commit。 |
| 7 | 使用者給的範例，先查真實出處 | 不適用 | 本任務無使用者程式碼範例；FLOW 範式來自 common.py／Nikke.py:517 既有程式（已 grep 確認真實出處，見 o1-c）。 |
| 8 | 簡化寫法 ≠ 減少 FLOW state 數 | 假想適用（必適用群組） | LevelUp 原 6 個點擊：前 3 步為 3 個不同畫面（基地→同步器設施含「進入」→「增強」頁），後 3 步（toggle／自動選擇／開始增強）在同一頁。若把後 3 步合併為一個 page-step 即是「合併 state」——需 C3(a) 證明頁數等價，現無法證明（缺點擊後截圖），故不得為了簡化而合併；此為 defer 理由。 |
| 9 | Pattern 1 單次確認閘 | 不適用 | 屬 PokeCard 多帳號 handle_XXX 結構；Nikke.py 為單帳號單流程，無 `if XXX(): if BackTitle(acc)` 結構。 |
| 10 | 觀察：跨帳號長呼叫佔用單執行緒主迴圈 | 不適用 | Nikke 為單帳號；無跨帳號飢餓。 |
| 11 | Pattern 2：method="find" 誤套進多 click | 假想適用（必適用群組） | 假想 LevelUp FLOW 若把「增強頁內多個不同點擊（toggle、自動選擇、開始增強）」寫成 `click1 and click2(method="find")`，會吃掉真正要點的點擊；因這三者圖片各異、各為導覽／操作動作，必須全部用會點擊的 method。此為保持 6 個點擊原樣、不套鏈式 find 的依據。 |

# 結論：11 組皆已逐組判定（不適用者已寫理由），群組 2、4、8、11 以假想 LevelUp 套用過；群組 3、5 已回答。
