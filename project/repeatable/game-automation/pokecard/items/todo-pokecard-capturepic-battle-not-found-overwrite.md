# pokecard-capturepic-battle-not-found-overwrite（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-capturepic-battle-not-found-overwrite`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

# pokecard-capturepic-battle-not-found-overwrite

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

2026-09-17 17:06:20 `RunSelfPVP(5)` 啟動，account1 於 17:46:01 達成共用計數 4/5 後，`daily_win_count` 共用計數（`BattleResult()` 406-414 行：任一帳號偵測到勝利就 `CheckDailyFinish('daily_win_count', "increase")`，並把兩帳號的 `acc["win_count"]` 同步成同一個共用值）**停滯 3 小時 29 分**，直到 21:15:26 account2 觸發最後一次勝利偵測才達成 5/5。同一期間 `Ankulua.sikuli` process（17:08:32 啟動）因 semaphore 鎖被 PokeCard 持有，每 60 秒 log 一次「Semaphore detected, waiting for it to be released...」，**排隊等待超過 3 小時完全沒有機會執行**。

即時診斷（20:4x）用 `Read` 工具查看 `0AutoLog\Detail\battle_not_found.png`（`BattleSurrender()` 382 行 `common.CapturePic("battle_not_found")` 找不到投降鈕時的診斷截圖），畫面內容是 account2 停在「勝利!+稀有卡（瑪納霏holo）獲得特效展示」畫面，底部「點擊來繼續」——`BattleResult()` 393-419 行依序檢查的所有圖片（`1778133451268.png`投降鈕、`1778062207441.png`/`1778143464557.png`勝利判定、`1778060669371.png`戰敗判定、`1778648527681.png`、`1778061107345.png`）在 detail log（`0AutoLog\Detail\PokeCard_2026-09-17_Log.txt`）裡連續數十分鐘全部 `Not Found`，account2 因此卡死 `STATUS_BATTLE` 出不去。

本 Contract 起草過程中，嘗試對這張截圖做進一步裁圖比對以判斷根因（相似度不足／版位錯位／動畫遮蔽），重新 `Read` 同一路徑時發現**畫面內容已經完全不同**——變成「VS 空虚大巨人 / 戰敗......」的另一場戰鬥失敗畫面。核對檔案 mtime（`2026-09-17 21:14:49.98`，早於 21:15:26 該輪最終解卡 37 秒），確認這是**同一次卡住事故裡、更晚一次 `BattleSurrender()` 失敗留下的覆蓋截圖**，不是筆錄用的固定命名檔——20:4x 當下看到的「勝利!+瑪納霏」原始畫面證據**已經在事故本身尚未解除前就被同一支 process 自己的後續輪詢覆蓋掉，永久遺失**，`game-sikulix-template-recapture` SOP 要求的「先有可用真實畫面證據才能動手裁圖」這個前提現在不成立，本 Contract **無法**對「稀有卡獲得特效畫面本身該用哪張新樣板圖」做出修復。

追查覆蓋根因：`common.CapturePic("battle_not_found")`（`PokeCard.py:382`）是**唯一**不帶時間戳記的呼叫——`grep -c "CapturePic("` 核出 `PokeCard.py` 全檔共 13 個呼叫點；`common.py` 內建 `pic_click()` 的 `method="find"`（348行）／`method="wait"`（396行）各自失敗時也各呼叫 1 次 `CapturePic()`；`PokeCard.py` 第 13 行 `import utility`，`libs\utility.sikuli\utility.py` 內 `RebootRemote()`/`RebootRemoteByChrome()` 也各呼叫 1 次（123/129行）——`PokeCard.py` 341/1363 行有真實呼叫路徑，本次事故解除後 21:50:26 的復原動作就實際觸發過（`0AutoLog\Detail\215025_RebootRemote.png`，檔名與 utility.py:123 的產生式吻合）。合計 **17 個**呼叫點全部核對過：**16 個**都用 `"{}_{}".format(time.strftime('%H%M%S'), <label>)`／`str(time.strftime('%H%M%S'))+"_"+<label>` 產生檔名（同一秒內才可能撞名，實務上不會被同症狀的下一輪覆蓋——下一輪至少間隔數秒到數十秒），**只有** `PokeCard.py:382` 用固定字串 `"battle_not_found"`，同一症狀只要連續觸發兩次以上，前一次的截圖必定被覆蓋。這正是本次事故證據遺失的直接成因。

