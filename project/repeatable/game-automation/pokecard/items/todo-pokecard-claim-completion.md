# pokecard-claim-completion（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-claim-completion`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/pokecard-claim-completion/`（60 個文字檔）。
- 未帶入：128 個圖片或超過 1 MB 的檔案，原件留在已封存的舊備份資料夾。
- 個資已換成佔位符。

---

# pokecard-claim-completion — 收任務／收禮物沒收完

> 起草日：2026-11-01。觸發：`/project-run 處理收任務和收禮物沒收完的問題`。第 3.2 版（第 4 輪 QA 不核准後窄修；修訂記錄見檔尾）。
> 歸屬（project-run §0.5）：已對應既有 repeatable 專案 `project/repeatable/game-automation/pokecard`，沿用，不新建 project 目錄；環境層記錄寫回該專案的 `items/`、`runtime/PROCESS_LOG.md`、`STATE.md`（不進本機 MEMORY）。注意：該專案沒有 `agent/PROJECT.md`（偏離六檔骨架，本 plan 不處理，已在 item 待裁示）。
> 版本控制：workflow-backup 與遊戲 repo 皆已無 git remote／遊戲 repo 已刪 git。因此「Contract 先於 Evidence」以 `evidence/contract.sha256`（本檔 `## Contract` 區塊的 sha256＋時間）留痕；改動前基準以 `evidence/baseline/` 的檔案副本＋sha256 留痕。本 plan 全程**未 commit**。
> 名詞：「收任務」＝ `daily_reward`（每日任務／獎勵軌道面板的「全部領取」）；「收禮物」＝ `mail_receive`（信箱「全部領取」）與 `daily_get`（商店兌換處每日免費禮物）。
> 資料範圍：本機 `0AutoLog` 只有 `PokeCard_2026-10-30_Log.txt`、`PokeCard_2026-10-31_Log.txt` 兩檔（一個檔可含多個 session 且跨午夜：10-30 主 log 與 Detail 依檔案行序含 `14:12:09 PokeCard start` 起的 10-30 下午段，之後跨午夜到 10-31 `10:07:49 PokeCard start` 起的上午段，檔尾 11:46:22；10-31 主 log 自 `14:33:13 PokeCard start` 起，含 `18:56:52 PokeCard start` 的段，並跨午夜到 11-01 00:53 的我方測試行）。因此**一律依檔案行序、不依時鐘時間排序**，時間窗比較只限同一 session（相鄰兩條 `PokeCard start` 之間）內。更早日期已封存 NAS，不在本 plan 範圍。
> 使用者既有裁示（本 plan 的完成定義來源；出處：「重點是領完」為本 session 使用者對話原話；其餘兩句依 item `todo-daily-reward-rerun-20261031.md` 第 65、79 行的轉錄原標點引用）：「重點是領完」；「按鈕亮著暗著不重要；重要是東西有領完，他才會顯示沒有東西可以領取」（item 第 65 行）；「每一個部分的完成都有他的完成探測，不要混在一起」（item 第 79 行）。因此**完成＝畫面上真的呈現「沒有可領取」的狀態**；按鈕顏色（青綠像素）只是機器輔助代理，與目視不一致時以目視為準並記為 finding。

## Contract
objective: 讓 PokeCard 的收任務（daily_reward）與收禮物（mail_receive、daily_get）各自以「領完」的畫面證據判定完成；先窮盡列出目前「沒收完」的實際樣態與原因證據，再只修有直接證據支持的部分；沒有證據的不修、不猜。環境提供不了可領項目而無法驗證的部分，如實列入「未驗證清單」，不以「完成」措辭呈現。
inherits: project/repeatable/game-automation/pokecard（items/todo-daily-reward-rerun-20261031、todo-mailreceive-claimallmail-confirm-not-found、todo-mail-receive-unswipeable-promo-pack、todo-dailyget-claim-gift-step3-fail-but-done-logged）

execution_order:               # 凍結順序；每步的前置未滿足不得進下一步
  - E0 唯讀階段（PokeCard.py diff 0）：C3 基準副本、C9 manifest、O1 episodes.py、O2 exits、C2 備份。episodes.csv、exits.txt、O3 表的 disposition 欄在 E0 一律留空，E1 取得 R4 之後才填。
  - E1 一次 AskUserQuestion 取得 R1、R3、R4（不需要 diff 的裁示），逐字存 `evidence/rulings.md`。
  - E2 O3 信箱診斷探針（`PokeCardProbeMail.sikuli`，不改 PokeCard.py）與任務面板的 pre 截圖。
  - E3 依證據在 harness／新函式草稿階段寫出具體 diff，**以 diff 全文作為 AskUserQuestion 的 preview** 取得 R2（逐 diff 許可）。
  - E4 R2 取得後才改 PokeCard.py；落地 diff 的 sha256 必須與 E3 展示的 diff 完全相同，否則回 E3 重問。
  - E5 O4–O7 驗證 runs；O8 紀錄收斂；未驗證清單定稿。

