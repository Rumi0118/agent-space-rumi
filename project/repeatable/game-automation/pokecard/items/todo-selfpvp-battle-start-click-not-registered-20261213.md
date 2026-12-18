# self_pvp：按了「對戰！」但沒開打，腳本仍當成對戰中（2026-12-13）

建立：2026-12-14 `/game-log-review pokecard`。狀態：**2026-12-15 已接入 `PokeCard.py`、接入版單跑通過，觀察中**。

## 事實（12-13）
- 15:05:00 `battle self start`（`Clicked 2 of 2: 1780300945077.png`），兩帳號轉 `battle`。之後兩個視窗一直停在私人房「對戰！」頁：`Detail\150516_battle_not_foun.png`、`153456_battle_not_foun.png`、`154514_BTbackpre.png`、`155055_BackTitle_timeo.png`。
- 15:05–15:35：`BattleResult battle start` 158 次（`BattleResult` 自己按「對戰！」，一次只按一個視窗）、`BattleResult fail, battle not found` 120 次。
- 15:35:01／15:35:06 兩帳號 `battle timeout -> STATUS_HOME`（`BATTLE_FORCE_TIMEOUT` 30 分）。
- 重新進房 15:52:36，下一次 `battle self start` 15:59:32。勝場 15:00 是 2/5、16:01 是 3/5。
- 同日較輕的一次（只有 log）：14:52:32 `battle self start` 後 `BattleResult battle start`（60 秒內 4 次、到 15:05 共 33 次）、約 22 行 `unknown after recover`，15:00:28 回到正常（約 8 分）。

## log 特徵
- `battle self start` 後 60 秒內出現 `BattleResult battle start`。12-12～12-14 只有 14:52:32（4 次）與 15:05:00（5 次）兩次有，其他開戰都是 0。

## 另一段（分開記，不推因果）
- 15:35→15:52 約 17 分回不了首頁：`home` 迴圈、`BackTitle generic: back key (miss)`／`home verify=0` 6 輪，首頁圖示 `1778643843124.png` 命中 24 次；15:45、15:51 截圖兩窗仍在私人房。

## 程式碼對照（`PokeCard.py`）
- `handle_battle_self_ready`（約 1690–1729）：兩邊 ready 時 `click_all` 按「對戰！」後直接設 `STATUS_BATTLE`，沒有確認點擊是否生效。
- `BattleResult`（約 630–633）：看到「對戰！」鍵（`1778060103485.png`）就自己按。

## 不知道
- 兩個點擊都有送出，為何沒開打。

## 構想（給 `/game-fix pokecard`，未實作）
按完「對戰！」後，確認兩邊「對戰！」鍵都消失才轉 `STATUS_BATTLE`；還在就維持 `battle_self_ready`，下一輪兩邊一起再按。
依據：使用者 2026-11-23「要正面在運作前期解決問題讓步驟更精準而不是努力在事後補救」（`requirements-raw.md:540`）。
驗證：再遇到點擊沒生效時，log 出現第二次兩邊一起按、之後正常打完，沒有 `battle timeout`。

## 相關
- [battle 狀態沒有逾時出口（已結）](done-selfpvp-battle-status-no-exit-when-game-left-battle.md)：`BATTLE_FORCE_TIMEOUT` 是這次唯一的出口。

## 2026-12-14 實作（`/game-fix --all pokecard`）
- 新增 `PressBattleBothNew`、`handle_battle_self_readyNew`（舊函式與 `STATUS_HANDLER` 未改）。快照 `D:\GameKnownGood\PokeCard\2026-12-14_2322`。
- 14:52:32 那次的恢復過程：`BattleResult` 單窗按了 33 次（14:52:51–14:58:21），14:58:26 前按鍵才消失、開打成功。
- 單跑測不到的部分：只按到一邊時畫面長怎樣（單跑第一次刻意只按 account1 來看）。

simply-1 | no | evidence: PokeCard.py:1741、1746-1758、1789-1797；common.py:733-746、769-775；agent/PROJECT.md:130；本檔「構想」段 | deviation: ①`Battle_button_ready` 步驟(含 10 秒)可刪，且兩邊都看不到時一次都沒按就回 True；②`waitVanish` 用 `or` 無出處；③handler 內重按 `while` 可併入主迴圈；④10 秒無出處
2026-12-14 已改：刪準備步驟與 10 秒（改用 SikuliX 預設等待）、確認改成兩邊都消失、重按改由主迴圈下一輪（保留 `BATTLE_FORCE_TIMEOUT` 出口）。

## 2026-12-14 單跑結果

- 第一次單跑（刻意只按一個視窗）：23:47:36 `SINGLERUN forced single press` → 23:47:41 `battle self start not registered` → 23:47:46 `click_all Clicked 1 of 1` → 23:47:49 `battle self start` → 23:50:10 `Battle win`（6/6）→ 兩窗 `ExitAPP finish` → 放鎖。無 `battle timeout`、無 Traceback。
- 只按到一邊時的畫面（當下截圖，封存於 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-14\234741_BattleNotStarte.png`）：被按的那窗顯示「正在尋找對戰對手」，另一窗仍有「對戰！」；重按只點到剩下那顆就開打。
- `STATUS_HANDLER[STATUS_BATTLE_SELF_READY]` 已改接 `handle_battle_self_readyNew`（舊函式保留到晉升收尾）。

- 接入版單跑（12-14 23:53～12-15 00:22）：00:09:43、00:18:54 兩次 `battle self start`，之後 60 秒內沒有 `BattleResult battle start`；兩帳號 7/7、`ExitAPP finish` x2、`SINGLERUN done`。單跑副本封存同上資料夾。

晉升條件：排程日出現 `battle self start`、之後 60 秒內沒有 `BattleResult battle start`、沒有 `battle self start timeout`；連續 5 天（移除舊函式、正名、拿掉 #DBG 截圖）。

觀察檢查：起算=2026-12-15 天數=5 事件=battle.self.start$