（另有 `PokeCard_probe.py` 內 1 個 `common.CapturePic(prefix)` 呼叫，屬人工一次性偵察腳本、不在排程自動流程裡；`game-sikulix-template-recapture` SOP §1 明文警告偵察腳本本就不該呼叫 `common.CapturePic()`（會撞 `RebootV4` 共用 Detail 資料夾的 race condition，應改用 `capture(Screen())+shutil.move` 存 scratchpad），該呼叫點屬於這個已知但獨立的 anti-pattern，修法方向跟本 Contract 的「檔名加時間戳記」不同，故不列入本次 O1 scope。）

## Contract        ← 執行前寫定，之後不得修改

objective: 修復本次事故裡造成關鍵診斷截圖被同一 process 自己後續輪詢覆蓋、永久遺失的根本原因——`PokeCard.py:382` `CapturePic("battle_not_found")` 是全檔（含 `common.py` 內建自動截圖機制）唯一不帶時間戳記的呼叫點，讓下次任何 `BattleSurrender()` 判定失敗的診斷截圖不再互相覆蓋。**本 Contract 明確不做**：不修改／新增任何樣板圖片、不調整任何相似度門檻或 timeout／等待秒數、不嘗試針對「稀有卡獲得特效畫面」本身的辨識邏輯做修復——原始事故截圖證據已遺失（見 Background），依 `game-sikulix-template-recapture` SOP 與 `sikulix-maintain-method` 方法論3「需有直接證據支持才能動手」的要求，在沒有真實畫面可裁圖核對前，不得臆測性修改既有判斷邏輯；該項修復留待下次同一畫面真實重現、且本 Contract 的截圖修復已生效保留住證據後，另開新 Contract 處理。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論3：精準度優先但需直接證據支持，方法論4：預期會出現的確認自動截圖）、`skills/game-sikulix-template-recapture/SKILL.md`（進入樣板圖修改前必須先有可用真實畫面證據這個前置要求）、`project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則8：宣稱修好前要獨立驗證+真實畫面佐證；規則9：Contract修復索引紀律）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-capturepic-battle-not-found-overwrite/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照 `pokecard-timeout-inflation-revert` 先例）。

outcomes:
  - id: O1
    kind: audit
    statement: 窮舉 PokeCard.py（含其 `import` 的 `common.py`／`utility.py` 共用模組）全部 `CapturePic()` 呼叫點的檔名產生方式，逐一判定是否具備「同症狀連續觸發不會互相覆蓋」的 timestamp/unique 性質；並核對本次事故關鍵證據 `battle_not_found.png` 目前實際內容與其產生時間，確認是否仍為 20:4x 當下觀察到的原始畫面。
    scope: >
      (1) 用 `grep -n "CapturePic("` 對 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py` 重新獨立枚舉（不得沿用 Background 已列數字），回報實際總數與每個呼叫點的行號、檔名產生式；
      (2) 對 `PokeCard.py` 開頭 `import` 的共用模組——`libs\common.py`、`libs\utility.sikuli\utility.py`（確認還有無其他被 import 的自訂模組，若有一併納入）——逐一核對 `common.py` `pic_click()` 函式定義內**全部 method 分支**（`find`/`exist`/`wait`/`while`/`find_all`/`click_all`，共6個，不得只挑部分分支）與 `utility.py` 全檔是否有呼叫 `CapturePic()`，若有記錄行號與檔名產生式；
      (3) 依 (1)(2) 合併清單，逐一標註每個呼叫點「是否帶 timestamp/unique 識別」，找出所有不具備此性質的呼叫點（預期至少含 `PokeCard.py:382`，但不得預設只有這一個，需窮舉後如實回報）；此範圍明確排除 `PokeCard_probe.py` 等人工一次性偵察腳本（理由見 Background）；
      (4) 核對 `0AutoLog\Detail\battle_not_found.png` 現況：讀取檔案 mtime，與本次事故時間軸（17:06:20 起始／20:4x 診斷時點／21:15:26 解卡時點）比對，判定目前檔案內容是否仍是 20:4x 診斷時觀察到的「勝利!+瑪納霏holo獲得」畫面，或已被覆蓋成其他內容；若已覆蓋，記錄覆蓋後的實際內容與其對應的觸發時間點。
    verification: >
      (1)(2)(3) 需列出完整呼叫點清單（位置/檔名產生式/是否timestamp）與總數，找到的「不具timestamp」呼叫點需附行號，若清單與 Background 記載的 17 個（PokeCard.py 13 + common.py 2 + utility.py 2）數字不同需說明差異來源，且 common.py 部分需明示已核對全部 6 個 method 分支（含未呼叫 CapturePic 的分支也要列出，證明非遺漏）；(4) 需明確給出「仍是原始畫面」或「已被覆蓋」的結論，附 mtime 與比對依據，不得只憑印象判斷。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      依 O1 findings，把判定為「不具 timestamp」的呼叫點改成與其餘呼叫點一致的命名慣例（`"{}_{}".format(time.strftime('%H%M%S'), <原本的固定字串標籤>)`），僅變更檔名產生方式本身，不改動呼叫時機、觸發條件、或任何其他邏輯。用 git-isolation 手法（`git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'` 取乾淨 base，比對後只隔離這次修改進 commit）避免夾帶其他未 commit 的 WIP，commit 訊息需說明本次修復的事故背景，push 到 origin + nas 並核對三方 HEAD 一致。同步更新 `project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract 修復索引」表格新增一列；`STATE.md`「已完成索引」新增一列並新建對應 `items/done-*.md`；`items/todo-selfpvp-win-holo-reveal-not-recognized.md` 更新為反映「原始畫面證據已遺失、本項修復待下次同一畫面重現時另開 Contract 處理」的現況（不得刪除這個 todo，只更新內容）。
    verification: >
      git diff 只含 O1 找到的呼叫點檔名產生式修改，不含任何其他行的變動；`git show --stat` 核對只有 `PokeCard.py` 一個檔案異動；commit 已 push 且 origin/nas/本地三方 HEAD 一致；`<DROPBOX-ROOT>\Game` 工作區實際檔案內容（folder mode 下次執行會讀到的版本）與 commit 內容一致；PROJECT.md/STATE.md/items/done-*.md/items/todo-selfpvp-win-holo-reveal-not-recognized.md 四份文件均已依上述要求更新，逐一核對存在。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下次任何一次 O2 修復到的呼叫點真實觸發（即該症狀在真實排程中至少發生一次），核對 `0AutoLog\Detail\` 資料夾裡對應的截圖檔名是否已改為含時間戳記格式；若同一症狀在同一天內觸發兩次以上，額外核對是否留下兩個不同檔名的截圖（不再互相覆蓋）。依賴下次真實觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不得用本次 Contract 起草過程中已經看過的舊截圖代替。
    verification: 下次真實排程 log 與 `0AutoLog\Detail\` 資料夾內容，逐項核對上述兩點。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  status: GREEN
  checked: "第一組(1)PokeCard.py CapturePic()枚舉；(2)common.py全部6個method分支+utility.py；(3)合併清單timestamp判定；(4)battle_not_found.png現況核對，4/4項全部獨立重新執行，不沿用Background數字"
  enumeration: >
    `grep -n "CapturePic(" <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`（獨立重新執行，非抄Background）；
    `grep -n "CapturePic(" .../libs/common.py`；`grep -n "CapturePic(" .../libs/utility.sikuli/utility.py`；
    `Read <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\libs\common.py`（offset 213-330行，`pic_click()`函式定義全文，逐一核對6個method分支）；
    `stat`/`ls -la --time-style=full-iso` 核對 `battle_not_found.png` 實際檔案路徑與mtime；`Read`該圖片核對實際畫面內容。
  findings:
    - id: F1
      location: "item(1)——PokeCard.py 全檔grep"
      issue: >
        重新獨立grep結果：共**13個**`CapturePic(`呼叫點，行號327/382/478/532/773/800/857/896/964/1103/1139/1169/1185。逐一核對檔名產生式：327行`str(time.strftime('%H%M%S'))+"_BackTitle_timeout"`（timestamp）；**382行`"battle_not_found"`（無timestamp，唯一例外）**；478/532行`"{}_{}".format(time.strftime('%H%M%S'), stuck_capture_label)`（timestamp）；773行`"{}_{}OCFail".format(time.strftime('%H%M%S'), account_name)`（timestamp）；800/857/896/964/1103/1139/1169/1185行皆為`"{}_{}XXXXX".format(time.strftime('%H%M%S'), account_name)`同款格式（timestamp）。與Background記載的13個數字一致，無差異需和解。
      disposition: N/A（audit-only確認，disposition見F4）
    - id: F2
      location: "item(2)——common.py `pic_click()`（213-493行）全部6個method分支"
      issue: >
        逐一核對6個method分支，含未呼叫CapturePic的分支：`find`（340-358行）——Not Found時呼叫`CapturePic("{}_{}".format(time.strftime('%H%M%S'), pic))`（348-353行，timestamp）；`exist`（364-377行）——**不呼叫CapturePic**（只write_log，無截圖，證明非遺漏，是該分支本身設計如此）；`wait`（383-402行）——FindFailed時呼叫`CapturePic("{}_{}".format(time.strftime('%H%M%S'), pic))`（396-401行，timestamp）；`while`（408-436行）——**不呼叫CapturePic**；`find_all`（442-457行）——**不呼叫CapturePic**；`click_all`（463-485行）——**不呼叫CapturePic**。合計common.py共**2個**CapturePic呼叫點（find/wait分支各1），皆帶timestamp。另核對utility.py全檔：`RebootRemote()`123行`common.CapturePic(str(time.strftime('%H%M%S'))+"_RebootRemote")`（timestamp）、`RebootRemoteByChrome()`129行`common.CapturePic(str(time.strftime('%H%M%S'))+"_RebootRemoteByChrome")`（timestamp），共**2個**，皆帶timestamp。另確認PokeCard.py開頭（1-14行）只`import common`與`import utility`兩個自訂模組，無其他被import的模組遺漏。與Background記載的common.py 2個/utility.py 2個一致，無差異需和解。
      disposition: N/A（audit-only確認，disposition見F4）
    - id: F3
      location: "item(3)——合併清單timestamp判定總表"
      issue: >
        合併(1)(2)結果：PokeCard.py 13個＋common.py 2個＋utility.py 2個＝**合計17個**，與Background記載的17個一致，無差異需和解（來源已於F1/F2逐一列出，無需額外和解說明）。逐一標註timestamp/unique性質：**16個具備timestamp/unique**（每次呼叫時的`time.strftime('%H%M%S')`秒級時間戳記，同一症狀要在同一秒內連續觸發兩次才會撞名，實務上下一輪至少間隔數秒到數十秒，不會互相覆蓋）；**唯一1個不具備**——`PokeCard.py:382`（`BattleSurrender()`）`common.CapturePic("battle_not_found")`，固定字串無時間戳記，同症狀連續觸發兩次以上前一次必被覆蓋。與Contract statement預期「至少含PokeCard.py:382」一致，窮舉後確認**就是這唯一1個**，未發現其他遺漏的無timestamp呼叫點。
      disposition: fix（O2處理382行）
    - id: F4
      location: "item(4)——battle_not_found.png 現況核對"
      issue: >
        `common.init_paths()`（common.py 30-53行）確認`LogDetailPath = os.path.join(BasePath, "Ankulua", "0AutoLog", "Detail")`，實際路徑為`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\battle_not_found.png`（與Contract背景段落簡寫的`0AutoLog\Detail\...`路徑一致，只是Contract省略了`Ankulua`這層，已核對非另一個不相關檔案）。`stat`核對：**Modify: 2026-09-17 21:14:49.983891 +0800**，早於事故21:15:26最終解卡時點**37秒**；Birth: 2026-09-16 16:37:19（同一檔名folder mode下持續被覆寫，非首次產生）。`Read`該圖片實際內容：畫面顯示「VS 空虛大巨人 / 戰敗......」＋對戰紀錄（分數0:0、造成的傷害0），時鐘顯示「下午09:14 2026/9/17」與mtime吻合。**結論：目前檔案內容已被覆蓋，不再是20:4x診斷時觀察到的「勝利!+瑪納霏holo獲得」原始畫面**——原始證據已隨事故本身尚未解除前的後續輪詢永久遺失。
      disposition: N/A（audit-only確認，證實Background段落陳述屬實，本身無法修復只能記錄）
- outcome: O2
  status: GREEN
  evidence: >
    game-automation repo（`<DROPBOX-ROOT>\Game`）commit `26cccc6`（完整hash `26cccc62dde9756977b29af9bb243ff6e40e2eef`），已push origin（`git@github.com:<GITHUB-ACCOUNT>/game-automation.git`）+ nas（`<NAS-WORK-SHARE>/claude-game-automation.git`），三方（本地/origin/nas）HEAD核對一致，均為`26cccc62dde9756977b29af9bb243ff6e40e2eef`。

    **修法**：`PokeCard.py`382行（HEAD版本373行）`common.CapturePic("battle_not_found")` 改為 `common.CapturePic("{}_{}".format(time.strftime('%H%M%S'), "battle_not_found"))`，僅換檔名產生方式，比照478行`stuck_capture_label`同款寫法，不動呼叫時機/觸發條件/其他邏輯。

    **git-isolation手法**：`git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'`取乾淨base存至scratchpad，在乾淨副本上疊加同一行修改，`diff -u`核對疊加後與原始乾淨base只差這1行；`git hash-object -w`建blob（`7bd2ac6c71e03005a25ef24f13eb79c521de0b18`）；`git update-index --cacheinfo 100644 <blob> Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py`只把該路徑的index指向這個乾淨blob；`git diff --cached`核對staged內容確實只有這1行；`git commit -m "..."`（**不帶尾端pathspec**）直接提交當下已staged的index。`git show --stat 26cccc6`核對只有`PokeCard.py`一個檔案、1 insertion(+)/1 deletion(-)，`git show HEAD -- ...`核對diff只含這1行。

    **一次執行中的自我糾正**（記錄於runtime，供未來參考）：第一次嘗試commit時誤用`git commit -m "..." -- <pathspec>`，該語法會讓git改採「當下工作區內容」而非已staged的乾淨blob產生該路徑的樹狀內容（`git commit`文件：帶pathspec時會把該路徑當下工作區內容重新stage），結果把工作區其餘既有WIP（`pool_target`/`self_pvp_win`/`BackTitle()`廣告點擊順序調整/`daily_reward()`條件分頁/`main()`收尾+`RebootRemote()`workaround等，這些都是`pokecard-timeout-inflation-revert`先例Background B段落記載、跟本Contract無關的既有WIP）全部夾帶進commit（`git show --stat`顯示31 insertions/21 deletions，遠超預期1+1）。發現後（尚未push，安全）立即`git reset --soft HEAD~1`撤銷該commit、`git reset HEAD -- <path>`清掉被污染的index、重新`update-index --cacheinfo`套用乾淨blob、改用不帶尾端pathspec的`git commit -m "..."`直接提交，核對`git show --stat`確實只有1 file/1+1後才push，最終push的`26cccc6`未夾帶任何WIP。

    **工作區實際檔案內容一致性核對**：`grep -n "battle_not_found" PokeCard.py`（工作區）確認382行已是修復後版本；`git diff -- PokeCard.py`（工作區vs新HEAD）核對382行的battle_not_found這一行已不在diff裡（代表已正確commit），其餘既有WIP（30 insertions/20 deletions，比commit前少了本次已被committed的這1行）完整保留、未被誤觸碰或遺失——folder mode下次啟動會讀到的正是「已修復此bug＋原封不動保留其餘WIP」的版本。

    **project docs更新**：`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」表格已補一列（commit `26cccc6`）；`STATE.md`「已完成索引」已補一列（09-17，連結`items/done-capturepic-battle-not-found-overwrite.md`）；新建`items/done-capturepic-battle-not-found-overwrite.md`（濃縮摘要，未複製本Evidence全文）；`items/todo-selfpvp-win-holo-reveal-not-recognized.md`已在檔案開頭新增「更新」段落，說明原始畫面證據已遺失（引用本次O1 F4的mtime核對結論）、截圖命名bug已修復（連結本Contract），但「稀有卡獲得畫面本身的辨識修復」仍待下次真實重現、另開新Contract處理，該todo項目本身未刪除。四份文件逐一核對均存在且內容符合要求。

    **部署缺口發現（執行後審核補記，2026-09-17 23:0x）**：commit `26cccc6` 完成時間為 `22:51:10`，但用 `Get-CimInstance Win32_Process` 核對發現 `PokeCard.sikuli` 有一個活著的 process（PID 13468/14284）**早在 `21:00:31` 就已啟動**，folder mode 下這個 process 記憶體裡載入的是**修復前的舊碼**，要等它被重啟才會吃到這次修復——這個部署前置檢查（AGENT.md「動手前必檢清單」P1：「PokeCard 是否正在跑」）在本次執行過程中**沒有做**，屬於流程疏漏，另見下方「流程缺陷記錄」段落與新建的 `items/todo-folder-mode-deploy-liveness-check.md`。

    執行後審核當下（23:06-23:11）進一步用 `head`/`tail` 讀取 `PokeCard_2026-09-17_Log.txt`／`Detail/PokeCard_2026-09-17_Log.txt`／`Ankulua_2026-09-17_Log.txt` 確認：account2 在 23:06:09～23:06:40 期間持續卡在 `STATUS_BATTLE`，重複對同一組 5 張勝負判定圖（`1778062207441.png`／`P(1778143464557.png) S:0.8`／`1778060669371.png`／`1778648527681.png`／`1778061107345.png`）回報 `Not Found`——症狀與本 Contract Background 記載的原始事故完全一致；`Ankulua`/`GF2`/`Nikke` 三支腳本的 log 皆持續輸出「Semaphore detected, waiting for it to be released...」，核對 PokeCard process 啟動時間（`21:00:31`）推算，等鎖已持續超過 2 小時。23:11:39 觀察到 account2 狀態轉為 `enter`（經 `PersonalEnterLimit: Enter_battle FAIL -> BackTitle` 路徑跳出），`battle_not_found.png` mtime 重新核對仍是 `21:14:49.98`（未被這次episode改動）——這次卡住看起來是走別的路徑跳出，沒有真的進到 `BattleSurrender()` 的 `CapturePic` 分支，這次沒有再遺失新的證據，但**這是巧合，不是因為修復生效**：如果這次真的走到那個分支，執行的仍會是舊碼（無timestamp），會重演本 Contract要修的同一種證據遺失。

    **使用者裁示（2026-09-17）**：已告知上述狀況，明確裁示「先不動，不現在重啟PokeCard process，維持現狀，讓它自己跑，不要手動介入正在跑的帳號」。因此本次不對活著的 process 做任何操作。**狀態定性**：這是「修復已正確完成並部署到磁碟／git，但尚未生效於目前這個運行中的process」，**不是**「修復失敗」——工作區檔案、commit、push 三方一致都已如實核對通過（見上文），唯一缺的是「process重啟」這個后續步驟，且使用者已知悉並主動選擇暫緩。下次 PokeCard process 重啟（不論是使用者手動介入、還是它自己因為其他原因被重啟）之後，才會真正載入這次修復的程式碼。
  checked: "N/A（fix outcome，非audit）"
  findings: []
- outcome: O3
  status: RED
  evidence: >
    誠實記錄維持RED，但**不是單純的「尚未發生，等待未來」這種中性未來式**——執行後審核當下（23:06-23:11）已確認**有一次同症狀事故正在真實發生中**（account2卡在STATUS_BATTLE、Ankulua/GF2/Nikke排隊等鎖超過2小時，細節見O2 Evidence「部署缺口發現」段落），只是因為：(1) 目前活著的PokeCard process早於本次修復commit啟動，folder mode下尚未載入新碼；(2) 使用者已裁示暫不重啟介入、維持現狀讓它自己跑——這兩個因素合起來，使得**這次正在發生的episode無法被本次修復的效果覆蓋到**，不能拿來驗證O2。這不是修復本身有問題，是「修復尚未部署到運行中的process」與「使用者主動選擇不介入」共同造成暫時無法驗證。

    真正能驗證O3的時機是**下一次PokeCard process重啟之後**（不論是之後某次使用者主動重啟、或它自己因排程/其他原因重啟）、且該次重啟後的執行裡真的又觸發`BattleSurrender()`判定失敗。屆時需核對：(a) `Ankulua\0AutoLog\Detail\`資料夾裡`battle_not_found`相關截圖檔名是否已改為含時間戳記格式（例如`143022_battle_not_found.png`），不再是固定的`battle_not_found.png`；(b) 若同一天內同症狀觸發兩次以上，核對是否留下兩個不同檔名的截圖、不再互相覆蓋。

    明確排除兩種會誤判的情況：(a) 本次對話已經看過的`battle_not_found.png`（21:14:49那張「VS空虛大巨人/戰敗」畫面）是修復前的舊行為證據，不能拿來代替「修復後真實觸發」驗證；(b) 執行後審核期間（23:06-23:11）觀察到的這次episode，即使之後`battle_not_found.png`檔名依然沒有timestamp，也**不能**判定為「O2修復失敗」——因為這次episode發生時運行中的process本來就還沒載入新碼，這是預期中的「未部署到位」，不是修復邏輯錯誤。未來查看這份Contract的人，若看到`battle_not_found.png`還是沒有timestamp，第一件事應該先核對「當時PokeCard process是不是在本次commit(`26cccc6`, 22:51:10)之後才啟動的」，而不是直接判定修復無效。

## workflow-backup repo 自己的 commit/push 狀況（2026-09-17，補充記錄）

`workflow-backup` repo commit `3bbccfa`（只含本次真正改到的5個檔案：Contract本身+PROJECT.md+STATE.md+2份items，`git status`核對後才add，未用`git add -A`/`.`，未夾帶其他session的WIP——staged清單逐一核對確認）。push origin（`git@github.com:<GITHUB-ACCOUNT>/claude-code-work.git`）成功，本地HEAD與origin/main核對一致，均為`3bbccfa96d9f8d00e95537a77177a79402d950ea`。push nas（`<NAS-WORK-SHARE>/claude-workflow-backup.git`）被NAS的I-1 hook**明確拒絕**：`remote: REFUSE: I-1 規則1（Contract必須先於Evidence）— 問題：plans/game-wait-click-fail-reduction/evidence/2026-09-08-waitclick-fail-catalog.md 在plan 'game-wait-click-fail-reduction'尚無Contract commit的情況下被推入`，`error: hook declined to update refs/heads/main`。核對`git fetch nas main`，`nas/main`目前為`5a6e986da84d3bfbf927f1da2215e0395ccfd3a8`（落後本地`3bbccfa`）。此為`STATE.md`「Blockers」段落與`items/done-timeout-inflation-revert.md`已記載的既有已知問題——與本次`pokecard-capturepic-battle-not-found-overwrite`這份Contract完全無關，是另一份`plans/game-wait-click-fail-reduction/`違反I-1規則卡住的既有backlog，擋住NAS這個remote上所有後續commit的push（包含本次的`3bbccfa`）。依本次Contract執行指示，不擴大本次任務範圍去解決這個無關的既有blocker，origin push成功即視為workflow-backup自己這部分完成，NAS部分照實記錄為「被既有無關backlog阻擋，非本次新增問題」。

## 流程缺陷記錄（執行後審核發現，2026-09-17）

本次執行違反了 `project/repeatable/game-automation/pokecard/agent/AGENT.md`「2. 動手前的必檢清單」P1：「PokeCard 是否正在跑」——修改 `PokeCard.py` 之前沒有先跑 `Get-CimInstance Win32_Process -Filter "Name='java.exe'"` 確認 process 存活狀態，導致修復commit完成後才在執行後審核階段發現活著的process早於commit啟動、修復尚未生效。這個SOP缺口已另建 `project/repeatable/game-automation/pokecard/items/todo-folder-mode-deploy-liveness-check.md` 追蹤，不在本Contract內解決（本Contract範疇是修CapturePic bug，不是重寫部署SOP）。

## 完成狀態（2026-09-17）

O1 GREEN（audit窮舉完成，17個呼叫點全部核對，發現唯一1個無timestamp呼叫點）／O2 GREEN（修復本身已正確commit `26cccc6`並push三方一致、4份project docs已更新；但**尚未生效於目前運行中的PokeCard process**——process早於commit啟動，folder mode需重啟才會載入新碼，使用者已知悉並裁示暫不介入，這是「已完成但未生效」不是「失敗」，見O2 Evidence「部署缺口發現」段落）／O3 RED（誠實記錄；且已知目前正有一次同症狀事故在運行中的舊process上發生，但因使用者裁示不介入而暫時無法用它驗證這次修復，需等下一次process重啟後才有意義地驗證，見O3 Evidence）。三個outcome均已依Contract逐字要求執行完畢，`completion: all outcomes GREEN`尚未達成（O3待真實驗證），不宣稱本Contract整體結案。另有一項流程缺陷（AGENT.md P1未執行）已記錄並另建todo追蹤。
