# CHANGELOG — game-fix

## 2026-12-14 接入點分層判斷、檢查時點移到上實機前

- simply-check 修正：AGENT.md 重複的點合併、出處範圍句補 2026-11-22 原話；規則 6 與 SPEC 規則表第 6 列的檢查時點句改為指向流程第 3 列。 另刪 AGENT.md「立刻套用」與 git 指向點、`--all` 專案清單改為只記原話涵蓋的兩項、規則 10／19 的 item 連結改為 done- 檔名。

- 流程表第 3 列：flow-check、`/initiative` 自檢、simply-check 都在上實機前完成（含改已接入的函式），simply-check 回答行記在該遊戲 item 尾端；加前置或復原時先判斷屬遠端機層還是某遊戲層，遠端機層接在共用入口（`OpenRemote`／`RunCMD`）。
- 流程表第 6 列迴圈改回第 3 列；規則 6 末句改為指向流程第 3 列。
- SPEC-game-fix.md 規則表第 6 列（指向 §3 流程行）與 §3 同步；原話見 `history/requirements-raw.md` 2026-12-14 節。

## 2026-12-13 處理問題時一併整理散落的 SPEC

- 規則 13 末尾加一句；SPEC 第 2 節同列同步（原話見 `history/requirements-raw.md`）。
- 同日 /simply-check game-fix 判 no 後刪除無出處限制：規則 7 的離線比對句、6A 的「本次新寫」、flow-check 的「改碼前」時點（改為改完後跑，腳本只列與快照不同的函式）、SPEC 第 5 節過時的偵察骨架條。
- SPEC 第 2 節規則 6、7、10 三列補上 SKILL 已有而漏寫的內容，§3 `--all` 段補 observation-check.ps1（使用者：「好，補上」）。

## 2026-12-09 下 /game-fix 即授權改碼

- 規則 6 末句改為：下 `/game-fix` 就是授權改碼；不改程式時使用者用 `/game-log-review`（原話見 `history/requirements-raw.md`）。

## 2026-12-05 Ankulua 納入、遠端殘留清理（使用者：「都做」）

- 流程步驟 9 加「測試在遠端機開出的東西」；SPEC §3 同步。
- 新增 `references/sop-ankulua.md`；`/game-fix`、`/game-log-review` 加 `gf`／`ankulua` → ankulua-gf、`gf2` → GF2；兩份 SPEC 同步。
- 新增持鎖工具 `work-script/sikulix-lock-holder/`（手動建的鎖會被 game-scheduler 清掉）。
- `commands/game-log-review.md` 的 workflow-backup 副本缺規則 9，已與 `~/.claude/commands/` 同步；SPEC-game-log-review 補規則 9 列。
- simply-check 第一次 `no`（三處重複）：sop-ankulua.md 改指向 AGENT.md、不重抄；別名只留指令檔一處；`--all` 在指令檔只留指向。另修 SOP 讓載入失敗時會放鎖卻沒關遊戲的步驟、拿掉 LockHolder.py 的原因備註、SPEC-game-log-review 規則 9 出處改指 nikke item。複驗 `simply-1 | yes`。
- 遠端殘留掃描：09:06 遠端桌面沒有開著的視窗。

## 2026-12-01 積極度通則加「每次提問前」

- 起因：Nikke 的 --all 在提問前沒用 /initiative 審核修法，拿錯誤說法問使用者。通則原本只綁開工前、收尾前。改為開工前、每次 AskUserQuestion 提問前、收尾前（候選 B，不在規則 12⑥ 複製內容）；SPEC §1.5 同步。

## 2026-12-01 掃到其他專案的 item 搬到負責專案

- 使用者要求 game-fix 與 game-log-review 都做：規則 2 加搬移句、`--all` 範圍段加「搬到負責專案的 items/」、game-log-review 規則 8、兩份 SPEC 同步。SPEC-game-log-review 校對方式刪掉已無出處的「出處限 history」。

## 2026-12-01 規則整併（使用者裁示：「17 併進 13（建議）,18 的 XxxNew 并進 6（建議）,14 併進 8」）

