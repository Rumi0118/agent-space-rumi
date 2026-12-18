# TODO — 自我對戰 account1 加入房間時密語「對不上」（打錯密碼？）2026-11-14

> 目標：維護 PokeCard 點擊腳本，持續追蹤 log 裡的 fail／異常，逐項查成因，決定修、接受或延後，直到兩個帳號的每日任務都收完。
> 本項對應目標中的「自我對戰（`RunSelfPVP`）account1 進房後密語檢查不過、勝場 0」這一個症狀。
> 與 [done-selfpvp-private-room-newui-20261029.md](done-selfpvp-private-room-newui-20261029.md) 的關係：該 item 記「離房後確認框沒按 OK 造成無限迴圈」（11-14 已補 OK 點擊）；本 item 只記「為什麼會出現第一次不符」。兩者是不同機制，分開記錄；**這次同一時段發生，不代表有因果關係**。

## 事實（2026-11-14）

### 程式碼（已讀 `PokeCard.py`）
- 密碼輸入：`type_password_and_ok()`（約 826–837）：等 `pvp_password_dialog_title.png`（0.95，10 秒）→ 點標題下方 150px 的輸入框 → `BACKSPACE`×12（每次 0.2 秒）→ `common.slow_type("zxcvbnml")`（逐字 `type(ch)` 後 `wait(0.5)`，`libs/common.py:777`）→ 等 3 秒 → 點 `pvp_password_ok_btn.png`。**輸入之後沒有任何「打進去的字對不對」的檢查**。
- `Join_room` 的 action（約 887–893）：`type_password_and_ok()` → `pic_click("pvp_private_room_header.png", sec=300, method="find")` → `pic_click("pvp_password_ready_marker.png", sec=10, method="find")`（**預設相似度**）。
- 密語檢查在 `handle_battle_self_ready`（約 1352）：`region.exists(Pattern("pvp_password_ready_marker.png").similar(0.90), 0)`，沒有就印 `password marker mismatch -> leave room` 並離房。
- `pvp_password_ready_marker.png`（4361 bytes，6 月存的）是「zxcvbnml」這 8 個字的小裁圖（已看過圖）。它同時被用在「Join_room 完成」（預設相似度）與「密語相符」（0.90），兩處門檻不同。

### log（`PokeCard_2026-11-14_Log.txt`，主 log 新→舊）
- 本輪 15:42:17 開始；account1 第一次自我對戰進房：`pvp_password_dialog_title` 15:49:59 → 到 `pvp_private_room_header` 15:52:32（**間隔約 2 分 33 秒**）→ 同一秒 `Found: pvp_password_ready_marker.png`（預設相似度）→ 15:52:56 `battle self ready` 就 `password marker mismatch -> leave room`（0.90 沒過）。
- 第二次獨立進房：dialog 15:55:23 → room_header＋ready_marker `Found` 15:57:49 → 同一秒 `password marker mismatch`（間隔約 2 分 26 秒）。
- 之後 15:58:05 起進入固定節奏的重複（account1 約每 25 秒、account2 約每 25 秒交替），至 16:46:21 仍在；與 [newui item](done-selfpvp-private-room-newui-20261029.md) 的「確認框沒按」迴圈重疊，**獨立發生的第一次不符只在 15:52:56、15:57:49 兩次有完整前因可確認**；其餘 180 筆左右是重複（總數：不符 182＝account1 154／account2 28；`battle self ready` 674）。account2 的 28 次是否也各自是獨立錯誤，未逐筆核對。
- 11-13 本機 log 有 156 筆不符、PwMismatch 截圖 `231443/231452/231508_account1`、`235408_account2`（NAS／Detail），未逐張看。
- 看過的 3 張 PwMismatch 截圖（11-14 `155749_account1`、`162805_account2`、`163336_account2`）：**畫面上都已經是「取消對戰：確定要結束對戰嗎？」確認框**（背景模糊），看不到房間裡密語欄的字；`162805` 被另一個 Claude 視窗遮住。也就是這個 `#DBG` 截圖點拍在返回箭頭之後，**沒有留下「打進去的字是什麼」的證據**。
- 11-14 155749 那張右側 account2 窗口顯示房間密語為 `zxcvbnml`（正確字串），可知 account2 當作房主時房內密語正確；account1 當時被確認框蓋住，看不到。

### 更早的觀察（前段 session，單一樣本）
- 曾看到一次實際打出 `cvbnml`（前面掉字）；原因當時未查。僅此一筆，**不能外推為每次的原因**。

