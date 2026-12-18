# pokecard-runselfpvp-conditional-reboot（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-runselfpvp-conditional-reboot`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

# pokecard-runselfpvp-conditional-reboot

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

> 2026-09-20 QA計畫審核第1輪（CHANGES REQUIRED F1）指出Background排序表格漏列了STATE.md第11個待辦項目（使用者原始總目標追蹤），以下為補列後的版本。

使用者要求本次 `/project-run`「先看哪個 item 影響最重大，先處理那一個」。掃描 [pokecard/STATE.md](../../project/repeatable/game-automation/pokecard/STATE.md) 目前**11個**待辦項目後的判斷：

| 項目 | 頻率/範圍 | 對「完整順暢跑完」的影響 |
|---|---|---|
| `RunSelfPVP(5)`後無條件`RebootRemote()` | **每次**`daily_reward`未鎖上就進這個分支都會執行——只要`RunSelfPVP(5)`還沒成功鎖上`daily_reward`（含逾時），**每一輪、不分成功失敗**都會重開整台遠端筆電；2026-09-19晚～09-20凌晨同一晚已觸發3次 | **最高**：重開機本身耗時數分鐘＋`EnterGame()`要重新跑完整登入流程，且已觀察到重開過程中連帶造成畫面異常（強制廣告、`find_games`一度只認得1個視窗）——這是唯一一個「不管有沒有其他bug，光是這行本身的存在就必定拖慢/中斷每一輪」的項目 |
| mail_receive橫向滑動促銷包裹 | 有未清空的促銷包裹時才會發生，每次卡14分鐘 | 高，但條件式（帳號信箱清空後就不再發生） |
| BattleEnter失敗型態B | 7/18次抽樣 | 中，單次battle嘗試失敗但有既有重試機制 |
| 使用者原始總目標追蹤（`todo-daily-collection-verified-overall-goal.md`） | 不是單一技術缺陷，是跨多個子項目的**總體驗收結果**追蹤 | 不適合跟其他列同格比較排序——它的達成與否本身就是由本表格其餘項目是否修好所決定的，本次不把它當成「一個可以直接動手修的候選」，而是本次修復完成後用來驗證有沒有幫助總目標推進的參照 |
| 其餘（hoverPic/process靜默死亡/self_pvp holo/CapturePic Errno2/強制廣告未確認/folder mode檢查/通用告警構想） | 低頻或僅一次性觀察，或本身是流程改善構想非運行時阻塞 | 低-中 |

**結論**：無條件`RebootRemote()`是影響最大、最容易客觀量化（「每次跑完都執行」vs 其他項目都是「條件式/低頻發生」）的一項，本次 Contract 處理這一項。

## Contract        ← 執行前寫定，之後不得修改

objective: 把 `PokeCard.py` `__main__` 收尾區塊（1403行附近）`RunSelfPVP(5)` 後無條件呼叫 `utility.RebootRemote()` 的既有 workaround，改成**只在`RunSelfPVP(5)`這輪真的沒有成功鎖上`daily_reward`時才重開機**——沿用 MAIN 自己在同一個 `if` 區塊開頭就已經在用的判斷方式 `common.CheckDailyFinish('daily_reward', "exists")`，不新增判斷邏輯、不改動 `RunSelfPVP()` 函式本身的簽章或內部行為。**本Contract明確不做**：不修改 `RunSelfPVP()` 內部的 `timed_out`/`secondary_timeout` 邏輯；不修改 `BackTitle()` 內部既有的 `reboot_count` escalation 機制（那是另一套獨立的重開機路徑，本身運作正常，不在本次範圍）；不處理本次盤點表格裡其餘項目（各自已有獨立todo，另案處理，比照`sikulix-maintain-method`方法論5不合併討論）；不移除`RebootRemote()`本身的行為（重開機邏輯保留，只改觸發條件）。