constraints:                 # 全程通則；每條的證據收在 evidence/ 對應檔
  - C1 使用者裁示先於改動。在 `rulings.md` 有對應逐字裁示之前，PokeCard.py 相對 baseline 的 diff 必須為 0 行（含呼叫點）；試作只放 `PokeCardTest.sikuli`／`PokeCardProbeMail.sikuli`。裁示項目：
      R1 先前未經逐字許可就把 `handle_daily_reward` 呼叫點換成 `daily_reward_v2`，保留或還原；
      R2 新增 `mail_receive_v2`／`daily_get_v2` 與切換其呼叫點——**許可只綁定一份具體 diff**（AskUserQuestion preview 內含 diff 全文），不接受概括性同意（如「可以改」）；diff 之後有任何字元變動即須重問；
      R3 「環境無可領項目而無法驗證」的處理方式（見 C8），在實際遇到之前先問；
      R4 「結尾為 timeout 但成因沒有直接證據」的 finding，是否同意 disposition＝defer（記入未驗證清單與 item 待裁示），在 O1／O2／O3 任何 finding 被指派 disposition 之前先問。
      R4 的適用範圍：O1、O2、O3 三個 audit 的所有 finding——凡沒有「直接證據成因」（O5a 三件套）、或沒有任何 O4–O6 outcome 承接其修法者，disposition 只能是 defer／accept，並引用 R4 或使用者逐字裁示。R4 的 AskUserQuestion 題目須明寫後果：「若同意 defer，這次可能不改任何程式，只交付 findings 與未驗證清單」。最終回報置頂須寫「本次修改 0 項／N 項」。
      若 R4 的答案為「不可 defer，必須修」：停止執行，回報使用者並請其指示範圍（不自行擴大診斷、不自行猜測修法）；此為 project-run §3 的唯一允許中途詢問情境。
  - C2 動 .py 前後：先檢查並關閉使用者的 SikuliX IDE（不帶 `-r` 的 java／標題含 .sikuli；CloseMainWindow，遇未存檔提示才停下），再備份。備份目的地 `D:\GameKnownGood\PokeCard\<yyyy-MM-dd_HHmm>`（遊戲資料夾之外），為「改動前、非 known-good」備份；O4、O5、O6 通過後是否補做 known-good 快照，依 `sop-known-good-snapshot.md`，結論寫進 PROCESS_LOG。
  - C3 基準副本：每個「改動前已存在」的 target 檔（PokeCard.py、PokeCardTest.py、PokeCardProbe.py、STATE.md、PROCESS_LOG.md、被改的 items）先在 `evidence/baseline/` 存副本與 sha256，之後才改。
  - C4 不靠加長等待解決：已存在函式不得改動其數值。新增函式（無自身 baseline）以「對應舊函式」為基準：`mail_receive_v2` 對 `mail_receive`、`daily_get_v2` 對 `daily_get`；新函式內每一個 `wait(`／`exists(…, N)`／`sec=`／`time.sleep(` 的數值逐條列表比較，不得大於舊函式中對應步驟的數值；若大於，該條須有 O3／O5 實測秒數支持並註明。`SECONDARY_TIMEOUT` 不得變動。
  - C5 live run 規則（AGENT rule 13/14）：每次 live run 前確認無他人 run（`RemoteRun_lock.txt` 不存在、無 `java -r`）；腳本一律用既有 harness 的信號量模式——try 之前 `common.Semaphore(sema,"wait")` → `"lock"`，`finally` 內 `"release"`；需停 java 只能用 `<WORK-SCRIPT>\game-java-stop\stop-java-with-lock.ps1`，且同一動作處理 lock；每次 live run 結束回報 java -r 清單、lock、waiters，寫入 `evidence/runs.md`。等待迴圈不得匹配舊 log 行（以 run 起點時間戳之後的行為準）。
  - C6 改動前後各過一次 `commands/sikulix-maintain-checklist.md` 群組 1、2、3、4、5、8（共六組），逐組結論寫 `evidence/checklist.md`；每組須引用本次改動的具體行或 diff 片段，不得只寫「通過」。
  - C7 宣稱範圍：O4–O6 的驗證僅限測試 harness（`PokeCardTest.sikuli` 等，繞過 `Game_run` 與 `SECONDARY_TIMEOUT`）。排程／真實主流程（含 timeout 路徑、`daily_reward_claimed` 旗標跨日）一律列入未驗證清單，改由 item 待裁示記載「多日後以 `episodes.py` 重審 log」。
  - C8 N/A 與「未驗證清單」（O4、O5、O6 對稱適用）：
      N/A 判準（客觀，兩法必須一致，缺一不成立）：(法一) 機器：該目標的全部分頁／面板的「全部領取」鈕區域青綠像素數皆低於門檻 T，且（信箱）完成樣板 `1782816052356.png` 匹配、或（任務面板）各分頁可見列中無「領取／達成」狀態；T 在使用前以同批截圖中已知「亮」與「暗」各至少一例標定，標定表先寫入 `evidence/o4/teal_calibration.md`（O5／O6 各自一份），無法取得亮／暗兩例者，T 視為未標定、不得用於 N/A；(法二) 目視：逐張開檔，依固定欄位（分頁名、可見列數、是否有可按的領取／達成、是否出現「沒有可領取」字樣）記錄。
      O4b／O5b／O6b 的成立條件為二元：GREEN＝(領取路徑已實測) 或 (N/A 兩法一致 ∧ R3 已逐字授權該種 N/A ∧ `unverified.md` 有對應條目)；其餘一律 RED。outcome 只有 GREEN／RED 兩態；「N/A-未驗證」只是描述該部分的用語，不是判定。缺 R3 逐字授權或缺 `unverified.md` 條目者為 RED。N/A 成立者仍須列在未驗證清單，且全文（含最終回報、item、PROCESS_LOG）不得以「完成領取驗證／已修好」措辭描述該部分，只能寫「N/A-未驗證」。
      未驗證清單 `evidence/unverified.md`：所有 N/A、C7 範圍外項目、O5 合格次數不足的缺口、defer 的 finding，每條帶原因與下一步；最終回報**置頂**列出這份清單。
  - C9 非目標程式未被動：`Sikulix-new\` 下除本 plan targets 以外的所有 `.py`（含 Nikke.py、GF2.py、libs\common.py、RebootV4.py、其他 *.sikuli\*.py）於 E0 與結束時各產 sha256 manifest（`evidence/manifest_before.txt`／`manifest_after.txt`），兩份逐行比對須完全相同。有差異的檔案逐一附 mtime，並證明本計畫的寫入工具呼叫清單（`evidence/runs.md`）不含該路徑：證明成立者記為「非本計畫造成」（例如使用者自行編輯 Nikke.py），不判 RED；證明不成立者才是 RED。

targets:
  - plans/pokecard-claim-completion/**
  - project/repeatable/game-automation/pokecard/items/**
  - project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/pokecard/STATE.md
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\*.png   # 僅在新函式需要新樣板時新增；不新增則在 evidence 寫明「不新增圖檔」
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardTest.sikuli\**
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbe.sikuli\**
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbeMail.sikuli\**
  - D:\GameKnownGood\PokeCard\**                                   # 備份（C2）
  # 執行期產物（不編輯，僅產生）：0AutoLog\PokeCard_*_Log.txt、0AutoLog\Detail\*、RemoteRun_lock.txt

outcomes:
  - id: O1
    kind: audit
    statement: 本機現有 log 內，所有 daily_get／daily_reward／mail_receive 的 handler 事件段都被逐段列出並分類；除「一次完成」之外的每一段都是 finding。
    scope: >
      資料源：`0AutoLog\PokeCard_2026-10-30_Log.txt`、`PokeCard_2026-10-31_Log.txt`（主 log，最新行在最前）；失敗行（`ClaimAllMail fail`、`ClaimFreeDailyGift fail`）只存在 `0AutoLog\Detail\` 同名檔。兩者都**先依檔案行序反轉**成時間序（不依時間戳排序）。
      演算法一（主 log 帳號歸屬，凍結）：反轉後逐行掃描，遇 `accountN run.` 行即把「目前帳號」設為 N；`Status: X` 行歸屬於目前帳號。`PokeCard start` 行代表新的獨立 session：遇到時目前帳號重設為「未知」並**切斷**所有進行中的事件段，直到下一條 `accountN run.`；未知帳號下的行計入「未歸屬」欄並逐條列出。另一帳號穿插的 `Status: idle` 不中斷本帳號事件段。
      事件段＝同一帳號連續出現的同一個 X（X ∈ {daily_get, daily_reward, mail_receive}）Status tick，直到：該帳號出現不同的 Status、或該帳號出現 `X done` 行、或 session 被切斷。`X done` 行本身歸屬於其前方最近一條 `accountN run.` 的帳號，且切段（done 之後同帳號再出現 X tick 即為新的一段）。跨檔邊界的事件段歸屬起始檔。
      失敗行類型與函式的對應（凍結）：`ClaimAllMail fail`→mail_receive；`ClaimFreeDailyGift fail`→daily_get；只計入對應函式的事件段，其餘函式的段該欄為 0。
      Detail 失敗行的逐段歸屬——演算法一（帳號序列法）：Detail 檔反轉後，每條失敗行取最近前方 `accountN run.` 為其帳號（遇 `PokeCard start` 重設為未知）；一條失敗行歸入「同帳號、對應函式、其時間落在 [該段首 tick, 該帳號下一個 Status 變化或 session 切斷之前]」的那一段；找不到段者計入「未歸屬」並逐條列出。
      演算法二（時間窗法，獨立）：不使用 Detail 檔內的 `accountN run.`，只看失敗行類型與時間，數落在對應函式各段窗 [首 tick, 末 tick＋70 秒] 內、且**同一 session**（相鄰兩條 `PokeCard start` 之間，依檔案行序）的失敗行，**不分帳號**。
      已知重疊（預先宣告，不算演算法錯誤）：兩帳號同函式的窗重疊時，該重疊群的比對單位為**去重後的不同失敗行**——演算法一取該群各段歸屬行的聯集，演算法二取各窗內失敗行的聯集，兩個聯集的行數與內容必須相同（例：10-30 daily_get 群為 3＝3，10-31 群為 2＝2，因 16:16:55／15:55:22 同時落在兩窗內只計一次）。起草時實算已知的重疊：10-30 account2 daily_get 窗 16:16:17–16:18:17 含 account1 的 `ClaimFreeDailyGift fail` 16:16:55；10-31 account2 daily_get 窗 15:54:43–15:56:44 含 account1 的 15:55:22。（account2 daily_reward 窗內的 `ClaimAllMail fail` 因函式對應表不計入 daily_reward 段。）非重疊的段逐段比，必須一致；不一致者整段列為 finding 並逐行列出差異行。
      完成標記與正常延續表（先由資料產生再分類，不得預設）：`evidence/exits_table.md` 先列出資料中實際出現的每一種「事件段結尾」（含最後一個 tick 之後該帳號的下一個 Status 值、有無 `X done`／`X timeout` 行、該 done 行在程式碼的寫入位置〈行號與條件〉），再逐種對照 `handle_*` 程式碼註明其意義，並定義「正常接續」欄。程式碼事實（起草時已讀）：`daily_get done`（PokeCard.py:966）在 `step2 and step3` 成功後才寫；`daily_reward done`（998、1098）與 `mail_receive done`（1182）是導覽步驟點到確認彈窗圖 `1780563024597.png` 時寫的，**不等於領完**；10-30、10-31 兩日 log 中 `mail_receive done` 零次出現（該路徑從未觸發，本身即 finding）。表建立之前不做分類。
      總量 N 由 `evidence/episodes.py` 產出。
    verification: >
      (1) 錨點（皆為本 plan 起草時已在 log 手算確認的值，episodes.py 必須重現，任一不符 O1 判 RED）：
          A1＝10-30 檔 account2 `mail_receive` 一段，首 tick 16:28:45、末 tick 16:42:50，主 log Status tick 共 35，結尾 `mail_receive timeout -> STATUS_EXIT`；Detail 檔 `ClaimAllMail fail` 全日共 35 筆，其中帳號序列歸屬 account2 者 34、account1 者 1（16:23:13，在本段窗外）；演算法二（窗 [16:28:45, 16:42:50＋70 秒＝16:44:00]）亦為 34。
          A2＝10-31 檔 account1：Status 歸屬 account1 的 `daily_reward` tick 自 15:56:19 起至 16:10:25 共 41；其間 account1 於 16:00:53 出現 `daily_reward done`。依 done 切段規則應產生兩段：A2a＝15:56:19–16:00:34 共 8 tick，結尾＝`done後同帳號再入同函式`；A2b＝16:01:29–16:10:25 共 33 tick，結尾 `daily_reward timeout -> STATUS_EXIT`。（8＋33＝41 亦須吻合。）
          A3＝10-30 檔 account2：16:22:50 `daily_reward done` 後，16:23:14 又出現 account2 的 `Status: daily_reward`（其後持續多 tick 才轉 mail_receive）；該段結尾應為 `done後同帳號再入同函式`（O1(3) 的第二個實例）。
      (2) `evidence/episodes.csv` 列數＝Evidence 的 `checked`＝N；欄位：來源檔＋session 起始時間、帳號、函式、首／末 tick 時間、tick 數、Detail 失敗行數（算法一）、Detail 失敗行數（算法二）、未歸屬行數、結尾。
          結尾欄為封閉列舉 {一次完成, 多tick完成, timeout->STATUS_EXIT, done後同帳號再入同函式, 被取代, 無結尾(檔案結束), session切斷}，**依下列固定順序判定，取第一個成立者**：
            (i) 段以 timeout 行結束 → `timeout->STATUS_EXIT`；
            (ii) 檔尾或 session 切斷 → `無結尾(檔案結束)`／`session切斷`；
            (iii) 段以 `X done` 結束，且該帳號之後再出現同函式 tick → `done後同帳號再入同函式`；
            (iv) 該帳號下一個 Status 屬「正常接續」→ 若 tick 數＝1 且 Detail 失敗行數（算法一）＝0 則 `一次完成`，否則 `多tick完成`（finding，disposition 可為 accept）；
            (v) 其餘 → `被取代`。
          「正常接續」在 exits_table 先寫死為 {daily_get→daily_reward、daily_reward→mail_receive、mail_receive→exit}，並引用 `handle_daily_get`／`handle_daily_reward`／`handle_mail_receive` 內對應的 STATUS 賦值行（起草時 QA 讀得 1385／1401／1416，E0 於 exits_table 重新核對行號）。注意 daily_reward 成功後直接轉 mail_receive、不寫 done 行。
          除「一次完成」外每一列都是 finding，不用 tick 門檻。（已知實例：10-31 account2 mail_receive 15:59:03–16:00:55 共 4 tick、Detail 有 3 筆 `ClaimAllMail fail`、之後轉 exit 無 timeout 行——依 (iv) 屬 `多tick完成`，是 finding。）
      (3) 額外必列 finding：任一帳號出現 `X done` 之後，同帳號又出現同函式 tick（A2a／A2b、A3 即為例；其成因目前**不明**，不得預設是 `daily_reward_v2` 或任何特定改動造成）。
      (4) 每個 finding 的 disposition ∈ {fix, accept, defer}。結尾為 timeout 或「無結尾」者：disposition 只能是 fix，或 defer／accept 並引用 `rulings.md` 的 R4（或使用者針對該 finding 的逐字裁示）。「fix」只在有「直接證據成因」（O5a 的三件套定義）時才可選；沒有就依 R4 defer，因此 (4) 與 O5 不互相卡死。
  - id: O2
    kind: audit
    statement: PokeCard.py 內三條領取路徑的「判定完成」出口都被列出，並各自標明判定依據的種類與「該出口能否證明領完」；依據不是「畫面樣板」者全部是 finding。另外列出 `daily_reward_v2` 的所有呼叫點與其變更歷史。
    scope: >
      先在 `evidence/baseline/` 記錄 PokeCard.py 的 sha256 與下列函式的起訖行（凍結；之後 PokeCard.py 變動不影響本 audit 的總量）：`daily_get`、`_claim_free_gift`、`daily_reward`、`daily_reward_v2`（含內層 helper）、`mail_receive`（含其內層 `_open_mail_panel`、`_claim_all_mail`）、`handle_daily_get`、`handle_daily_reward`、`handle_mail_receive`。
      完成出口＝上述行號區間內，逐條 Grep 指令命中的行，指令凍結如下（`evidence/exits.txt` 附指令與原始輸出）：
        G1 `return True`
        G2 `write_log\(.*(done|complete)`
        G3 `_claimed"?\]?\s*=\s*True`
        G4 `\["status"\]\s*=\s*STATUS_`
        G5 `daily_reward_v2\(`（呼叫點與定義）
        G6 `"check"\s*:\s*lambda`（FLOW 步驟的完成判定；mail 路徑唯一的畫面樣板判定即 1203 的 `1782816052356.png`）
        G7 `\breturn\b`（區間內全部 return，含 `return BackTitle(acc)`、`return result`、`return flow_done or …`、`return (done, btn_teal() < 30)` 等非字面常數；與 G1 並列，G1 命中必為 G7 子集，總量去重後計）
        G8 `final_ok\s*=\s*True`（v2 終態判定，位於 `if claims == 0 and notdone == 0 and nv >= 2`）
      總量＝G1–G8 命中的**不重複行**數（機械計出，同一行被多條命中只計一次，exits.txt 該行列出所有命中的 G 編號）。已知假命中：G2 會命中含子字串 `notdone` 的行（如 `write_log("… notdone=%d …")`），逐條判定時標「假命中」並仍計入總量。
    verification: >
      `exits.txt` 條目數＝Evidence 的 `checked`＝G1–G8 命中的不重複行數；每條帶行號、所屬函式、判定依據、「可證明領完」欄。
      依據欄為封閉列舉 {畫面樣板, 像素代理, 旗標, 計時, 無, 不適用（非完成判定）}；依據 ∈ {像素代理, 旗標, 計時, 無} 者每條都是 finding。
      「不適用（非完成判定）」必須附一行理由，且理由只能從封閉清單選：{helper 回傳截圖／數值、timeout 早退的空 return、狀態賦值且同函式另有判定列}；此值計入 `checked`，不算 finding，「可證明領完」欄填「—」。理由不在清單內者不得標此值，只能依實際依據標「無」並成為 finding。
      範圍外聲明（exits_table 內寫一行）：FLOW `check` lambda 的實際判定語意在 `libs\common.py` 的 `run_flow`，不在本 audit 區間內；本 audit 只判定 PokeCard.py 內各 check 的條件式本身。
      「可證明領完」欄 ∈ {是, 否}：「是」＝該出口所在的條件式內含「領取之後」畫面狀態的檢查（樣板或像素）；「否」＝僅憑點擊序列走完、旗標、計時、或無任何檢查。判「否」與依據為「無」者，必須附該出口的程式行摘錄（行號＋原文）與「此區間內找不到領取後畫面檢查」的 Grep 輸出，不得只寫「無」。
      G5 的 finding 必須包含：`handle_daily_reward` 呼叫 `daily_reward_v2` 的變更未取得逐字許可（事實：見 item todo-daily-reward-rerun-20261031 追加節）。
  - id: O3
    kind: audit
    statement: 兩個帳號的信箱現況內容，以及「開信箱→全部領取」各階段耗時與畫面，用獨立診斷腳本實測並留下截圖；且逐帳號如實記錄首屏是否看得到無法由全部領取清空的項目。O1 中所有 mail_receive 段的 finding 於本 outcome 的 finding 表逐條重列並對應（讓 O5 的 audit_ref 可單一指向 O3）。
    scope: >
      新增獨立腳本 `PokeCardProbeMail.sikuli`（不改 PokeCard.py），依 C5 的信號量模式執行。固定 6 次試驗＝兩帳號各 3 次，每次從大廳開始（不論信箱狀態）。每次試驗必須先分類起始狀態再記錄，分類憑起始截圖不憑推測：
        有可領項目＝首屏有 ≥1 筆清單項目、「全部領取」區青綠像素 ≥ T、完成樣板未匹配；
        空信箱＝完成樣板 `1782816052356.png` 匹配；
        有無法領取項目＝首屏有 ≥1 筆項目、青綠像素 < T、完成樣板未匹配；
        其他＝以上皆不符。
      起始分類**只用點擊前的首屏**；點「全部領取」後 30 秒的結果（樣板是否匹配、清單是否仍有項目）另記為「事後確認欄」，不得回頭改寫起始分類。
      兩法並行（機器像素／樣板＋目視）且須一致，不一致者歸「其他」並列 finding。T 依 C8 先標定；標定不到者，分類只依樣板＋目視，並在 unverified.md 記明「像素代理未標定」。
      每次試驗記錄：點信箱鈕→信箱面板樣板出現的秒數、面板出現後截圖、（若有全部領取鈕）點擊後 30 秒內每 3 秒的完成樣板匹配結果與最終截圖。另對每個帳號各截一張信箱首屏清單截圖。**不捲動、不滑動、不點任何項目**（避免觸發促銷包裹的開封手勢）。
    verification: >
      `evidence/mail_probe/` 內有 trial 表恰 6 列（含起始狀態分類、面板秒數、兩法結果）與 6 組截圖、2 張首屏清單截圖，皆可開啟且非空；`checked`＝6。
      每個帳號有一欄「首屏可見的無法領取項目」，值 ∈ {存在(附截圖檔名＋逐字描述), 首屏未見(附截圖檔名；僅代表首屏，不代表信箱內不存在), 無法判斷(附理由)}。**不使用「不存在」**，因為不捲動的探針無法證明不存在。
      若 6 次試驗全部起始狀態為「空信箱」，Evidence 如實寫「現況無可領項目，無法重現 10-30 型態」，並列入未驗證清單，不得用其他日期結果頂替。
      每個異常（面板出現 > 10 秒、點擊後無反應、樣板不匹配但截圖顯示已空等）為 finding 並帶 disposition。O1 的 mail_receive finding 重列表：筆數＝O1 中函式為 mail_receive 的 finding 數；重列者的 disposition 必須與 O1 相同，不同時須附說明。
  - id: O4a
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition        # 範圍：O1 中函式為 daily_reward 且 disposition＝fix 的 finding
    statement: >
      收任務在測試 harness 內從大廳執行的**終態**：兩帳號皆結束於 `STATUS_MAIL_RECEIVE`，且最後一個 pass（log 中 `claims==0 且 notdone==0 且 visited>=2` 的那個 pass，對應 PokeCard.py:1140）的每個分頁，畫面上呈現「無可領取」狀態（依「完成＝真實畫面狀態」裁示：可見列中無「領取／達成」可按項目，或出現「沒有可領取」字樣；青綠像素 < T 為輔助代理，與目視不一致時以目視為準並記 finding）。
      本 outcome 不預設 `daily_reward_v2` 是或不是問題來源；若 R1 裁示為「還原」，見下方還原分支。
      O1 中 daily_reward 且 fix 的 finding（含 A2b）逐項在 `evidence/o4/finding_map.md` 對應到本次證據；沒有 fix 的 finding 時，寫空集合核對表。
    verification: >
      `evidence/o4/` 含：run log 節錄（時間連續、含 `PokeCardTest handler ... status=mail_receive -> True` 兩帳號各一行）；最後 pass 的逐步截圖與 `DRv2End` 截圖。
      截圖張數公式：依 PokeCard.py `walk_pass`（1111–1129；`if seen and k >= len(plan): break` 位於 1120，在 1124 的 `CapturePic("DRv2p…")` 之前）：張數＝該 pass 的 step log 行數 −（1，若最後一個 step 行為 `seen=True` 且 k≥3，即以 break 結束；否則 0，例如 `range(14)` 跑完沒有 break）。差額逐一解釋。以 break 結束時最後一步沒有逐步截圖，終態以 `DRv2End` 截圖補足。
      每張截圖逐張開檔，依固定欄位記錄：分頁名、可見列數、是否仍有可按的領取／達成、是否出現「沒有可領取」字樣、青綠像素數；另加獨立檢查欄「畫面上無任何待領取／達成列」，與像素法並列。兩法不一致即 finding。
      還原分支（R1＝還原）：(1) 呼叫點該行與 item todo-daily-reward-rerun-20261031 追加節記載的換前原文逐字相同（附 diff 與兩份文字）；(2) harness 走舊 `daily_reward` 路徑，兩帳號皆到 `STATUS_MAIL_RECEIVE`；(3) 舊路徑只有 `DRClaim` 單張截圖、沒有逐分頁終態證據，故逐分頁終態列入未驗證清單，不得宣稱已驗證。
  - id: O4b
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      收任務的**領取路徑**：run 前先對兩帳號各分頁截圖（`evidence/o4/pre_*`），依 C8 判定是否有可領分頁。有可領 → 該 run 走過「可領→領完」，附領取前、後截圖各一，成功以「後截圖該分頁呈現無可領取（目視為準，像素為輔）」判定，不以 log 的 claims 次數判定；環境無可領（C8 兩法一致）→ N/A 為成立條件之一，依 C8 二元判定：寫入未驗證清單與 item 待裁示「下次有可領分頁時重驗」；缺 R3 逐字授權或缺 `unverified.md` 條目者為 RED。
    verification: >
      `evidence/o4/` 含：pre 截圖與其 C8 兩法記錄；有可領時的前後截圖與逐張描述；或 N/A 記錄（含 teal_calibration.md）並指向 `unverified.md` 條目與 R3 逐字裁示。不得以舊測試版或其他日期結果充數。
  - id: O5a
    kind: fix
    audit_ref: O3
    covers: all-fix-disposition        # 範圍：O3 finding 表中 disposition＝fix 者（含自 O1 重列的 mail_receive finding）
    statement: >
      信箱領取的**終態**：O3 中被指為「有直接證據成因」的信箱問題，以獨立新函式 `mail_receive_v2` 處理；在 R2 取得前它只存在於 harness 腳本，不在 PokeCard.py。
      「直接證據成因」的凍結定義：同一時間點的 (1) 一張畫面截圖、(2) 一條 log 行、(3) 一個可被證偽的預測（例：若成因為 X，則在狀態 Y 下 v2 的結果必為 Z），三者齊備才算；缺任一不算成因，該 finding 的 disposition 依 R4 只能 defer。
      若 O3 沒有任何 disposition＝fix 的信箱 finding，則本 outcome 無待 cover 項：不寫程式，記錄 defer 與下一步診斷建議，附空集合核對表；此時 O5a 可判 GREEN（理由＝covers 集合為空），而被 defer 的 finding 一律列入未驗證清單（不因此被視為已解決）。
      有 fix finding 時：`mail_receive_v2` 回傳後截圖呈現「沒有可領取的道具」，或對無法領取項目有明確處置紀錄。
    verification: >
      `evidence/o5/` 含：(a) 成因三件套（截圖檔名＋逐字描述、log 行、預測與結果）或空集合核對表；(b) 若有程式：`mail_receive_v2` 的 diff（PokeCard.py 的 `<` 刪除行 0；E3 展示 diff 與落地 diff 的 sha256 相同；C4 逐條比較表）；(c) 回傳後截圖與逐張描述。
  - id: O5b
    kind: fix
    audit_ref: O3
    covers: all-fix-disposition
    statement: >
      信箱領取的**領取路徑／重現性**：每次 run 前先分類起始狀態（O3 的四類、兩法一致才算），僅「有可領項目」與「有無法領取項目」計為合格 run；「空信箱」與「其他」標「無鑑別力」，不計入。需要 3 次合格 run；合格 run 不足 3 次者，缺口記入未驗證清單，並依 R3 處理（N/A 判準同 C8），不得以空信箱的成功充數。注意「有可領項目」被第一次領空後不會自行再生，故預期只有「有無法領取項目」這種持久狀態才可能湊滿 3 次；實際可得次數照實記錄，不預設。
    verification: >
      `evidence/o5/runs_table.md`：每次 run 一列，含 run 時間、起始狀態分類（兩法結果）、是否合格、回傳後狀態；合格數與缺口數明列。若有 `mail_receive_v2`，另附與舊 `mail_receive` 同狀態下的對照（無法對照則寫理由）。有缺口者必須有 `unverified.md` 對應條目與 R3 逐字裁示，否則本 outcome 為 RED。
  - id: O6a
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition        # 範圍：O1 中函式為 daily_get 且 disposition＝fix 的 finding
    statement: >
      商店每日免費禮物（daily_get）的**終態**：O1 中 daily_get 且 fix 的 finding 被落實；沒有此類 finding 時，記錄空集合核對表。已知線索（不是結論）：Detail 內 `ClaimFreeDailyGift fail` 10-30 共 5 筆、10-31 共 2 筆，主 log 為 0；`_claim_free_gift` 已有 `if not (step2 and step3): return False` guard。結尾為 timeout 或「無結尾」的 daily_get 事件段，disposition 依 O1(4)。修法限制同 O5a（獨立新函式、R2、C4）。
    verification: >
      `evidence/o6/` 含：daily_get 全部 finding 的 disposition 表；每個 fix finding 對應的 diff（含 E3／落地 sha256 比對）與 harness 實機 log＋截圖（兌換處的「免費」鈕轉為「已兌換」之前後截圖）；或空集合核對表。
  - id: O6b
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      daily_get 的**領取路徑**：run 前先截圖判定當日免費禮物是否可領（C8 兩法）。可領 → 走過「可領→已兌換」並附前後截圖；已領過或不可領（兩法一致）→ N/A 為成立條件之一，依 C8 二元判定：寫入未驗證清單；缺 R3 逐字授權或缺 `unverified.md` 條目者為 RED。
    verification: >
      `evidence/o6/` 含：pre 截圖與 C8 兩法記錄；前後截圖，或 N/A 記錄＋`unverified.md` 條目＋R3 逐字裁示。
  - id: O7
    kind: fix
    audit_ref: O2
    covers: all-fix-disposition
    statement: >
      O2 中 disposition＝fix 的 finding（含 G5 呼叫點未經逐字許可）被落實；修法落入 O4／O5／O6 的函式者，以那些 outcome 的 diff 為證。O2 的 finding 若沒有任何 O4–O6 outcome 明確承接其修法，disposition 只能是 accept／defer，defer 引用 R4（R4 範圍含 O2）。此處另核對 C1–C3、C6、C9：PokeCard.py 最終狀態與 `rulings.md` 的逐字裁示一致，備份與基準副本存在，檢查清單六組逐組有具體結論，IDE 在改動期間為關閉，非目標程式 sha256 manifest 前後相同。
    verification: >
      `evidence/o7/` 含：`rulings.md`（逐字，含 R1–R4 與 R2 展示的 diff 全文）、備份路徑與檔案數／總位元組、改動前後 PokeCard.py sha256、完整 diff（`<` 刪除行僅可出現在裁示為「還原」所需的呼叫點那一處，其餘 0 行；若 R1／R2 皆未取得，則 diff＝0 行）、`checklist.md`（群組 1、2、3、4、5、8 各一段，每段引用具體 diff 片段）、`compile()` 語法檢查輸出、改前後 `def` 數量差＝新增函式數、IDE 關閉紀錄、`manifest_before.txt`／`manifest_after.txt` 逐行比對輸出（0 差異）。
  - id: O8a
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      （本 outcome 的實質範圍刻意比 covers 更廣：不分 disposition，O1 的**全部** finding 都要寫入 item。）
      O1 的每個 finding 都以「事實／不能說／待裁示」三段寫入某個 item；`items/todo-daily-reward-rerun-20261031.md` 內混在一起的兩個症狀（任務面板開啟慢；逐分頁完成判定）拆成各自獨立的 item 並互相連結；`evidence/unverified.md` 中屬 O1 的條目同步寫入對應 item 的待裁示。
    verification: >
      finding→item 章節對照表，筆數＝O1 的 finding 總數；Glob 可見拆分後兩個 item，原 item 頂部有互相連結。
  - id: O8b
    kind: fix
    audit_ref: O2
    covers: all-fix-disposition
    statement: O2 的每個 finding（含判定依據非畫面樣板、「可證明領完」為否、G5）都以三段寫入某個 item，未驗證條目同步寫入待裁示。
    verification: finding→item 章節對照表，筆數＝O2 的 finding 總數。
  - id: O8c
    kind: fix
    audit_ref: O3
    covers: all-fix-disposition
    statement: >
      O3 的每個 finding（O3 自 O1 重列者不重複計，以 O1 的條目為準並在 O3 表註明）都以三段寫入某個 item；結論回寫 `STATE.md` 索引列與 `runtime/PROCESS_LOG.md`；本機 MEMORY 未變動；最終回報置頂含 `unverified.md`。
    verification: >
      (1) finding→item 章節對照表，筆數＝O3 獨有 finding 總數；(2) STATE.md 有對應新增列、PROCESS_LOG.md 有本次條目；
      (3) 因果用語檢查：對 O8a–c 涉及的 items 與 `evidence/**` 內 findings 文字，Grep 凍結詞表「所以|因此|原因是|根因|導致|造成|因為|由於|→」，`evidence/causal_words.txt` 逐條列出命中行與判定；每條因果句必須引用能推出該因果的 log 行或截圖檔名，否則改寫為「不能說」；
      (4) MEMORY 目錄（`<USER-HOME>\.claude\projects\C--ClaudeCode\memory\`）檔案清單與各檔 sha256，執行前後比對；有差異的檔逐一附 mtime，並證明本計畫的寫入工具呼叫清單（`evidence/runs.md`）不含該路徑：證明成立者記為「非本計畫造成」（MEMORY 為多 session 共用），不判 RED；證明不成立者才是 RED（本計畫不新增也不修改任何 MEMORY 檔）；
      (5) 最終回報置頂含 `unverified.md` 清單與「本次修改 0 項／N 項」。
completion: all outcomes GREEN

## 修訂記錄
- v2（2026-11-01）：第 1 輪 QA 不核准，依其 P1–P5 整份重寫。尚未執行，非 contract-amend。
- v3（2026-11-01）：第 2 輪 QA 不核准，依其 1–6 整份重寫（尚未執行，非 contract-amend）：
  - A1／A2 錨點更正：Detail `ClaimAllMail fail` 歸屬 account2 為 34（全日 35，account1 的 1 筆在 16:23:13）；account1 `daily_reward` 自 15:56:19 至 16:10:25 共 41 tick，以 16:00:53 `daily_reward done` 切段為 8＋33。（起草時以 log 實算確認：Detail 算法一 a2=34／a1=1，窗內算法二=34，Status 歸屬 41＝8＋33。）
  - Detail 歸屬規則改寫：反轉不排序、最近前方 `accountN run.`、`PokeCard start` 切斷、done 切段，並加第二個獨立算法。
  - R1–R4 改為 E1／E3 的逐 diff 裁示，解除 O1(4)／O5 的死結；O5 改為「合格 run」計數並定義四類起始狀態判準。
  - N/A 給兩法客觀判準（C8），O4／O5／O6 對稱拆 a／b，新增未驗證清單與 completion 例外條款。
  - O4 張數公式依 `walk_pass` 的 break 修正，補獨立「無待領列」檢查欄，補還原分支驗證，不預設 v2 為成因。
  - D6–D12：O2 加「可證明領完」欄與「無」的證據；O1 加完成標記表；O3 移除「不存在」並定義信號量；R2 綁定具體 diff；C4 對新函式以舊對應函式為基準；audit_ref 單一化（O3 重列 O1 的信箱 finding，O7 改指 O2）；C9 非目標 .py sha256 manifest。

- v3.1（2026-11-01）：第 3 輪 QA 不核准（D1–D12），整份修正（尚未執行）：D1 失敗行逐段歸屬加函式對應表、兩算法分工、已知重疊合計比對、A1 窗改 16:44:00；D2 O2 凍結 Grep 增 G6–G8（含 `"check": lambda`、全部 return、`final_ok = True`），總量改不重複行；D3 更正「mail_receive 沒有 done 行」（PokeCard.py:1182 有，兩日 log 零次；`daily_reward done`／`mail_receive done` 只是彈窗確認不等於領完），結尾 enum 加「done後同帳號再入同函式」並定義一次完成／被取代，新增錨點 A3（10-30 account2 16:22:50 done→16:23:14 再入，起草時已實查）；D4 O8 拆 O8a／b／c 各單一 audit_ref；D5 O4a 補 `visited>=2` 與張數公式的無 break 分支；D6 completion 恢復 `all outcomes GREEN`，N/A 改為 O4b／O5b／O6b 的二元成立條件；D7 引句出處更正；D8 MEMORY 改為前後 sha256 相同；D9／D12 R4 範圍擴到 O1–O3 且題目須寫明後果；D10 重列 finding 的 disposition 須一致；D11 起始分類只用首屏，點擊後結果改「事後確認欄」。

- v3.2（2026-11-01）：第 4 輪 QA 不核准（B1–B6），窄修（尚未執行）：B1 結尾欄加固定判定順序 (i)–(v)、補回 `多tick完成`、正常接續表寫死；B2 重疊群改比「去重後不同失敗行」的聯集；B3 R4 改在任何 finding 指派 disposition 前問，E0 disposition 欄留空；B4 O2 依據列舉加「不適用（非完成判定）」及封閉理由清單、加 `run_flow` 範圍外聲明；B5 O4b／O6b 改二元；B6 C9 與 MEMORY 比對加 mtime＋寫入清單證明「非本計畫造成」；另：檔首版本對齊、資料範圍補多 session／跨午夜說明與「同 session 內才比時間窗」、episodes.csv 加來源欄、O1(4) 改引 O5a 三件套、O8a 註解移入 statement。

## Evidence
（執行前為空，執行中／後填寫）
