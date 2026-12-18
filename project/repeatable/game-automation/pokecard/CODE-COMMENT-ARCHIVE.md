# PokeCard.py 歷史行內註解封存

`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`（2026-09-21）執行時搬出。收錄範圍：PokeCard.py 裡**沒有對應 `plans/<contract>` Contract 檔案**的舊「F#事故」/「獨立 review」敘事——這幾處在原始碼裡刪掉後就沒有其他地方留著完整原文，所以整段搬過來存底。**有** Contract 檔案的敘事不重複抄一份在這裡，去對應 `plans/<contract>/<contract>.md` 的 Evidence 段落查，或查 `agent/PROJECT.md`「Contract 修復索引」表格找入口。

每條格式：程式碼位置（函式/約略行號，精簡前）→ 原文逐字保留。

---

## `HOME_TIMEOUT` 常數旁（精簡前約138-141行，F7，commit `fdfcc59`）

```
HOME_TIMEOUT = 20 * 60  # 20 分鐘，home 狀態超時直接 EXIT
# F7（2026-09-03, commit fdfcc59）：獨立於 BackTitle() 內部 BACKTITLE_TIMEOUT escalation 的外層保底，
# 計時用獨立欄位 acc["home_since"]（不可沿用 status_time，會被 BackTitle 重設打斷）。
```

## `BackTitle()` 重開機前重設 home_since（精簡前約339-341行，F7修復，獨立subagent審核發現）

```
acc["region"] = None  # 清掉 region，下一輪走 EnterGame 重啟遊戲
# 給這次真的重開機一個全新的 HOME_TIMEOUT 額度（F7 修復，獨立 subagent 審核發現）：
# RebootRemote() + EnterGame() 重新連線可能耗時逼近甚至超過 HOME_TIMEOUT 剩餘額度，
# 若不重設，外層 home_since 保底可能在重開機/重連還沒跑完時就搶先把帳號判定放棄。
acc["home_since"] = time.time()
```

## `PassClick()` 兩張X圖案收緊相似度（精簡前約459-462行，F7事故，2026-09-03新增，獨立subagent審核兩輪）

```
common.pic_click("1778648527681.png", region=region)
# 2026-09-03 新增（F7 事故）：這兩張裁得很緊、只有 X 圖案本身（無外框圓底），
# 比這個 fallback 區塊裡其他樣板圖都更泛用。獨立 subagent 審核兩輪都認為跨畫面誤點
# 風險偏高，第二輪建議比照本檔最高規格（0.96，見開頭 pool_target_obj 等定義）收緊，
# 而不是用本檔一般常見的 0.80/0.90
common.pic_click(Pattern("1788410216887.png").similar(0.96), region=region)  # 卡片詳細畫面關閉鈕
common.pic_click(Pattern("1788410217108.png").similar(0.96), region=region)  # 「火箭隊的野心」活動畫面關閉鈕
```

## `daily_reward()` 的 `_claim_all_reward_tracks()`（精簡前約947-949行，F10續修v2，2026-09-09，使用者否決「BackTitle回到標題就算數」寫法）

```
def _claim_all_reward_tracks():
    # F10 續修 v2（2026-09-09，使用者否決「BackTitle 回到標題就算數」寫法）：
    # 還沒真的點到領取鍵前 return False，不呼叫 BackTitle，維持「必須真的領到」
    # 的把關；真的點到才設 claimed=True。
    if not region.exists("1778061107345.png", 0):
        return False
```

## `handle_friend_click()` 的 BackTitle 單次嘗試改檢查回傳值（精簡前約1083-1084行，F10，2026-09-09）

```
if friend_click(account_name, acc):
    # F10（2026-09-09）：PokeCard的BackTitle()單次嘗試就回傳，不像Nikke/GF2會while
    # 到真的回到標題——改成檢查回傳值，沒回到標題就不推進，比照handle_home()用法。
```

（同一段落緊接著的 `plans/pokecard-friendclick-completion-timing`／`plans/pokecard-friendclick-cross-account-starvation-root-fix` 兩個有 Contract 檔案的敘事，不在此重複收錄，查對應 Contract 或索引表格。）

## `handle_exit()` self_pvp 分支：reboot_count>3 不可恢復終點（精簡前約1160-1164行，獨立review 2026-09-06抓到的問題）

```
elif acc.get("reboot_count", 0) > 3:
    # BackTitle() 判定連線真的不可恢復（reboot_count>3）才會直接設 STATUS_EXIT，
    # 這是刻意設計的終點（見 BackTitle 該分支註解），retry ENTER 只會重演同樣的失敗，
    # 形成 ENTER_TIMEOUT(10min)->HOME->BackTitle 15min escalation->reboot_count still>3
    # ->EXIT 的無窮迴圈，不能一概當成「可重試」（獨立 review 2026-09-06 抓到的問題）
    common.write_log("{} self_pvp EXIT with reboot_count>3 -> STATUS_IDLE (unrecoverable)".format(account_name))
    acc["status"] = STATUS_IDLE
```

## `handle_exit()` self_pvp 分支：非正常完成回ENTER重試+重置secondary_timeout（精簡前約1167-1172行，2026-09-06事故修復，獨立review抓到）

```
else:
    # 非正常完成（例如 HOME_TIMEOUT 被迫退出，但連線仍可恢復）：夥伴可能還在等自己一起
    # battle_self_ready，回 ENTER 重新嘗試進場，不要永久卡在 IDLE 拋棄夥伴
    # （2026-09-06 事故修復）。重置 secondary_timeout：這是一次全新的進場嘗試，
    # 不能沿用先前 handler timeout 留下的舊旗標，否則之後就算真的打完也會被
    # RunSelfPVP 誤判成「這輪有帳號 timeout」而不鎖 daily_reward（獨立 review 抓到）
    common.write_log("{} self_pvp EXIT before win_target -> retry ENTER".format(account_name))
    acc["status_time"] = time.time()
    acc["secondary_timeout"] = False
    acc["status"] = STATUS_ENTER
```