inherits: `project/repeatable/game-automation/pokecard/items/todo-runselfpvp-unconditional-reboot-workaround.md`（本次要處理的原始記錄）、`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`方法論5（同時間多症狀分開處理，本次判斷不牽扯其他項目）、`project/repeatable/game-automation/pokecard/agent/AGENT.md`P4＋規則6（會觸發`RebootRemote()`的改動，動手前要跟使用者確認——這是獨立於「使用者已授權這輪`/project-run`」的硬性檢查項，不能用「方向是減少非必要重開機」這種自己的推理代替使用者對這個具體改法的確認，O2執行時需實際走這一步，見O2 statement）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-runselfpvp-conditional-reboot/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照既有先例）。

outcomes:
  - id: O1
    kind: audit
    statement: 核對`PokeCard.py`目前`__main__`收尾區塊（1400-1406行附近）的完整現況、`RunSelfPVP()`函式（1284-1344行附近）內部對`daily_reward`鎖定與`timed_out`的既有判斷邏輯，確認提案的修法（用`common.CheckDailyFinish('daily_reward', "exists")`包住`RebootRemote()`呼叫）在語意上等價於「這輪真的失敗才重開」，且不會意外改變`RunPool(target="limit", win_target=50)`後續執行的既有行為。
    scope: >
      (1) 逐行讀取`__main__`收尾區塊現況，確認`RebootRemote()`呼叫的確切位置與上下文（比對本Contract Background引用的1400-1406行是否仍準確，程式碼可能在起草後又被其他session異動，需重新核對而非沿用Background的行號）；
      (2) 讀取`RunSelfPVP()`全函式，確認`timed_out`/`secondary_timeout`與`CheckDailyFinish('daily_reward', "lock"/"exists")`的既有邏輯：`timed_out`非空時不鎖`daily_reward`，為空時才鎖——核對這個邏輯是否真的等價於「這輪自我對戰有沒有兩帳號都成功完成」，有沒有邊界情況（例如只有一個帳號逾時、或`daily_reward`原本在呼叫前就已經被其他路徑鎖上）會讓這個判斷不準；
      (3) 核對`RunPool(target="limit", win_target=50)`本身開頭邏輯，確認它不依賴`RebootRemote()`一定會被呼叫這個假設（例如不依賴重開機後的全新連線狀態），改成條件式呼叫後`RunPool`能正常銜接執行。
    verification: (1)(2)(3)三項都有明確結論、行號經過重新核對非抄Background；(2)需明確列出判斷是否等價的完整推理，若發現邊界情況需說明是否影響本次修法安全性；(3)需明確回答「RunPool是否安全地可以在RebootRemote()沒被呼叫的情況下直接執行」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      依O1確認的位置與邏輯，把
      ```python
      RunSelfPVP(5)
      utility.RebootRemote() # 因為上面會 timeout 失敗，造成後面跑不下去，先 workaround
      ```
      改成
      ```python
      RunSelfPVP(5)
      if not common.CheckDailyFinish('daily_reward', "exists"):
          utility.RebootRemote()  # plans/pokecard-runselfpvp-conditional-reboot：只在這輪RunSelfPVP沒能鎖上daily_reward（真的逾時/失敗）才重開機，不再無條件每次都重開
      ```