## 不能說
- 不能說這是「打錯密碼」：沒有任何一張畫面證據拍到輸入框內容；log 只能證明「0.90 的標記比對沒過」。比對沒過可能是字沒打對、也可能是畫面載入／縮放／反白造成相似度下降、或標記裁圖本身與目前畫面不夠像。
- 不能說是遠端桌面掉字（候選，未驗證）：沒有同一時間的輸入框截圖。
- 不能說 account1 比 account2 容易出錯是成因：154 vs 28 被確認框迴圈放大，兩帳號獨立發生次數未量。
- 不能說 11-13 的 156 筆與今天是同一原因：未看畫面。
- 不能說「Join_room 預設相似度找到標記＝密語正確」：預設門檻低，與 0.90 的結果相反就是反例（15:52:32 找到、15:52:56 不符）。
- 不能說已修復／已解決。

## 待裁示
需要使用者裁示；先講對應目標：這是「自我對戰進房後第一次就不符」的成因，不處理的話，只要出現一次不符就要走離房重進。

候選（皆需 `/game-fix`＋known-good 快照，不動 `libs/common.py`）：
- A. **先補證據（只加截圖）**：在 `type_password_and_ok()` 按 OK 之前與 `Join_room` 完成後各拍一張 `#DBG`（兩帳號各 ≤3 張），等自然再發生一次看輸入框／房內密語實際字樣；之後再決定修法。不新增動作。
- B. **把 `PwMismatch` 的 `#DBG` 截圖點移到返回箭頭之前**（現在拍到的是確認框，沒用）。屬 A 的一部分，也可單獨做。
- C. **輸入後驗證再往下**：輸入完在 OK 前用同一個 0.90 標記比對，不符就清空重打（有限次、不是跳過）。是新增行為，需裁示；與「最小幅度」衝突時不做。
- D. **標記與門檻對齊**：`Join_room` 與 `handle_battle_self_ready` 用同一個相似度，避免「預設門檻通過、0.90 失敗」造成進房後才發現。屬調整門檻，需有畫面證據再動。
- E. 不處理，等自然發生再說。

建議（僅供參考）：先做 B＋A，因為目前最缺的是畫面證據；規則 1：沒有直接證據前不選 C/D。

## 狀態
- 純記錄。未改程式碼、未跑行程、未動鎖。
- 相關：[done-selfpvp-private-room-newui-20261029.md](done-selfpvp-private-room-newui-20261029.md)（確認框 OK 已補，自然迴圈待驗證）。

## 裁示結果（2026-11-14）
- 使用者選「輸入後先驗證再往下」（候選 C）→ 決定：fix。`待裁示` 標為已裁示。
- 做法範圍：`type_password_and_ok()` 輸入完、按 OK 前，用同一個 0.90 標記比對（`pvp_password_ready_marker.png`）檢查輸入框；不符就清空重打（有限次，終點＝次數用完回 False，交給既有 `run_flow`／`BackTitle` 重試路徑，不跳過、不 `STATUS_EXIT`）。約束：最小幅度、不動 `libs/common.py`、先做 known-good 快照、`#DBG` 截圖保留供看實際字樣、不說「已修復」除非 live 看到輸入驗證通過或抓到重打。
- 注意（未驗證）：標記是「房內密語顯示」的裁圖，輸入框（輸入畫面）與房內顯示可能長得不一樣，要先看輸入框實際長相再決定比對對象——實作前先用畫面確認。

## 實作記錄（2026-11-14 21:4x，/game-fix --all pokecard 階段 C，進行中）
- 還原點：`D:\GameKnownGood\PokeCard\2026-11-14_2144`（233 檔；今天無完整 run 標記，用 `-Force -Reason`：現況＝11-14_1744 快照＋handle_battle 未完成對戰 OK 框 5 行〔單跑 live 驗證過〕）。
- 步驟 2（先看輸入框長相，規則 1／裁示結果的「注意」）：`type_password_and_ok()` 在 `slow_type` 之後、點 OK 之前加 `#DBG` 截圖 `HHMMSS_<帳號>PwTyped`（`PokeCard.py` 約 837）；另加 `#TMP` 單跑 harness（檔尾 try 區塊，`EnterGame`→兩帳號各跑 `PersonalEnterSelfPVP`→`ExitAPP`）。尚未改任何行為。
- 21:44 起 Nikke 排程（java pid 11636）佔鎖；PokeCard 單跑已啟動並在 semaphore 排隊，**未去動 Nikke 行程與鎖**。
- 尚未驗證；不寫已修復。

