# pokecard-backtitle-loop-fix（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-backtitle-loop-fix`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

## Contract
objective: 修復 PokeCard.py 的 secondary-phase 無限迴圈 bug（handle_friend_click / handle_daily_get / handle_daily_reward / handle_mail_receive 在 SECONDARY_TIMEOUT 觸發時呼叫 BackTitle() 後立刻重設 status_time，導致 BackTitle() 內部 15 分鐘 escalation 門檻永遠碰不到，帳號卡死且不放鎖），並解除目前卡住約 6 小時、擋住 Nikke/GF2/Bahamut/Ankulua 排程佇列的即時狀態。
inherits: llm-wiki/wiki/game-automation-system.md（PokeCard 腳本章節；2026-08-22 bug 修復記錄文件記載的 stuck_count 機制與現有原始碼不符，本次以原始碼為準）
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/SKL/PokeCard.skl
  - 即時系統狀態（java process、RemoteRun_lock.txt）
outcomes:
  - id: O1
    kind: audit
    statement: 窮舉 PokeCard.py 所有呼叫 BackTitle(acc) 的 handle_* 函式，逐一判定是否存在「呼叫 BackTitle 後立刻重設 status_time」的相同 bug pattern
    scope: PokeCard.py 內所有 def handle_* 函式（STATUS_HANDLER dict 註冊的 9 個 handler）
    verification: 對每個 handler 列出是否命中 pattern，附行號；非命中者附排除理由
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 命中 pattern 的每個 handler，SECONDARY_TIMEOUT 分支改為直接 STATUS_EXIT（對齊原始碼註解「10 分鐘，secondary phases 超時直接 EXIT」的既有設計意圖），不再呼叫 BackTitle 並重設計時器造成無限迴圈
    verification: diff 顯示每個命中 handler 的 timeout 分支不再有「BackTitle(acc) 後接 status_time reset 又 return」的組合；獨立 subagent 重新讀取修改後原始碼，逐一確認迴圈已被打斷
  - id: O3
    kind: fix
    statement: 卡住的即時系統狀態解除——PokeCard 重新啟動並產生非重複的新 log、semaphore 鎖釋放、Nikke/GF2/Bahamut/Ankulua 四支已在等鎖迴圈的腳本恢復執行
    verification: kill+redeploy+restart 後，PokeCard 新 log 出現與先前 6 小時迴圈不同的訊息；RemoteRun_lock.txt 消失後其餘 4 支腳本 log 出現非 "waiting" 的執行進度
  - id: O4
    kind: fix
    statement: PokeCard 是 folder mode 直接執行 `.sikuli`（無 .skl，2026-09-03 由 game-sikulix-run-validate 與 live process CommandLine 確認，之前誤寫成 GF2/Nikke 式 .skl 打包已更正）——重啟後需**實際觀察一次真實 log**，確認命中 SECONDARY_TIMEOUT 分支時出現 `-> STATUS_EXIT` 而非 `-> BackTitle retry` 重複迴圈，且 Game_run() 確實返回、鎖釋放，才能 git commit + push
    verification: 重啟後 detail log 出現非重複訊息（正常完成序列，或 timeout 分支走 STATUS_EXIT 且 `All account idle, stop loop`）；RemoteRun_lock.txt 於該次結束後消失；git status 只 add PokeCard.py；git log 顯示新 commit——**commit 動作必須晚於這次觀察，不得在重啟後未觀察結果前執行**
completion: all outcomes GREEN

## Evidence

- outcome: O3
  evidence: |
    2026-09-03 部署後實測（非程式碼推論）。`PokeCard_2026-09-02_Log.txt`：
    `10:57:57_account2 daily_reward timeout -> STATUS_EXIT`（新訊息，取代舊的無限迴圈 `-> BackTitle retry`）
    `10:58:00_RunSelfPVP: secondary phase timed out for ['account2', 'account1'] -> daily_reward NOT locked`（F4 新訊息，正確跳過誤鎖）
    `10:58:00_RunSelfPVP COMPLETE` → `10:58:00_MAIN: RunSelfPVP done -> RunPool(limit,50)`（Game_run() 確實返回，流程正常往下走，非卡死）
    semaphore 鎖於此之前也曾正常釋放給排隊中的 GF2（08:13 一次、10:16 GF2 第二輪觸發後正確等待），無碰撞。
- outcome: O4
  evidence: PokeCard 為 folder mode，無需打包 .skl（O4 原「重新打包」描述已更正）；git commit/push 尚未執行，待此輪觀察後續完成（RunPool 仍在進行中）
- 新發現（超出本次 Contract scope，記為 out-of-scope finding）：兩帳號本輪 daily_reward 皆因樣板圖 `1778643797854.png`（targetOffset 90,128）持續 Not Found 而觸發 timeout——計時器修復正確生效（10 分鐘放棄而非卡 6 小時），但當天實際獎勵仍未收到。根因可能是樣板圖改版失效，非本次修復範圍，建議另開 `game-sikulix-template-recapture` 流程處理。