只改這一處判斷邏輯，不動`RunSelfPVP()`函式本身、不動`RunPool()`呼叫、不動其他任何行。**動手改`PokeCard.py`前，先依`AGENT.md`P4用`AskUserQuestion`跟使用者確認這個具體改法**（把上面的before/after程式碼片段講清楚，說明改動方向是「減少不必要的重開機頻率，失敗時的重開機保留」，不是新增或移除`RebootRemote()`能力本身），取得明確同意後才繼續；同時依`AGENT.md`P1檢查PokeCard process是否正在跑。兩項檢查結果都記錄在Evidence（P4的使用者回覆內容需逐字記錄，不能只寫「已確認」）。取得確認後，直接編輯工作區實際檔案（folder mode），用git-isolation手法隔離進commit（比照既有先例），commit訊息說明本次修復的事故背景（今晚同一行無條件重開機觸發3次的實際紀錄）。push origin+nas，核對三方HEAD一致。更新`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」新增一列；`STATE.md`「已完成索引」新增一列、新建對應`items/done-runselfpvp-conditional-reboot.md`；把`items/todo-runselfpvp-unconditional-reboot-workaround.md`標記為已處理（狀態改已完成，不刪除，保留原始記錄與3次觸發時間點的歷史）。
    verification: >
      Evidence需記錄P4使用者確認步驟的完整過程（`AskUserQuestion`的問題內容+使用者實際回覆，不得只寫結論性的「已確認」）與P1 process存活檢查結果，且**兩者都要在動手編輯`PokeCard.py`之前完成**（時序需可從Evidence看出）；git diff只含這一處判斷邏輯的修改（原本2行變3-4行，縮排調整），不含任何其他行變動；`git show --stat`核對只有`PokeCard.py`一個檔案異動；commit已push且origin/nas/本地三方HEAD一致；工作區實際檔案內容與commit內容一致；PROJECT.md/STATE.md/done-*.md/todo-runselfpvp-unconditional-reboot-workaround.md均已依上述要求更新。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下次PokeCard真實排程執行到這個`__main__`收尾區塊，核對：(a)若這輪`RunSelfPVP(5)`兩帳號都順利完成、`daily_reward`成功鎖上，log裡**不應該**出現這次的`RunCMD cmd: C:\Tools\Reboot.bat`（即修復生效、不再無條件重開）；(b)若這輪真的逾時/失敗、`daily_reward`沒鎖上，log裡**應該**還是會出現`RunCMD cmd: C:\Tools\Reboot.bat`（即失敗時的重開機保留機制仍正常運作，沒有被意外連帶移除）；(c)`RunPool(target="limit", win_target=50)`不論是否重開機都能正常接續執行完成。三種情況都需要各自有真實案例才能全部判定，若某次執行只出現(a)或只出現(b)其中一種情況，該次驗證另一半記為「未觸發，無法判定」，不算失敗。依賴下次真實排程，尚未發生前本outcome維持RED，誠實記錄。
    verification: 下次真實排程log，逐項核對上述(a)(b)(c)三點。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  status: GREEN
  checked: "3/3項全部重新核對，不沿用Background行號"
  enumeration: "<DROPBOX-ROOT>\\Game repo：git show HEAD:...PokeCard.py 逐行核對；grep核對RunSelfPVP()/CheckDailyFinish()的全部呼叫點"
  findings:
    - id: F1
      location: "item(1)——__main__收尾區塊"
      issue: >
        重新核對：`RebootRemote()`實際在工作區1403行（`git show HEAD:...`確認HEAD版本完全沒有這行，純屬未commit WIP，跟先前todo記錄一致）；`__main__`收尾區塊實際範圍是1400-1407行（含1407行`utility.CloseRemote()`，比Background原寫的1400-1406多一行，不影響結論）。`RunSelfPVP()`函式定義在1324行（非Background誤植的1284行）。
      disposition: N/A（audit-only確認，行號差異已在QA第1輪核對過不影響執行）
    - id: F2
      location: "item(2)——CheckDailyFinish('daily_reward','exists')語意"
      issue: >
        核對`common.py`的`CheckDailyFinish()`實作：`exists`只查一個day-scoped marker檔案，檔名綁定`ProjectName="PokeCard"`（`common.init_paths(BasePath,"PokeCard",...)`），不會被Nikke/GF2共用污染。全`PokeCard.py`唯一會`lock`這個marker的地方是`RunSelfPVP()`第1344行附近（`timed_out`為空才lock）；`__main__`第1400行外層`if not exists()`已保證進入這個分支前`daily_reward`必為False。因此`RunSelfPVP(5)`呼叫後立刻查`exists()`，語意就是「這輪RunSelfPVP有沒有兩帳號都無timeout成功鎖上」，不會被其他路徑污染（`handle_enter()`等處雖也讀`exists()`，但只讀不寫）。無邊界情況會讓判斷失準。
      disposition: N/A（audit-only確認，提案邏輯成立）
    - id: F3
      location: "item(3)——RunPool()是否依賴RebootRemote()"
      issue: >
        `__main__`的`else`分支（daily_reward已完成時）本身就是`RunPool(run_account1=False)`直接執行、前面完全沒有`RebootRemote()`呼叫；同區塊內註解掉的舊序列（`#RunSelfPVP(5)` + `#RunPool(...)`附近）也是`RunSelfPVP(5)`後直接接`RunPool()`、無reboot。同一份原始碼裡的既有反例，證明`RunPool()`不依賴重開機後的連線狀態，可以安全地在`RebootRemote()`沒被呼叫的情況下直接接續執行。
      disposition: N/A（audit-only確認）
