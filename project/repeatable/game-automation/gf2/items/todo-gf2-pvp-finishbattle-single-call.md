# gf2-pvp-finishbattle-single-call（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-pvp-finishbattle-single-call`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-pvp-finishbattle-single-call/`（20 個文字檔）。
- 個資已換成佔位符。

---

# gf2-pvp-finishbattle-single-call — `MissionPVP()` 的 `FinishBattle()` 在 if/elif 鏈被重複呼叫（最多 3 次）

來源：2026-10-22 `/project-run 找一個有把握的問題修正，如果是點擊流程最好是可以修改成 STATE FLOW`（第二次執行；第一次是 `plans/gf2-blessing-limit-state-flow/`）。
關聯：`project/repeatable/game-automation/gf2/`（`runtime/wait-click-fails.md` 的 `1753844625145.png` 各日記錄、`items/todo-missionpvp-numberocr-slow-gap.md`）。

## 0.5 治理判斷
沿用既有 repeatable 專案 `project/repeatable/game-automation/gf2/`；收尾寫該專案 `STATE.md`／`runtime/PROCESS_LOG.md`／`runtime/wait-click-fails.md`，不寫 MEMORY。

## 為何不是 STATE FLOW
本項是「同一函式被重複呼叫」的程式缺陷，不是「條件性元素被當必然步驟」；`FinishBattle` 內部是一場戰鬥的長流程，改 STATE FLOW 範圍更大，本次不做（最小幅度）。另一個候選「一鍵領取→領取全部」（`1754359655007.png`）因無法證明「無可領取報酬」標籤與彈窗是否出現的因果（成功案例無畫面），信心不足，不採用。`Nikke.py` 有同名函式與類似重複呼叫，**不在本次 targets，不處理**，不得視為已涵蓋。

## 背景（事實，起草時已查，QA 第 1 輪已抽查核實）
- `GF2.py:655/658/660`（`MissionPVP()` 內）：
  ```
  if (FinishBattle("1753844625145.png") == "Win"): ...
  elif (FinishBattle("1753844625145.png") == "Lose"): ...
  elif (FinishBattle("1753844625145.png") == "NoEnter"): ... break
  ```
  每個條件各呼叫一次，所以回傳 `NoEnter` 時呼叫 3 次、`Lose` 時呼叫 2 次（第 2 次是再打一場，只有它再回 Lose 才會寫 `Mission_FinishBattle Fail`；第 1 次回 Lose 不寫任何 `Mission` 記錄）。`FinishBattle`（`GF2.py:165`）開頭是 `pic_click(EnterPic, wait 10)`＋`sleep(25)`。
- 型態 A（進不去對手列表）：`EnterPVPBattle_WhileForceBreak` 後固定 3 筆 `[pic_click][wait] Failed: 1753844625145.png`，間隔約 47 秒，之後 `MissionPVP battle limit reached.`。10-22 09:32:53／09:33:40／09:34:27→09:35:04；10-21 07:22:56／07:23:43／07:24:31→07:25:07。NAS 09-30～10-20 有 Failed 的 5 天（09-30、10-10、10-13、10-19、10-20）每日恰 3 筆且 `EnterPVPBattle_WhileForceBreak` 恰 1 筆。
- 型態 B（`battle limit reached` 但 Failed=0）：NAS 另有多天 limit≥1 而 Failed=0、Enter 版 ForceBreak=0——代表第 1 次呼叫的 wait 點擊成功、但 `1753838636249.png` 未出現而回 `NoEnter`；此時第 2、3 次呼叫**可能真的再次進入戰鬥**。
- Lose 歷史實例：**目前無已確認的 PVP Lose 實例**。`FinishBattle_WhileForceBreak`（`FinishBattle` 內 150 次迴圈用盡後回 `Lose`）在 NAS 10-06、10-08 各 1 筆，但前後 log 顯示都緊接 `Guild_Complete guild daily mission`／`Guild_Guild end`（10-06 06:35:50、10-08 06:26:53），屬 `GF2.py:355` 的 Guild 呼叫，**不是 PVP**。`FinishBattle Fail` 全期間 0 筆**不能**證明 PVP Lose 未發生（第 1 次 Lose 不寫該行）。故 Lose 時多打一場為理論風險，無歷史實例佐證。
- `GF2.py:355` 另有一處單次呼叫 `FinishBattle("1753838602480.png")`，不受影響。