## 實作記錄續（2026-11-14 22:2x–22:4x，/game-fix --all pokecard 階段 C）
### 事實
- 第一版單跑 harness 漏了 `BackTitle`（`EnterGame` 後直接 `PersonalEnterSelfPVP`），遊戲停在標題畫面、函式約 2 分鐘後回 0，沒拍到 PwTyped；已補 `BackTitle` 迴圈（每帳號最多 20 次）後重跑。Nikke 22:08 重新佔鎖，本輪排隊約 10 分鐘、22:18:47 取得鎖（沒去動 Nikke 行程與鎖）。
- 第二次單跑 22:29:35 到達密語對話框，`Detail\222947_account2PwTyped.png`（打完字、按 OK 前）：對話框「輸入密語」中央欄位顯示 `zxcvbnml`（灰字、淺色欄位底），畫面底部另有輸入列顯示 `zxcvbnml|` 與「確定」。**輸入框的字樣與房內顯示（`pvp_password_ready_marker.png` 的來源）是不同畫面**，所以不拿舊 marker 驗輸入框，改裁新樣板 `pvp_password_typed_marker.png`（94×24，從上述截圖裁輸入欄文字）。
- 這張只證明「這次 account2 打對了」，不證明過去的不符是打錯（過去沒有輸入框截圖）。
### 改動（PokeCard.py `type_password_and_ok`）
- 外層 `for attempt in range(3)`：點輸入框→BACKSPACE×12→`slow_type`→等 3 秒→`region.exists(Pattern("pvp_password_typed_marker.png").similar(0.90), 3)`；通過才點 OK 並印 `password typed verified attempt N`；不符印 `password typed mismatch attempt N -> clear and retype` 並重打；3 次用完 `return False`（交既有 `run_flow`／`BackTitle` 重試路徑，不跳過、不 `STATUS_EXIT`）。
- `#TMP`：單跑時 account2 第一次故意打 `zxcvbnmX`，用來驗證不符→重打路徑；account1 走正常路徑。
### 不能說
- 尚未 live 驗證，不寫已修復。0.90 對輸入欄文字是否在 account1 視窗也過、有無誤判（對的字被判不符而連打 3 次），要看下一輪單跑 log。

### 驗證（2026-11-14 23:07，新版單跑，java pid 132，鎖 23:01 取得）
- account2（`#TMP` 第 1 次故意打 `zxcvbnmX`）：log `23:07:18 password typed mismatch attempt 1 -> clear and retype` → `23:07:31 password typed verified attempt 2`。畫面：`Detail\230713_account2PwTyped.png` 輸入欄為 `zxcvbnmX`、`230730_account2PwTyped.png` 為 `zxcvbnml`。→ 「不符→清空重打→通過」路徑 live 確認。
- account1 正常路徑（第 1 次就該通過）：log `23:10:36 password typed verified attempt 1`（沒有誤判成不符）→ 23:12:44 進房。畫面 `231035_account1PwTyped.png`。→ 正常路徑 live 確認。