- 舊規則 14（沒有 ExitAPP 不能放鎖）→ 併入規則 8 的 (c)；舊規則 17（運作細節進常駐文件）→ 併入規則 13；規則 18 的 XxxNew 做法句 → 併入規則 6。
- 規則號不重排：缺 5、9、14、17。各專案文件內的現行引用已改（規則 17→13、規則 14→8(c)）；歷史紀錄保留舊號。

## 2026-11-22 simply-check 第三輪（references 逐條口語詢問）

依使用者逐條裁示（出處：history/requirements-raw.md 第 9–31 條）：
- 刪除（使用者答刪掉／記在遊戲專案／重複）：限時活動週四更新日慣例與邊界清單、import 禁令、捲動找目標禁令（兩份）、轉場截圖禁令、CapturePic 反向禁令與 SaveShot 範本、.bat /d、semaphore 整節與前置確認、殘留必清重複條、PokeCard .skl／視窗兩條、方法論 6、觀察段（含收錄門檻）、有界重試「3 次 3 秒」數字、§7 git／部署字樣。
- 改寫：方法論 1 改為使用者原話「程式碼非必要不留註解；需要說明記錄在遊戲專案」。
- 歸屬遊戲專案：import 規則→nikke＋gf2、轉場截圖→pokecard、PokeCard .skl→pokecard、大廳導航→nikke（原話記各自 USER-PROMPT.md）。
- 保留（使用者答留著）：固定座標、猜變數、裁圖兩條、清乾淨、不順便改、dwData、卡住查彈窗。

## 2026-11-22 simply-check 清理

/simply-check game-fix 回 no；使用者選「全部刪掉」。已刪 references 內無使用者原話出處或與已裁示衝突的句子：快照保留 3 份與 90 分鐘、guard 指向、接進主流程需許可、單跑結束三件事與排程避讓、grep CapturePic 對帳、中途提問類（存檔提示、終止行程先問）、git add 規則（7.2）、檔尾 toggle 改回註解與補跑 ExitAPP、semaphore 不強行執行、限時活動「不新增動作」與一行指標註解、CHANGELOG 6A「既有程式碼只記候選」。

## 2026-11-22 simply-check 第二輪清理

複驗仍 no。使用者裁示：原話只認 game-fix 自己的 history，散在各專案的不算。已刪 references 內 game-fix 沒有原話出處的：XxxNew 固定寫法五條、關編輯器的偵測與核對細節、快照拒絕門檻與 GF 證據規則與時限守則、相似度 0.90 與週四未裁示題與 commit 前先問、timeout 2～3 倍重跑門檻、sec=0 掃描、java Stop-Process 處理（§7.1）、過時的「已 push」字句。

## 2026-11-02 建立（由專案 sikulix-maintain-method 轉成 skill）

使用者指示：把 `/game-fix` 指向的專案整理成附 slash command 的 skill；command 是入口、內容放 skill；內容轉移確認後刪除專案；流程新增「跑完關遊戲」與「拿掉測試用 code 和測試用截圖」兩項。

搬遷對照（原專案 `project/repeatable/game-automation/sikulix-maintain-method/` → 本 skill）：

| 原檔 | 現在位置 | 備註 |
|---|---|---|
| `agent/AGENT.md`（讀取順序＋5 條硬性規則＋收工前） | `SKILL.md`「讀取順序／硬性規則／邊界」 | 併入並新增規則 6～8 |
| `INDEX.md`（定位表＋檔案地圖＋真相優先序＋未來方向） | `SKILL.md`「適用範圍／檔案地圖／邊界」 | 真相優先序與未來方向見下方補充 |
| `sop-default-fix-flow.md` | `SKILL.md` 流程表＋`references/fix-flow-details.md` | 流程表由 0～8 改為 0～10（新增 7 關遊戲、8 拿掉測試碼、9 清測試截圖） |
| `agent/PROJECT.md` | `references/patterns-and-methods.md` | 逐字搬遷 |
| `sop-run-validate.md`、`sop-template-recapture.md`、`sop-nikke-limited-event-recapture.md`、`sop-known-good-snapshot.md` | `references/` 同檔名 | 逐字搬遷 |
| `requirements-raw.md`、`runtime/RESUME.md`、`runtime/PROCESS_LOG.md` | `history/` 同檔名 | 逐字搬遷 |