## Contract
objective: `MissionPVP()` 每次戰鬥嘗試只呼叫一次 `FinishBattle`，以其回傳值判斷 Win／Lose／NoEnter；移除 `NoEnter` 時多餘 2 次呼叫與 `Lose` 時多餘 1 場戰鬥。不改 `FinishBattle` 本身、不改 wait 為 exist、不改其他呼叫點。
inherits: project/repeatable/game-automation/gf2（AGENT 規則 1/3/4/5/6/7/8）
targets:
  - plans/gf2-pvp-finishbattle-single-call/**
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/GF2.sikuli/GF2.py
  - project/repeatable/game-automation/gf2/STATE.md
  - project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/gf2/runtime/wait-click-fails.md
outcomes:
  - id: O1
    kind: audit
    statement: 窮盡檢查歷史主 log：(a) 每日 `1753844625145.png` Failed 筆數是否 = 3 × `EnterPVPBattle_WhileForceBreak` 筆數；(b) 每個 `battle limit reached`≥1 的日子分類為型態 A（有 Failed）或型態 B（無 Failed），並記錄型態 B 與 `FinishBattle_WhileForceBreak`≥1 的日子在該筆記錄前後的 log 行為（每筆 FinishFB 須標註 Guild 或 PVP）；(c) 窮盡列出 `GF2.py` 內所有 `FinishBattle(` 出現位置。
    scope: (a)(b) NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\GF2_*_Log.txt` 全部檔案（起草時 21 檔，09-30～10-20）加本機 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\GF2_*_Log.txt` 全部檔案（起草時 2 檔，10-21、10-22）；總量以執行時 `evidence/list.txt` 的行數為準，同一日期兩處皆有時取 NAS 並於 list.txt 該行註記 overlap，不重複計數。(c) `GF2.py` 於編輯前的快照（O1 必須先於 O2 的編輯完成，起草時 `FinishBattle(` 為 5 處：1 個 def 加 4 個呼叫）。
    verification: `evidence/list.txt` 行數 = `evidence/o1-scores.txt` 行數 = 檔案總數（checked 必須等於總數）。`o1-scores.txt` 每檔一行，欄位固定且 pattern 明定：Start（`GF2_Start`）、Failed（`Failed: 1753844625145`）、EnterFB（`EnterPVPBattle_WhileForceBreak`）、FinishFB（`FinishBattle_WhileForceBreak`）、BackTitleFB（含 `WhileForceBreak` 但不含前兩者者）、Limit（`battle limit reached`）、FBFail（`FinishBattle Fail`）、型態（A／B／—）。判定式只用 Failed 與 EnterFB：不符「Failed = 3×EnterFB」的日子逐一列為 finding；全數符合則記一筆「無例外」。`o1-gaps.txt`：每個 EnterFB≥1 的日子列出 3 筆 Failed 的時間戳與相鄰間隔、以及其後 `battle limit reached` 時間戳。`o1-typeB.txt`：每個型態 B 日與每個 FinishFB≥1 日，附該筆 `battle limit reached`／`FinishBattle_WhileForceBreak` 前後各 12 行原文（含時間戳）。`o1-typeB.txt` 中每筆 `FinishBattle_WhileForceBreak` 須附 `[Guild]` 或 `[PVP]` 標籤（依前後 12 行內的 `Guild_`／`MissionPVP` 標記；兩者並存時取時間上最近的前一行標記並引原文；兩者皆無時標 `[UNKNOWN]` 並列為 finding）。`o1-callsites.txt` 行數必須等於編輯前 `grep -c "FinishBattle(" GF2.py`，每行附「是否在註解內」欄。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: |
      `GF2.py` 第 655–662 行（現況 8 行，含 `break`）改成下列 9 行（第 654 行以前、第 663 行以後逐位元組不變；檔案由 837 行變 838 行，LF 換行，UTF-8 無 BOM）。最終縮排的絕對空格數如下，預期檔必須由腳本以 `' ' * N` 組字串產生，不得從本 .md 複製貼上：
      第 1 行（16 空格）`fb_result = FinishBattle("1753844625145.png")`
      第 2 行（16 空格）`if (fb_result == "Win"):`
      第 3 行（20 空格）`success_count += 1`
      第 4 行（20 空格）`common.savelog(1,'Mission',"FinishBattle success count: " + str(success_count))`
      第 5 行（16 空格）`elif (fb_result == "Lose"):`
      第 6 行（20 空格）`common.savelog(1,'Mission',"FinishBattle Fail")`
      第 7 行（16 空格）`elif (fb_result == "NoEnter"):`
      第 8 行（20 空格）`common.savelog(1,'Mission',"MissionPVP battle limit reached.")`
      第 9 行（20 空格）`break`
      （第 3、4、6、8、9 行的文字與原第 656、657、659、661、662 行相同。）
    verification: |
      【編輯前閘門】(P1) 執行中判據：以 `Get-CimInstance Win32_Process` 取 java/javaw 的 CommandLine，篩選條件寫成 `CommandLine -match '(?i)sikulix' -and CommandLine -match '(?i)GF2' -and CommandLine -match '\s-r\s'`，輸出原文入 evidence，必須 0 筆；並檢查 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt` 必須不存在（主 log 顯示該鎖檔於每輪結束時被刪除：`RemoteRun_lock.txt deleted.`，故不存在＝無 run 進行；若存在則停止並等待，不編輯）。空白 IDE（無 `-r`，PID 4336，自 10-19）屬已知問題，不處理。(P2) 編輯前 `GF2.py` sha256 與 `evidence/GF2.py.before` 相同（起草時 `f7b32f177fe7c57a…`），行數 837。
      【編輯後核對】(1) 位元組級：由 `GF2.py.before`（取 654 行以前、新 9 行、663 行以後）以腳本產生 `GF2.py.expected`，與實際 `GF2.py` 逐位元組比對須 0 差異；行數 838；無 0x00–0x08／0x0B／0x0C／0x0E–0x1F 控制字元（本專案曾被寫入工具吃掉反斜線，須掃）；無 CR；`diff GF2.py.before GF2.py` 只出現第 655–662 區段。(2) 語法：Jython（`D:\Tools\sikulixide-2.0.5.jar`）編譯整份 `GF2.py` 成功；負向對照（把 `fb_result = ` 行縮排改成 20 空格）須編譯失敗，證明檢查有效。(3) 行為 stub 測試（`evidence/stub_test.py`）：從 `GF2.py.before` 抽出第 655–663 行（9 行：if/elif 鏈 8 行＋`battle_count += 1`）作舊文字、從實際 `GF2.py` 抽出第 655–664 行（10 行：9 行新碼＋`battle_count += 1`）作新文字（皆由檔案抽取，不手抄；兩段首行縮排皆 16 空格）。腳本須斷言：舊文字首行以 `if (FinishBattle` 開頭、新文字首行以 `fb_result =` 開頭、兩段末行皆為 `battle_count += 1`。兩段整體縮排統一，包進同一個 stub 的外層 `while True:` 迴圈內（以 `exec` 執行，使 `break` 可驗）；片段之後由 harness 附加哨兵行 `_iter_done = True` 再 `break`，Win／Lose 斷言 `_iter_done` 為 True（走到片段之後），NoEnter 斷言 `_iter_done` 為 False 且 `battle_count` 未增（break 在片段內生效），stub `FinishBattle` 記錄呼叫次數並回傳 Win／Lose／NoEnter。斷言：舊文字呼叫次數 1／2／3（證明 bug 被重現）；新文字皆 1；Win：`success_count` +1、`battle_count` +1、savelog 為 `FinishBattle success count: N`、迴圈繼續；Lose：`battle_count` +1、savelog `FinishBattle Fail`、迴圈繼續；NoEnter：savelog `MissionPVP battle limit reached.`、break 生效（`battle_count` 不增，與舊碼一致）。(4) 其餘 `FinishBattle(` 呼叫點（355 行）與 `def FinishBattle` 區塊位元組不變。
      【已知行為變更（須在 Evidence 與 STATE 原樣揭露）】(L1) 舊碼在 `NoEnter` 後再呼叫 2 次 `FinishBattle`，其結果被丟棄（沒有分支處理第 2、3 次的 Win，也不計入 `success_count`）；型態 B（Failed=0 的 limit 日）這 2 次可能真的再打戰鬥，新碼不再有。(L2) `Lose` 舊碼會再打一場，新碼不會；PVP 路徑目前無已確認的 Lose 歷史實例（10-06、10-08 的 `FinishBattle_WhileForceBreak` 屬 Guild），此為理論風險，不推論實際影響；O1 `o1-typeB.txt` 對每筆 `FinishBattle_WhileForceBreak` 以前後 12 行內的 `MissionPVP`／`Guild_` 標記註記 Guild 或 PVP，註記以原文為證。(L3) 型態 A 日預期少 2 筆 `1753844625145.png` Failed、約少 94 秒；型態 B 日預期少 2 次 `FinishBattle` 呼叫的耗時（各至少 25 秒 sleep 加 exist 探測），數字以 O1 實測為準。(L4) `Nikke.py` 不在範圍。
      【限制聲明】本 outcome 只證明程式碼改動正確與邏輯符合設計，不得宣稱已修好——該證據要等下次真實排程遇到 `EnterPVPBattle_WhileForceBreak` 後查主 log：該圖 Failed 應為 1 筆（不是 3）、之後直接 `battle limit reached`。狀態一律寫 `deployed-unverified`。不 commit `GF2.py`（AGENT 規則 6，須使用者同意）。
completion: all outcomes GREEN

## 修訂記錄
（尚未執行；Contract 於 QA 審核期間修訂，無需 `contract-amend:`）
- 第 1 輪 QA（不核准）：修 D1（Lose 歷史實例：以 `FinishBattle_WhileForceBreak` 為判據，改寫 L2）、D2（ForceBreak 三種 pattern 分開、判定式只用 Enter 版）、D3（型態 A／B 分類、L1／L3 補述）、D4（縮排改絕對空格數加腳本產生）、D5（stub 納入 `battle_count`、包住 while、由檔案抽取）、D6（P1 判據與 regex 明定）、D7（O1 先於編輯、overlap 處理）、D8（Nikke.py 不在範圍）。
- 第 2 輪 QA（不核准）：修 D1′（stub 取行改為舊 655–663／新 655–664，加首行與末行斷言，包進外層 while）、D2′（10-06、10-08 的 `FinishBattle_WhileForceBreak` 經 log 前後文查證屬 Guild，非 PVP；背景與 L2 改寫為「無已確認 PVP Lose 實例」，`o1-typeB.txt` 增 Guild／PVP 標籤，`o1-callsites.txt` 增註解欄）。
- 第 3 輪 QA（核准）：D1′、D2′ 確認落實；執行前順手補 D1″（stub 哨兵 `_iter_done` 使迴圈可終止並區分 break）、D2″（Guild／PVP 標籤並存／皆無的規則）。

## Evidence
執行日 2026-10-22。所有檔案在 `evidence/`。狀態：**deployed-unverified**（程式碼已改、工作區 `GF2.py` 未 commit、尚未經真實排程驗證）。

### 欄位摘要（CONTRACT.md 格式）
- outcome: O1 / checked: 23 / enumeration: evidence/list.txt / findings: 無例外（Failed=3×EnterFB）；F1 `FinishBattle_WhileForceBreak`×2（10-06、10-08）屬 Guild，disposition: accept；F2 型態 B 13 天舊碼多餘呼叫，disposition: fix（由 O2 消除）。
- outcome: O2 / evidence: evidence/diff.txt、GF2.py.expected、compile-result.txt、compile-negative.txt、stub-result.txt / status: deployed-unverified。
- 偏離判斷（Doctrine 7）：Contract O2 verification (2) 字面「改 20 空格」與實測不符，改用 18 空格使負向對照確實失敗，檢查更嚴格、非放寬；Contract 字句不另做 `contract-amend:`，以本段為準。

### O1（audit，先於編輯完成）
- 檔案總數 23：`list.txt` 23 行 = `o1-scores.txt` 23 行（NAS 21 檔 09-30～10-20＋本機 2 檔 10-21、10-22，無 overlap）。欄位定義在 `o1-columns.txt`。
- (a) 判定式 Failed = 3×EnterFB：23 檔全數成立，`o1-findings.txt` = 「無例外」。EnterFB=1 的 7 天（09-30、10-10、10-13、10-19、10-20、10-21、10-22）Failed 皆 3，間隔見 `o1-gaps.txt`。
- (b) 分類：型態 A 7 天（上列）；型態 B 13 天（10-01、02、04、05、06、07、09、11、12、15、16、17、18），無 limit 3 天（10-03、10-08、10-14）。`o1-typeB.txt` 含各型態 B 日與 FinishFB 日前後 12 行原文。FinishBattle_WhileForceBreak 全期間 2 筆（10-06 06:35:50、10-08 06:26:53），皆標 `[Guild]`（時間上前一行為 `Guild_Get guild reward`）；**無已確認 PVP Lose 實例**。`FinishBattle Fail` 全期間 0 筆。
- (c) 編輯前 `FinishBattle(` 5 處（`o1-callsites.txt` 5 行 = `grep -c` 5）：165 def、355 Guild 呼叫、655/658/660 為本次目標；皆非註解。

### O2（fix）
- 閘門 P1：`p1-java.txt` 僅 PID 4336（`sikulix.jar`，無 `-r`，已知空白 IDE）；篩選式比對數 `p1-match.txt` = 0；`RemoteRun_lock.txt` 不存在（`p1-lock.txt`）。P2：編輯前 sha256 `f7b32f177fe7c57a…`，837 行，與 `GF2.py.before` 相同。
- 編輯：由 `build_expected.js`（node；本機 python 為 Store 空殼）以 `' '.repeat(N)` 組出 `GF2.py.expected`，複製為 `GF2.py`；`cmp` 逐位元組一致；838 行；CR 0；控制字元 0；無 BOM；`diff.txt` 僅 655–661 區段（新增 fb_result 賦值 1 行、三個條件改用 `fb_result`）；編輯後 sha256 `cc0cf4c489d480de…`。
- 語法：Jython（SikuliX 2.0.5 jar，Java 1.8.0_511）編譯 `COMPILE OK`（`compile-result.txt`）。負向對照：**Contract 原寫「縮排改 20 空格須失敗」不成立**（20 為合法的外層縮排層級，實測仍 OK）；改用 18 空格（非任何外層層級）→ `unindent does not match any outer indentation level`（`compile-negative.txt`），證明檢查有效。
- stub 行為（`stub_test.py`、`stub-result.txt`，Jython 執行，片段由檔案抽取）：舊文字呼叫次數 Win 1／Lose 2／NoEnter 3（重現 bug）；新文字皆 1；新 Win：success_count 1、battle_count 1、log `FinishBattle success count: 1`、迴圈走完；新 Lose：battle_count 1、log `FinishBattle Fail`；新 NoEnter：log `MissionPVP battle limit reached.`、break 生效（battle_count 0、`_iter_done` False）。FAILS=0。
- 其餘呼叫點：`diff.txt` 顯示 355 行與 `def FinishBattle` 區塊未變動。

### 已知行為變更（原樣揭露）
- L1：舊碼 NoEnter 後多呼叫 2 次，結果被丟棄；型態 B 13 天這 2 次可能真的再打戰鬥，新碼不再有——實際舊碼行為以 log 為準，未推論。
- L2：PVP Lose 舊碼會再打一場、新碼不會；無歷史實例，屬理論風險。
- L3：型態 A 日預期少 2 筆 `1753844625145.png` Failed、約少 94 秒。
- L4：`Nikke.py` 未處理。

### 限制聲明
僅證明程式碼改動與邏輯正確，**未證明已修好**。真實驗證：下次排程出現 `EnterPVPBattle_WhileForceBreak` 時，主 log 該圖 Failed 應為 1 筆（不是 3），之後直接 `battle limit reached`。`GF2.py` 未 commit（AGENT 規則 6，待使用者同意）；工作區 `GF2.py` 另含先前 blessing 與 dispatch 的未 commit 變更。