## 收尾（2026-11-14 23:3x）
- 清理：`#TMP` harness 與 `#TMP` 錯字行已拔；`#DBG` 的 `PwTyped` 截圖已拔。**保留 1 行** `CapturePic("..._PwTypedMis")`（`type_password_and_ok` 不符分支，`PokeCard.py` 約 842）：理由＝過去的不符從來沒有輸入框畫面證據，這行只在判定不符時才拍，正常路徑不產生截圖；下次自然發生不符就能看到輸入框實際字樣。
- 與 known-good 快照 `2026-11-14_2144` 比對，該區域只有 `type_password_and_ok` 的改動。`dup-check -Function type_password_and_ok`：無 ≥4 行重複片段（不需抽取）。
- 單跑收尾：兩帳號 `ExitAPP` 都有跑，`RemoteRun_lock.txt` 23:12:48 釋放；之後沒有 PokeCard java（現存 java 2964 是排程的 Ankulua，非本項）。
- 證據圖：5 張 `PwTyped` 留在 [evidence-password-verify-20261114/](evidence-password-verify-20261114/)；其餘 3 張測試用 EBSP 截圖與這 5 張的 Detail 原檔依規則 9 封存到 `<NAS-SMB>\OldData\game-fix\pokecard\2026-11-14\Detail\`（含 MANIFEST，複製後檔案數／大小核對一致才刪本機）。
- 升級仍失敗時鎖佔用（規則 10 ③）：3 次打不對就 `return False`，交既有 `run_flow`／`BackTitle` 重試與逐級升級路徑，沒有新增跳過或 `STATUS_EXIT`；鎖佔用時間由既有路徑決定，本項沒有改變。

### 結論與不能說
- 已 live 確認：①不符→清空→重打→通過（人為注入 `zxcvbnmX`，有 log＋畫面）；②正常路徑第 1 次通過（account1、account2 重打後各一）。
- **不能說已修復**：從未自然觀察到一次不符；過去不符的真正原因（打錯字、還是比對／畫面問題）仍不知道。這次改動只保證「輸入框字樣不對就不會往下按 OK」，不證明歷史的不符就是這個原因。
- 還沒驗證：0.90 在長時間排程下對輸入欄文字有無誤判（對的字被判不符而連打 3 次）；判準＝自然排程 log 出現 `password typed mismatch` 時，對照 `PwTypedMis` 截圖看實際字樣。
- 狀態：已實作、live 驗證通過（人為注入錯字＋正常路徑），自然發生待觀察。

## 2026-11-17 /game-log-review：`password marker mismatch` 再出現一次（account1，15:22:14）
### 事實
- 11-17 `15:22:14 account1 password marker mismatch -> leave room`（出處 `PokeCard.py:1385`），發生在 15:22:11 `EnterGame Reboot.bat` 之後 3 秒，也就是 find_games 逾時重開機後回到遊戲的那一輪 selfPVP 進房階段。
- 試讀 `Detail\152230_pvp_leave_confi.png`（`pvp_leave_confi` 標籤，15:22:30）：畫面是遠端桌面（有 cmd 視窗、GF／Nox），**不是遊戲畫面**，沒有密語欄位可看，所以這次仍沒有「密語欄位實際打成什麼」的畫面證據。
### 不能說
- 不能說這次是「打錯密碼」還是重開機後畫面未穩（時間點緊接 `Reboot.bat` 後 3 秒，兩種都有可能），也不能和 11-14 的案例合併成單一成因（方法論 5）。
- 不能說離房後有沒有重新進房成功以外的結論：這輪 selfPVP 最終有跑完（有 `GREEN LIGHT complete run`）。
### 待裁示
- 無新增（既有的「先驗證再按 OK」守門仍在；要不要在 mismatch 時多截一張欄位圖屬新增截圖，等第二個非重開機後的案例再決定）。

## 2026-11-18 /game-log-review：`password marker mismatch` 再出現（account2，15:05:03，緊接 `Reboot.bat` 之後）
### 事實
- `15:04:59 EnterGame Reboot.bat` → `15:05:03 account2 password marker mismatch`（`PokeCard.py:1385`）→ 15:05:19／15:05:21 `pic_click wait Failed` `pvp_leave_confirm_ok_btn.png`、`1785172034659.png`。截圖 `150503_account2PwMisma.png`（已開）：畫面是遠端桌面（cmd 視窗顯示 PokeCard.bat 輸出），不是遊戲畫面，沒有密語欄位可看。
- 與 11-17 15:22:14 那次同型：兩次都發生在 find_games 逾時→`Reboot.bat` 後 3～4 秒，這是 `password marker mismatch` 連續兩個排程日出現在「重開機後馬上」的位置（只是時間規律，不是因果）。
- 之後 15:38、15:46 `password typed verified attempt 1`（11-14 新增的守門），自然路徑通過；這輪 `password typed mismatch` 一次都沒出現。
### 不能說
- 不能說這次是打錯密碼：截圖是遠端桌面；重開機後 account2 可能仍在舊房間或畫面未穩，與 11-14（有畫面證據的打錯案例）不能合併成單一成因（方法論 5）。
- 不能說兩個「重開機後」案例同因：11-17 account1、11-18 account2，各只有一張非遊戲畫面。
### 待裁示
- 無新增（沿用 11-17：要不要在 mismatch 時多截欄位圖，等「非重開機後」的案例再決定；這次仍是重開機後）。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §7

## 2026-12-06 /game-fix --all：重打守門的 live 樣本

- 12-04 非排程單跑：`11:33:18 password typed mismatch attempt 1 -> clear and retype` → `11:33:30 password typed verified attempt 2`，之後正常進房。當輪 log 沒有 `Reboot.bat`，是第一個「非重開機後」的不符案例。
- 這次沒有拍到輸入框畫面（重打路徑沒有截圖），為什麼第一次不符仍未知。
- 排程日 11-30、12-02、12-03、12-05 都是 attempt 1 就通過。

## 2026-12-15 `/game-fix --all pokecard`：原因查到，結案

- 11-18～12-14 自然發生的 `password typed mismatch` 截圖看了 11 張（NAS Record 10 張＋D: 1 張）：全是輸入框字元漏掉或順序顛倒，即按鍵經遠端桌面傳送時掉字／亂序。
- 處置：11-14 的「按 OK 前比對字樣、不符清空重打」照用；11-14～12-14 log 12 次不符，都在第 2 次通過，每次約多 12 秒。
- 改用貼上可避開逐鍵傳送，但需要另驗遠端剪貼簿，收益平均每天約 5 秒，本輪不做。