補充（原 INDEX.md 的兩段，原樣保留於此）：

- 真相優先序：0＝各腳本原始碼（`PokeCard.py`／`Nikke.py`／`GF2.py`／`GF.py`）與真實排程 log（唯一權威，任何 pattern 描述都要能對應具體原始碼位置與真實 log 證據）；1＝`references/patterns-and-methods.md`；2＝各腳本自己的 `runtime/PROCESS_LOG.md`。
- 未來方向：pattern 累積到一定數量、且經過至少一次「用 pattern 成功預判／診斷另一支腳本問題」的驗證後，可再考慮拆成專門的 pattern skill（例如 `game-sikulix-statemachine-patterns`）。
- 2026-11-03 新增流程步驟 6A「重複片段檢查」＋工具 `work-script/sikulix-dup-check/dup-check.ps1`（使用者要求：檢查程式有沒有重複片段可抽成 function 方便管理）。對 Nikke.py 唯讀實測可跑（約 4 秒，回報 12 組以上重複）。規則見 SKILL.md。
- 專案原先登記的建立日期 2026-09-13；2026-09-22 納入 3 份跨腳本 SOP；2026-10-01 加 known-good；2026-10-18 預設處理模式；2026-11-02 轉為本 skill。

- 2026-11-05：流程表新增「開工前裁示」——有需裁決事項先用 AskUserQuestion 口語化詢問，結論記進 item 後才進步驟 0。

- 2026-11-05：`references/sop-nikke-limited-event-recapture.md` 新增「週四更新日慣例」——`MissionSpe()` 拆成 `MissionSpeEndDate`（活動結束日，不改）與 `MissionSpeMissionEndDate`（MISSION 段每週四更新；更新當天先暫停、使用者看完換圖成功後填下一個週四）。使用者要求把這個行為記成慣例流程。