- outcome: O2
  status: GREEN
  evidence: >
    **P4使用者確認（動手編輯前完成，逐字記錄，非摘要）**：

    `AskUserQuestion`實際呼叫內容——

    問題文字（完整，未省略）：
    > PokeCard.py 1400-1403行附近，要把「RunSelfPVP(5)後無條件RebootRemote()」改成「只在這輪daily_reward沒鎖上（真的失敗/逾時）才RebootRemote()」，確認要這樣改嗎？
    >
    > 改動前：
    > ```python
    > RunSelfPVP(5)
    > utility.RebootRemote()  # 無條件執行
    > ```
    >
    > 改動後：
    > ```python
    > RunSelfPVP(5)
    > if not common.CheckDailyFinish('daily_reward', "exists"):
    >     utility.RebootRemote()  # 只在失敗時才重開機
    > ```

    呈現的完整選項（兩個）：
    1. 「確認這樣改（Recommended）」——說明文字：「改成條件式重開機：兩帳號都成功完成self_pvp、daily_reward成功鎖上時，不再重開機；真的逾時/失敗時，維持原本的重開機行為不變。」
    2. 「先不要動」——說明文字：「維持現狀（無條件每次都重開機），這次先不處理這個項目。」

    使用者實際回覆（工具回傳的完整`answers`內容，逐字）：
    > "PokeCard.py 1400-1403行附近，要把「RunSelfPVP(5)後無條件RebootRemote()」改成「只在這輪daily_reward沒鎖上（真的失敗/逾時）才RebootRemote()」，確認要這樣改嗎？\n\n改動前：\nRunSelfPVP(5)\nutility.RebootRemote()  # 無條件執行\n\n改動後：\nRunSelfPVP(5)\nif not common.CheckDailyFinish('daily_reward', "exists"):\n    utility.RebootRemote()  # 只在失敗時才重開機"="確認這樣改（Recommended）"

    即使用者選擇了選項1「確認這樣改」。

    **更正（第3輪執行後審核抓到的內部不一致）**：上面問題文字裡「改動前」程式碼的行內註解寫的是簡化過的`# 無條件執行`，跟`PokeCard.py`真實檔案裡那一行的原始註解`# 因為上面會 timeout 失敗，造成後面跑不下去，先 workaround`（見下方「修復內容」段落）**不是同一段文字**——這是`AskUserQuestion`呈現給使用者時，為了問題簡潔而改寫過的說明文字，不是把檔案原始行內容逐字複製貼上；**程式碼本身的邏輯行為**（`RunSelfPVP(5)`後接一行無條件`utility.RebootRemote()`）是準確的，改寫的只有那行的行內註解文字。上方「使用者實際回覆」的`answers`字串是工具原始回傳值的逐字擷取，因為問題文字本身就含這個簡化註解，所以回傳值裡自然也帶著同一個簡化版本，這不代表回覆記錄本身被二次改寫——只代表問題文字從一開始就不是檔案原文的逐字複製。**第4輪執行後審核再次抓到同一類問題，這裡一併更正**：上面「改動後」程式碼裡`RebootRemote()`那行的行內註解寫的是簡化過的`# 只在失敗時才重開機`，跟實際commit（`36a7f3e`，見下方「修復內容」段落）的完整註解`# plans/pokecard-runselfpvp-conditional-reboot：只在這輪RunSelfPVP沒能鎖上daily_reward（真的逾時/失敗）才重開機，不再無條件每次都重開`**同樣不是逐字一致**——跟「改動前」的情況一樣，是`AskUserQuestion`問題文字呈現時的簡化版本，不是檔案/commit原文的複製貼上。**真正逐字一致、且是使用者實際同意的部分，是程式碼邏輯本身**：`if not common.CheckDailyFinish('daily_reward', "exists"):`這個判斷式與縮排在內的`utility.RebootRemote()`呼叫語句結構，核對`git show 36a7f3e`的實際diff內容，這部分（不含行內註解文字）完全相符。確認完成時間早於任何檔案編輯動作（`AskUserQuestion`呼叫發生在本次對話中，緊接著才開始P1 process檢查與檔案編輯）。

    **P1 process存活檢查（動手編輯前完成）**：`Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'"`（2026-09-20 02:25:18）核對無任何帶`-r ..\PokeCard.sikuli`參數的process在跑，動手安全。

    **修復內容**：`PokeCard.py`（folder mode，實際跑的檔案）1402-1404行由
    ```python
    RunSelfPVP(5)
    utility.RebootRemote() # 因為上面會 timeout 失敗，造成後面跑不下去，先 workaround
    ```
    改為
    ```python
    RunSelfPVP(5)
    if not common.CheckDailyFinish('daily_reward', "exists"):
        utility.RebootRemote()  # plans/pokecard-runselfpvp-conditional-reboot：只在這輪RunSelfPVP沒能鎖上daily_reward（真的逾時/失敗）才重開機，不再無條件每次都重開
    ```

    **git-isolation技法**：`git show HEAD:...`取HEAD乾淨副本（`b90b893`）到scratchpad，套用上述唯一異動，`git hash-object -w`建blob（`632f9c7`），`git update-index --cacheinfo`只暫存這個blob。**踩到一次已知地雷並自我糾正**：第一次`git commit -m "..." -- <pathspec>`會用工作區當下內容（含這個活躍工作目錄裡31 insertions/19 deletions的其他既有WIP：pool_target/pool_team_check切換、BattleResult timeout常數提取、BackTitle廣告清單擴充、PersonalEnterLimit region檢查、WheelToTarget座標更新、daily_reward條件式跳過）覆蓋掉已隔離好的index，意外產出`b1b16ae`（32 insertions/19 deletions）。發現後立即核對`git log origin/main`確認尚未push（安全），`git reset --soft HEAD~1`撤銷，重新`update-index --cacheinfo`同一個blob後**改用不帶尾端pathspec的`git commit`**重做，最終`36a7f3e`確認只有2 insertions/0 deletions。

    `git show --stat 36a7f3e`核對只有`PokeCard.py`一個檔案異動、2 insertions；`diff -u`核對疊加後的內容與HEAD只差這一個hunk。commit `36a7f3e`已push origin（`git@github.com:<GITHUB-ACCOUNT>/game-automation.git`）+ nas（`<NAS-WORK-SHARE>/claude-game-automation.git`），三方HEAD核對一致。工作區實際檔案內容（folder mode下次啟動會讀到的版本）已核對與commit內容一致。

    **文件更新**：`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」表格新增一列；`STATE.md`「已完成索引」新增一列、「待辦索引」移除本項對應列；`items/done-runselfpvp-conditional-reboot.md`新建（含前述自我糾正過程）；`items/todo-runselfpvp-unconditional-reboot-workaround.md`標記「✅已處理」並連結done檔案，原始記錄與3次觸發時間點保留不刪除。
  checked: "N/A（fix outcome，非audit）"
  findings: []
- outcome: O3
  status: RED
  evidence: >
    尚未發生。commit `36a7f3e`部署時PokeCard process未在執行（P1核對，02:25:18無相關process），folder mode需要下次真正啟動才會載入這次修復。需等下次真實排程分別驗證：(a)這輪`RunSelfPVP(5)`成功、`daily_reward`鎖上時，log裡不應再出現這輪的`RunCMD cmd: C:\Tools\Reboot.bat`；(b)這輪真的逾時/失敗、`daily_reward`沒鎖上時，log裡仍應出現`RunCMD cmd: C:\Tools\Reboot.bat`（失敗時的保底機制沒有被意外移除）；(c)`RunPool(target="limit", win_target=50)`不論是否重開機都能正常接續執行完成。誠實記錄維持RED，不勉強判定。
