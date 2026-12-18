# todo — 12-18 早班 GetHeart FailStreakBreak 後 BackTitle 卡 16 分、當天諮詢沒做完（2026-12-18 /game-log-review）

## 事實（Nikke_2026-12-18_Log.txt）
- 04:15:17 `GetHeart_Start`（count=0，當天無 GetHeart／Count 檔）→ 04:18:46 `PeopleCheck fail`、`EnterCounselList`、04:19:11／04:19:30 `GetHeartAutoFail`、04:19:33 `GetHeartStep_FailStreakBreak`。
- 04:19:33 → 04:35:40：`detect RemoteList`×16／`unknown stage`，04:22:31 截圖 `BackTitleHomeSt`＝停在角色（米爾克）諮詢畫面：「諮詢次數 8/10」、快速諮詢鈕在、日誌 20/20，返回／首頁鈕在。04:35:40 `ExitAPP`＋`BackTitle_WhileForceBreak` 重開，約 16 分。
- 重開後（04:38 起）沒有再做 GetHeart；沒有 `GetHeartStep_CountReached`，當天 GetHeart 沒完成（12-16、12-17 早班都是 04:28／11:25 正常 CountReached）。

## 成因（待證）
- 看得到：PeopleCheck 在這個角色畫面判 fail，諮詢還剩 2 次；BackTitle 回不到大廳（counsel 頁面）。與 `todo-2026-12-10-getheart-consult-skipped-dialog-no-signal.md`、`todo-2026-10-22-backtitle-stuck-scrap-shop-after-buyjunk.md` 同一類（回大廳卡死）但這次入口是 FailStreakBreak；是否同因未驗，分開記。

## 待做（走 /game-fix）
- 對照 04:18–04:19 畫面，找 PeopleCheck fail 的原因；FailStreakBreak 之後不應直接放棄（規則 10／19：放棄出口要有「確實沒辦法完成」證據，且不得讓當天內容沒完成）。

## 2026-12-18 /game-fix --all 處理紀錄
- 診斷（三次單跑，log `GHdiag`、截圖 `Detail\*_GHd*`、`*_GHL0~13`）：
  - `PeopleCheck fail`／`GetHeartAutoFail` ＝ 該妮姬當天已諮詢過（諮詢鈕灰），程式預期的狀況，不是故障。第三次診斷 14 圈：成功 7 次（第 3、4、5、6、7、9、11 圈）剛好用完當時剩餘 7/10；第 8 圈在 2/10 時也 fail（灰鈕）；第 12、13 圈畫面「諮詢次數 0/10」才是真的沒得做。
  - 我們的計數器只到 7，遊戲內已 10/10（計數器少算）；舊 `FailStreakBreak`（fail 連續 ≥ finish+3）在遊戲內還有次數時就放棄 → 違反規則 10／19，這就是 12-18 當天沒做完的成因。
  - 從角色頁做 `BackTitleNew()` 實測 67 秒回大廳，12-18 04:19–04:35 的 16 分卡住**沒重現，原因未知**（見「未驗證」）。
- 修法：`FrontlineBaseGetHeartNew4`（Nikke.py）＋`FrontlineBaseGetHeartCounselZero`＋樣板 `GHCounselZero.png`（「0/10」數字區 34x19）；去掉 FailStreakBreak，出口＝畫面 0/10 ＋ lock 當日完成檔；保留 `runtime>40`（使用者 12-05「在找到正確解法之前先不要拿掉次數」，見 agent/AGENT.md）。已接入 `FrontlineBase()`（原呼叫 New3）。
- `similar(0.97)` 出處＝離線實測：0/10 畫面 0.996～1.000，其餘 20 張（2/10、7/10、8/10 等）最高 0.933。
- 檢查：flow-check（New4 步驟走 StepNew 的 run_flow）、dup-check（重複來自既有 New/New2/New3 舊版，晉升時一併移除）、/initiative 自檢；simply-1 | yes | evidence: game-fix 規則10、todo-2026-12-10 12-15 段、AGENT.md:107 | deviation: 無（補充：0.97 出處已補於上）。
- 單跑（13:19–13:29）：`CounselZero`（13:27:25）→ 當日 `FrontlineBaseGetHeart` 完成檔建立 → BackTitleNew → `ExitAPP` → 放鎖；無殘留。
- 未驗證：①「還有次數時不會提早離開」只有離線證據，live 待 12-19 早班（應看到每次諮詢後繼續、最後 `CounselZero`，無 `FailStreakBreak`）；②12-18 BackTitle 16 分卡住的原因（與 todo-2026-10-22 同類，「繼續掛著」裁示已過期）；③觀察期從 12-19 起算。