- 2026-11-09：SKILL.md 新增硬性規則 9（無關內容搬走／移除一律先封存到 `\\192.168.14.14\OldData\game-fix\<project>\<日期>\`，複製驗證後才刪本機）；步驟 8、9 判準改為引用規則 9。

- 2026-11-09：SKILL.md 新增「--all 模式」（盤點三專案全部 item → 一口氣 AskUserQuestion 裁示 → 排序後串行逐條走標準流程）；commands/game-fix.md 加觸發說明。

- 2026-11-09：--all 範圍更正為「本對話串正在處理的那一個專案」，不再掃三個專案。

- 2026-11-09：--all 專案範圍補上 ankulua-gf、game-scheduler（使用者指出它們也在處理範圍內；原先排除無使用者依據）。

- 2026-11-17：新增規則 12「裁決集中、AskUserQuestion 一次問完」：過程中冒出的裁決先寫進 item 待裁示，在開工前／--all 階段 B／收尾三個時點連續問完；禁止用文字清單代替提問；收尾先問後出總表；「必須停下來問」例外改為累積後集中問（使用者要求）。

- 2026-11-17：規則 12 改為「一次執行只集中問一次，開頭或結尾二選一，不在中途問」；開頭問過的輪次，新冒出的裁決記 item 待裁示留給下一輪開頭（使用者要求）。

- 2026-11-17：規則 12 拿掉「一次執行只問一次」：開頭、結尾各可集中問一次，中途不問；開頭問過的輪次，過程冒出的裁決照樣在收尾問（使用者要求）。

## 2026-11-21
- `--all` 限制新增：item 不得不動，除非使用者明確裁示「本輪不動」；裁示只管一輪、不得沿用；盤點表要有「本輪動作」欄。起因：11-20 兩輪漏做 GF2 長期加速 item。

## 2026-11-22
- 新增規則 14「沒有 ExitAPP() 就不能放鎖」：ExitAPP 完成才放鎖、中止已持鎖的 java 要先收尾再處理鎖、ExitAPP 做不到時不放鎖並回報；排隊中未持鎖的單跑可直接停；步驟 4／7、規則 8(a) 同步（使用者要求；起因：我中止單跑時直接刪鎖未 ExitAPP，且使用者要重開遠端機）。
- 2026-11-22（`/simply-check` FAIL 後依使用者裁示修正，原話見 `history/requirements-raw.md`）：①「單條連續失敗 3 輪」保留 3 輪，但出口改為「換一種解法」，不是跳下一條 item，也不原地鑽牛角尖（`--all` 限制段，原「標卡關、換下一條」刪除）；②晉升門檻「連續 5 個排程日」與「每週／每月功能連續 2 次實際執行」使用者裁示兩個都保留；③刪除「一次最多 4 題」（規則 12⑤、開工前裁示、`--all` 階段 B）；④刪除 agent 自加、使用者沒說過的數字：規則 13 的「≤30 字」、步驟 3／6A 的「≥2 次」「≥4 行」「`-MinLines` 預設 4」。
- 2026-11-22（`/simply-check` 第二次 FAIL 後補出處）：從歷史對話逐字找回使用者原話，補登於 `history/requirements-raw.md` 的「補登」節（11-02 步驟 7/8/9、11-03 步驟 6A、11-09 `--all` 階段 A/B/C、11-11 規則 6/8、11-16 規則 11、11-17 規則 12、11-18 規則整理、11-19 6A(b)、11-21 規則 13 與「本輪不動」）。只補出處，未改規則內容。
- 2026-11-22（依使用者 AskUserQuestion 答覆刪除找不到出處的細節，答覆原文見 `history/requirements-raw.md` 最後一節）：規則 4 刪「連續跳過 5 次」指標；規則 6 刪「舊呼叫留成 `# 舊版：Xxx()` 註解」；規則 8 封存只留「先複製、核對後才刪」，刪 `MANIFEST.txt`／落點路徑格式／OldData 連不上處理／grep 引用檢查／排除項（步驟 9 驗證欄的 MANIFEST 一併刪）；規則 10 刪③「升級路徑與鎖佔用說明」（原④改③）；規則 11 刪「失敗計數歸零」與「單跑拿不到正向路徑」兩句；步驟 2 刪「只加截圖」限制；步驟 6A 精簡成「跑檢查、新寫的抽共用 function、既有碼記進 item 問使用者、common.py 只記觀察」，刪腳本選項與判準；`--all` 階段 A 只標「可收尾」「需裁示」其餘直接修、階段 C 排序由我自己判斷，刪六類與四層排序標準，並刪「本輪動作」欄。
- 2026-11-22（第三次 `/simply-check` FAIL 後，依使用者答覆刪除，答覆見 `history/requirements-raw.md` 最後一節）：規則 14 只留「ExitAPP 完成才放鎖、做不到就不放並回報」（刪②③④⑤與重複驗證句）；規則 11 刪觀察期例外與「保留並存」；規則 13 刪 grep 檢查與「同次更新標明取代」；規則 10 刪「復原動作／不原地等」；步驟 1 刪「看樣板圖」、步驟 4 與 `--all` 刪「鎖被佔用不啟動」、步驟 8／9 刪 CapturePic 核對／另存 items／排程截圖不碰；規則 12⑤與階段 B 刪「依影響大小排序」「說明後果」；`--all` 刪不動理由清單與「選專案問一題」，長期 item 句改引使用者 11-16 原話。
- 2026-11-22（第四次 `/simply-check` FAIL 後）：補刪第三批「全刪」殘留（步驟 4 鎖檢查句、步驟 8「含沒標 #DBG…／要留的必須寫理由」、步驟 9「仍要當證據…」）；依使用者答覆刪規則 12⑤與階段 B 的「跨 item 合併」、刪「步驟 7、8、9 順序固定」整段（使用者：「最後要關遊戲，關了才放鎖」，已由規則 14＋步驟 7 涵蓋）。答覆見 `history/requirements-raw.md` 最後一節。
- 2026-11-22（第五次 `/simply-check` FAIL 後，依使用者答覆刪除，答覆見 `history/requirements-raw.md` 最後一節）：規則 10 刪「條件客觀上做不到」例外（連同「必須使用者裁決的例外」段同類一條；使用者：每日次數用完要偵測並不跑，屬減少時間消耗 item，已記入該 item）；規則 11 ② 刪「py_compile 並單跑一次」；規則 8／11 ① 刪「另存文字檔」；階段 A 刪「不含 done-*、evidence*、archive」；刪 6A 後重複的「抽取後須重跑步驟 4～6」句。
- 2026-11-22（第六次 `/simply-check` FAIL 後，依使用者答覆刪除，答覆見 `history/requirements-raw.md` 最後一節）：刪「裁示結果」記錄規定（規則 12⑥、開工前裁示列、階段 B、「本輪不動」bullet 內的記錄子句）、「不結案／不處理」延伸句、game-scheduler 無 items/ 特例句、重複的「最小幅度」bullet、「已移除」與「規則 9 已併入」老註記、「或需要人手操作遠端機」（無出處）。
- 2026-11-22（第七次 `/simply-check` FAIL 後，依使用者答覆，答覆見 `history/requirements-raw.md` 最後一節）：規則 3 改為「common.py 影響範圍大，要先取得使用者裁示才能動」；刪「最小幅度」句、「不再問怎麼驗」句、步驟 6「不要做一半停下來問」句、步驟 1 timeout grep 掃描、「必須使用者裁決的例外」整節與 `--all` 限制中對應句、規則 12② 例外清單；合併重複：讀取順序 3～5、適用範圍 common.py 導流句、步驟 11 改指標、開工前裁示列與階段 B 問法改指標、「邊界」整節刪除。規則 8(a)、步驟 10 的出處補入 `history/requirements-raw.md`（2026-11-01、2026-10-22 原話）。
- 2026-11-22（第八次 `/simply-check` FAIL 後，依使用者答覆，答覆見 `history/requirements-raw.md` 最後一節）：規則 4 刪「沒有例外」；規則 6 日期更正為 11-16 並引原話；規則 10 刪呼叫鏈／別的函式只記錄／可放棄例外；規則 12⑤ 刪「不堆檔名、樣板編號與術語」；規則 13 刪「最多一行指標註解」；規則 15 只留使用者原話（刪禁令句與重複的清理句）；步驟 2 刪前置條件、步驟 10 刪「只 append」、階段 A 刪「唯讀」、`--all` 刪「階段之間不中途停下來問」與 ankulua-gf 跑法句、階段 B 刪「效力只有這一輪」；合併重複：步驟 4／7 的 ExitAPP 順序併入規則 14、刪開工前裁示列、檔案地圖只留步驟／規則沒提到的檔；入口檔 `commands/game-fix.md` 同步刪「不再問要怎麼驗」與重複的 common.py 導流句。
- 2026-11-22（第九次 `/simply-check` FAIL 後，答覆與找到的原話見 `history/requirements-raw.md` 最後兩節）：規則 4 補登出處（2026-08-20／08-24 使用者原話）；規則 12④ 刪「自然事件、截圖確認、預期警告是我的事」、規則 12⑤ 刪「先一句話說發生什麼事，再問想怎麼處理」；階段 B 刪「標註本輪不動（日期）」；`--all` 收尾總表經使用者答「保留」，登記為出處。
- 2026-11-22（第十次 `/simply-check` FAIL 後，答覆與原話見 `history/requirements-raw.md` 最後兩節）：規則 10 改引使用者 2026-10-03 原話並修正失效的 item 檔名，刪我自己轉述的升級順序括號；步驟 7 刪「確認遊戲真的開著後」「找不到工作列圖示會 RebootRemote」；`--all` 階段 A 刪 New 掃描與「晉升進度」欄、限制句刪「記錄各輪證據」；依使用者經 GF2 session 轉來的大前提，把規則 15 搬成最前面的「最基礎運作想法」並與大前提合併（原規則 15 刪除）。
- 2026-11-22：依使用者指出「運作邏輯放 todo item、封存後 agent 就忘記」（原話見 `history/requirements-raw.md` 最後一節），規則 13 的存放處由「SOP、item 裁示結果、STATE」改為常駐文件（AGENT.md／PROJECT.md／SOP／STATE），item 只留來源；步驟 10 加一句指向規則 13。未新增規則。
- 2026-11-22（第十一次 `/simply-check` FAIL 後，答覆見 `history/requirements-raw.md` 最後一節）：刪「待裁示」記錄段（規則 12②③、階段 A 判準）；規則 13 刪自己新增的「裁示結果」字句；規則 11 刪「晉升追蹤表」欄位清單與「標已晉升」，只留 STATE.md 記接入日與連續成功天數；規則 6、步驟 11 同步。
- 2026-11-22（第十二次 `/simply-check` FAIL 後，答覆見 `history/requirements-raw.md` 最後一節）：刪規則 11 ③ 細目、步驟 1／2 檢查細項、步驟 11 grep 核對、階段 A 佐證要求、步驟 10 遊戲腳本一句、檔案地圖 PROCESS_LOG append 句、階段 C「跳過（原因）」；commands/game-fix.md 刪與 SKILL.md 重複的 game-log-review 一行。
- 2026-11-22（第十三次 `/simply-check` FAIL 後，答覆見 `history/requirements-raw.md` 最後一節）：規則 6 合併舊函式移除重複句；步驟 11 判準欄改「見規則 11」；規則 10 刪 ②（重複）與 ③「不是禁止縮短等待」；規則 1 刪 RESUME「待驗證」區流程；規則 12 與收尾列刪「沒有題目就不問」。
- 2026-11-22（第十四次 `/simply-check` FAIL 後，答覆見 `history/requirements-raw.md` 最後兩節）：開頭「command 是入口」、步驟 6「自己跑自己修到好」、規則 8(a)「kill java＋清 lock」補使用者歷史原話出處；刪規則 3 的 guard 指向、步驟 0 的 checklist 指向、步驟 2 判準、步驟 3「state flow 版」、步驟 10 的 STATE／PROCESS_LOG、開頭 game-log-review 指路句；合併步驟 1／5／7 與階段 C 的重複判準、規則 14 的 `ExitAPP finish` 細節；階段 A 兩句經使用者答「兩句都留」登記為出處。
- 2026-11-22 simply-check 第 15 輪（10 項）：規則 6 補使用者 10-22 原話出處；刪規則 6「接入只是試用」句、規則 11 ④ 與「不得標完成」句、規則 12② 括號清單、步驟 9／4／10 判準與收尾列的重複或自加判準、6A 重跑句、`--all`「含同日第二次」與「同一失敗原因」限定語、檔案地圖 maintain-method 列。
- 2026-11-22 simply-check 第 16 輪（6 項）：規則 10 的跳過寫法枚舉、規則 11 正名括號、步驟 2「先看懂再蒐證…查完即拔」、步驟 3 參數化括號、`--all` 收尾「並記回 item」與裁決類型括號全部刪除。
- 2026-11-22 simply-check 第 17 輪（4 項）：刪「讀取順序」整節與流程表步驟 1（步驟編號保留不重編）、規則 13 內容列舉括號、階段 C 七動作括號。
- 2026-11-22 `commands/game-fix.md` 第 22 行：「讀取順序與」刪除（該節已於第 17 輪刪除，避免指向不存在的段落）。
- 2026-11-22 simply-check 第 18 輪（10 項）：刪步驟 11 列、步驟 4 重複收尾句、規則 8(b) 與 6A 重複句、步驟 8 grep 判準、`--all` 收尾／階段 B 重複與「不穿插動手」、規則 14「回報現況」、階段 A「近幾日」；規則 5 併入步驟 0（編號保留）。
- 2026-11-22 simply-check 第 19 輪（4 項）：刪規則 5 空殼指標；步驟 0 只留使用者 10-01 原話為出處；`#DBG`／`#TMP` 標籤名改成「測試內容」；步驟 9 判準改「—」。
- 2026-11-22 simply-check 第 20 輪（14 項＋command 檔 2 處）：步驟 4 簡化、刪步驟 2 CapturePic 句與步驟 5 列、步驟 3／6 判準改「—」、ExitAPP 順序只留規則 14、規則 6／8(b) 重複句、`--all` 範圍／階段重複句、開頭搬遷說明句；`commands/game-fix.md` 刪讀取步驟與空標題。
- 2026-11-22 simply-check 第 21 輪（7 項）：刪規則 13／14 的重述句、步驟 6A「唯讀」、步驟 7／8／9 的 agent 自加列舉與括號、「路徑註記」段（與本檔搬遷對照重複）。
- 2026-11-22 simply-check 第 22 輪（1 項）：階段 A 刪「事實段、各專案 STATE.md」讀取指示。
- 2026-11-22 simply-check 第 23 輪（3 項）：規則 11 記錄處改「專案常駐文件」、步驟 2 引入 10-18 使用者原話、刪檔案地圖 history 列。
- 2026-11-22 simply-check 第 24 輪（8 項）：規則 2／8(a)／8(b)／13 與步驟 3／6A／9／10 的 agent 自加細節與重複句刪除或改引使用者原話。
- 2026-11-22 simply-check 第 25 輪（no，10 項）：規則 8(a) 改引使用者原話（08-23、11-01）；刪適用範圍重複 bullet、流程表空的「預期結果／判準」欄、6A「不改」、階段 A「後續 item 已處理」、「再問一次」、「（換假設、換做法）」、檔案地圖內容摘要；步驟 10 改指規則 13；收尾判準欄改「—」。SKILL.md 75 行。
- 2026-11-22 simply-check 第 26 輪（no，11 項）：刪適用範圍整節與檔案地圖整節；步驟 3 改「依規則 6」、6A 改「依規則 12 問使用者」；規則 11、階段 B、收尾改只指向規則 12；刪規則 8 標題括號、步驟 9「Detail」、「其他專案一律不讀」、盤點表欄位清單、收尾總表內容清單；`--all` 限制兩句併一。
- 2026-11-22 simply-check 第 27 輪（no，18 項）：刪「不改 command」、規則 11 記錄處與「依規則 12 問」、步驟 3／9／10 重複、6A「既有程式碼→問」、階段 A／B 封存字樣、規則 8(a)「排隊中的」、誤引的 11-16 與重複的「本輪不動」bullet；規則 12 改引 11-17 原話；規則 10 只留 11-12 原話。SKILL.md 61 行。
- 2026-11-22 simply-check 第 28 輪（no，7 項）：步驟 6「回 3」改「回頭」；步驟 2 併入步驟 4；刪 `--all` 表判準欄；規則 11 ① 刪封存括號；規則 10 刪「放棄」；刪最基礎運作想法「起因」括號與「三個階段依序做」。SKILL.md 60 行。
- 2026-11-22 simply-check 第 29 輪（yes，SIMPLY PASS）：SKILL.md 60 行，每條限制皆有 requirements-raw.md 出處；檢查員觀察（不構成偏差）：6A dup-check 路徑、`--all` 專案判定括號、步驟 7「依規則 14」指標、編號缺口。

## 2026-12-01
- 新增規則 18：動到的多步驟函式一律轉成 state flow（FLOW + run_flow）。出處：history/requirements-raw.md 2026-12-01 節。simply-check no：刪「或新建」「單跑驗證必須 FLOW 版」「沒轉不算完成」「沒動到不轉」（無原話或與規則 7／「動到的」重複），指標改指實際標題；SPEC 補第 18 列。

## 2026-12-02
- 新增規則 19：`force break`／放棄出口若讓完成檔不建立或當天內容整輪重跑，視同逾時跳過，依規則 10 處理；盤點時 grep `force break`。出處：history/requirements-raw.md 2026-12-02 節。
- 規則 19 刪除 grep 盤點句（simply-check 第 2 輪 no：無原話出處，規則 10 已涵蓋）；第 3 輪 yes。

- 規則 8(a) 補：修的當下排程已排了預期必卡住的舊版 java（只在等鎖）→ 結束該等鎖行程、讓排程器重排；細節 references/fix-flow-details.md。出處 history/requirements-raw.md 2026-12-02 節。
