# `CapturePic("battle_not_found")` 補時間戳記，修復診斷截圖自我覆蓋

**狀態**：已完成（O1+O2 GREEN——O2修復本身已正確commit/push，但尚未生效於目前運行中的process；O3 RED，且已知有一次同症狀事故正在運行中的舊process上發生，使用者裁示暫不介入，需等下次process重啟才有意義驗證）
**記錄日期**：2026-09-17

## 內容

承接[items/todo-selfpvp-win-holo-reveal-not-recognized.md](todo-selfpvp-win-holo-reveal-not-recognized.md)（2026-09-17 17:06-21:15 卡住事故）：草擬 Contract 過程中想對事故當下看到的診斷截圖（`Ankulua\0AutoLog\Detail\battle_not_found.png`）做進一步裁圖分析，重新讀取時發現畫面內容已完全不同——變成另一場戰鬥失敗畫面。核對 mtime（`2026-09-17 21:14:49.98`，早於事故 21:15:26 解卡時點 37 秒），確認是**同一次事故裡、更晚一次 `BattleSurrender()` 失敗留下的覆蓋截圖**，20:4x 當下觀察到的「勝利!+瑪納霏holo獲得」原始畫面證據已永久遺失。

O1 audit 窮舉 `PokeCard.py`＋其 `import` 的 `common.py`／`utility.py` 全部 `CapturePic()` 呼叫點，共 **17 個**（`PokeCard.py` 13 個、`common.py` `pic_click()` 的 `find`/`wait` 分支各 1 個、`utility.py` 的 `RebootRemote()`/`RebootRemoteByChrome()` 各 1 個），逐一核對檔名產生式：**只有 `PokeCard.py` 的 `BattleSurrender()`（`common.CapturePic("battle_not_found")`）不帶時間戳記**，同症狀連續觸發必定互相覆蓋，這正是本次事故證據遺失的直接成因。

O2 修復：改成跟其餘 16 個呼叫點一致的命名慣例 `"{}_{}".format(time.strftime('%H%M%S'), "battle_not_found")`，只換檔名產生方式，不動觸發時機/邏輯。用 git-isolation 手法（`git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'` 取乾淨 base，在 scratchpad 疊加這一行修改、`hash-object -w` 建 blob、`update-index --cacheinfo` 只把這個 blob 指到該路徑、`git commit`（不帶尾端 pathspec，避免 git 改用工作區當下內容覆蓋掉純淨 blob））只隔離這一行進 commit，工作區其餘既有 WIP（`pool_target`/`self_pvp_win`/`BackTitle()`廣告點擊順序/`daily_reward()`條件分頁/`main()`收尾與`RebootRemote()`workaround 等）原封不動保留、未被夾帶。

commit `26cccc6`，已 push origin（`git@github.com:Rumi0118/game-automation.git`）+ nas（`Z:/Claude-code-work/claude-game-automation.git`），三方（本地/origin/nas）HEAD 核對一致均為 `26cccc62dde9756977b29af9bb243ff6e40e2eef`。

**執行過程中的一次自我糾正**：第一次嘗試 commit 時誤用 `git commit -m "..." -- <pathspec>`，該語法會讓 git 改採「當下工作區內容」而非已 staged 的乾淨 blob 來產生該路徑的樹狀內容（文件行為：帶 pathspec 的 `git commit` 會重新 stage 該路徑的工作區當下內容），結果把工作區其餘既有 WIP 全部夾帶進 commit（`git show --stat` 顯示 31 insertions/21 deletions，遠超預期的 1+1）。發現後立即 `git reset --soft HEAD~1`（此時尚未 push，安全）撤銷，重新 `git reset HEAD -- <path>` 清掉被污染的 index、重新 `update-index --cacheinfo` 套用乾淨 blob，改用不帶尾端 pathspec 的 `git commit -m "..."` 直接提交當下已 staged 的 index，核對 `git show --stat` 確實只有 1 file / 1+1 後才 push。

**本 Contract 明確不做**（原始事故畫面證據已遺失，無真實畫面可裁圖核對）：不修改任何樣板圖片、不調整相似度門檻/timeout、不修復「稀有卡獲得特效畫面」本身的辨識邏輯——留待該畫面下次真實重現時另開新 Contract。

**O3 狀態**：RED。**且已知不是單純的未來式等待**——執行後審核（23:0x）發現部署commit時（22:51:10）有一個活著的 `PokeCard.sikuli` process 早於此時啟動（21:00:31），folder mode 下尚未載入新碼；審核當下同時觀察到 account2 正卡在 `STATUS_BATTLE`（跟原始事故同症狀），`Ankulua`/`GF2`/`Nikke` 排隊等鎖已超過2小時——使用者知悉後裁示暫不重啟介入。這是「修復已完成但尚未生效於運行中process」，不是「修復失敗」，需等下次process重啟後才能真正驗證O3。另發現一項流程缺陷：本次執行漏做了 `agent/AGENT.md` P1「動手前確認process是否存活」的檢查，已另建 [items/done-folder-mode-deploy-liveness-check.md](done-folder-mode-deploy-liveness-check.md) 追蹤。

完整 Evidence 見 `plans/pokecard-capturepic-battle-not-found-overwrite/pokecard-capturepic-battle-not-found-overwrite.md`。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §12
