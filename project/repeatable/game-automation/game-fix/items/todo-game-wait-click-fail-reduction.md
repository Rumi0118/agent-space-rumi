# game-wait-click-fail-reduction（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-wait-click-fail-reduction`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/game-wait-click-fail-reduction/`（1 個文字檔）。
- 個資已換成佔位符。

---

# game-wait-click-fail-reduction

> 2026-09-09 從已拆除的 `project/repeatable/game-automation/sikulix-game-automation/` 系統層專案搬入，原始進度（`runtime/RESUME.md`「wait-click fail 逐步收斂」章節）與 evidence 檔案原樣保留，改套用 CONTRACT.md 格式繼續追。這是使用者定調的長期工程，非一次性任務，本檔會持續 append 新一輪蒐集結果。

## Contract
objective: 讓全部遊戲腳本（Nikke/GF2/PokeCard/Ankulua/Bahamut）`method="wait"` 的 `pic_click` Failed 事件趨零——`wait` 是流程作者認定「一定會發生」的確定連續步驟才會用的方法，任何一筆 Failed 都代表流程與畫面實際狀態對不上，必須查根因、補判斷邏輯；**明確禁止**改成 `method="exists"` 規避（那是掩蓋問題，不是修好問題）
inherits: llm-wiki/wiki/game-automation-system.md（Nikke 加速計畫、blocking-poll-timeout 等既有踩雷）；commands/game-shared-change-guard.md（跨腳本因果推論與「已修好」宣稱的驗證標準）
targets:
  - Sikulix-new/**/*.py（家用機本機路徑，非本 repo；改動透過各遊戲 project 的 `PROCESS_LOG.md` 交叉記錄）
  - plans/game-wait-click-fail-reduction/**
outcomes:
  - id: O1
    kind: audit
    statement: 某個 game-day 全部 5 支腳本的 `[pic_click][wait]...Failed:` 事件全數列出，每一筆判定所屬呼叫位置（函式/行號）與目前 `sec` 設定值，且能區分「同一次卡住被迴圈重試」vs「獨立偶發」
    scope: 2026-09-08 這個 game-day，Nikke/GF2/PokeCard/Ankulua/Bahamut 共 66 筆 Failed 記錄，23 個相異目標（Nikke）＋2（Ankulua）＋1（GF2）＋1（PokeCard）
    verification: Select-String 全文比對 `Detail\<Game>_2026-09-08_Log.txt` 產出的筆數與分組計數表相符；每個相異目標都有明確的呼叫位置＋sec 值，或明確標記「待查」並列入下一輪
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 的目標，其 wait 逾時或流程判斷邏輯已修正並部署，且之後至少一個完整 game-day 重新蒐集顯示該目標 Failed 次數下降或消失
    verification: 對應腳本改動 commit + push（記錄 commit hash）；重跑 O1 同樣方法蒐集下一輪 log，新舊 Failed 次數對照表
completion: all outcomes GREEN

## Evidence
- outcome: O1
  checked: 66 / 66（log 筆數已全數撈出）
  enumeration: 完整清單見 `evidence/2026-09-08-waitclick-fail-catalog.md`（原始檔案，未改寫）
  findings:
    - id: F1
      location: "Nikke.py:1146 go_back()"
      issue: "`1778037886190.png`，sec=1，23:58~00:11 連續 13 筆同目標——同一次卡住被迴圈反覆重試，非 13 個獨立問題。sec=1 是全表最短逾時值之一"
      disposition: fix
    - id: F2
      location: "Nikke.py:517/581 Enter_upgrade_tab（FrontlineBaseRecycleRoomUpdate FLOW / FrontlineBaseLevelUp 共用同一張圖，sec 分別 25／14）"
      issue: "7 筆，同一張圖出現在兩處呼叫點、逾時值不同，須先分清各筆屬於哪次呼叫才能判斷是哪邊逾時不夠"
      disposition: fix
    - id: F3
      location: "Nikke.py:561 FrontlineBaseRecycleRoom() → FrontlineBaseRecycleRoomUpdate"
      issue: "5 筆，`1753454920453.png`，回收室流程本身失敗率偏高（8 次/天呼叫）"
      disposition: fix
    - id: F4
      location: "Nikke.py:1247/1250 Balalink()"
      issue: "4 筆，`1778550144057.png`，sec=5，同一場流程先後兩次點同張圖都可能失敗，疑似頁面載入比 5 秒慢"
      disposition: fix
    - id: F5
      location: "Nikke.py:498 FrontlineBaseGetHeartStep() 外層 while"
      issue: "3 筆，`1734405466597.png`，sec=5，分散在不同時段，非單一長時間卡住"
      disposition: fix
    - id: F6
      location: "Nikke.py 低頻目標 x18（次數 1~2 筆）"
      issue: "呼叫位置與目前 sec 值尚未逐一核對，O1 自身的 verification（每個相異目標都要有呼叫位置）在這 18 項上尚未滿足"
      disposition: defer
    - id: F7
      location: "Ankulua.py:62 ClearDesktop() 結尾"
      issue: "3 筆，`1737126850565.png`，sec=1，一輪內 08:14/08:32/08:47/09:02 多次重試"
      disposition: fix
    - id: F8
      location: "Ankulua.py:148 啟動按鈕"
      issue: "1 筆，`P(1697446584877.png) S:0.8`，sec=1，同一輪內跟 F7 一起出現"
      disposition: fix
    - id: F9
      location: "GF2.py:630 GetRewardFriendHelp 流程"
      issue: "1 筆，根因已由 GF2 專案獨立核對查明：當天祝福次數 3/3 已用滿，按鈕本來就不存在，非圖片過期或時機問題；另外發現這筆 Failed 之後流程沒中斷、照樣記 Complete，同一輪任何一步 wait 失敗似乎都會被靜默吞掉，值得在其他遊戲留意。完整證據見 `../../project/repeatable/game-automation/gf2/runtime/wait-click-fails.md`"
      disposition: accept
    - id: F10
      location: "PokeCard.py:311 BackTitle() 內 MUMU 強制廣告關閉分支"
      issue: "1 筆，可能是誤用 wait——廣告不保證每次出現，語意上更接近 exists（防呆），跟使用者定義的「確定的連續步驟」不符，需使用者裁示語意分類才能動"
      disposition: defer
- outcome: O2
  evidence: |
    尚未開始修復任何一個目標（2026-09-09 現況，純蒐集＋整理階段）。
    下一步優先序（次數高、sec 短優先）：F1（Nikke go_back sec=1 x13）→ F7（Ankulua ClearDesktop sec=1 x3~4）
    → F2/F3/F4/F5 → F6（先補完 18 個低頻目標的呼叫位置，讓 O1 真正 GREEN）。
    F10 需先由使用者裁示 wait/exists 語意分類才能排入。
    O2 現況：**RED（未開始）**

## 修訂記錄
- 2026-09-09：從 `sikulix-game-automation` 專案搬入並套用 CONTRACT.md 格式，內容為既有進度的忠實轉錄，未新增判斷。
