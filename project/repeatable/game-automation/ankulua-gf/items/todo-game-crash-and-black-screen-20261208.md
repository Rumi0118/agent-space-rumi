# 遊戲在 Nox 裡閃退、啟動後整片黑畫面（2026-12-08）

**狀態**：待辦（open）

## 事實（遊戲 log、Detail log、模擬器 logcat 已查）

- 12-08 04:00~08:34 花在 `GFTitle` 約 153 分鐘；超過 6 分鐘的有 8 次、合計 142 分鐘（12-01~12-07 每天 2~5 次、12~39 分鐘）。
- 遊戲行程當掉 11 次：`FATAL EXCEPTION: UnityMain`，`SIGSEGV`／`SIGILL`，堆疊在 `libhoudini`（模擬器把 ARM 程式轉成 x86 的那層）。遊戲 APK 是 arm64-v8a。
- 模擬器保留的當機紀錄回到 12-05：12-05、12-06 為 0，12-07 1 次（native crash），12-08 11 次。
- 當掉後腳本約十幾秒就從桌面重開遊戲（04:38:18 當掉 → 04:38:31 重開）。
- 另一種：遊戲啟動後整片全黑、行程沒死，`GFTitle` 25 輪後關掉重開（例 07:05~07:30 連續 4 次黑畫面）。
- 正常啟動到主畫面約 4 分鐘（12-01~12-08 都一樣）。

## 不知道的

- 為什麼 12-08 突然大量當掉；黑畫面是否同一原因。遊戲 APK 版本 3.0810_324（2025-10-31 更新），沒有變。

## 關聯

- 證據：[MANIFEST](../runtime/evidence/2026-12-08-game-crash-black-screen/MANIFEST.md)
- 另一種畫面故障（全白）：[todo-nox-white-screen-exitgamefail-since-1003-1855.md](todo-nox-white-screen-exitgamefail-since-1003-1855.md)

## 成因查證（2026-12-08）

- 不是遊戲更新：資源檔最新是 11-13（`il2cpp` 檔每次啟動都重寫，不算更新）；Nox 主程式 12-05 後沒有變動。
- 重開模擬器擋不住：12-08 04:13 剛重開，04:38 就當掉。
- 查當機紀錄：`nox_adb -s 127.0.0.1:62001 shell ls -l /data/system/dropbox` 看 `data_app_crash`／`data_app_native_crash`。

## 審查紀錄

- 2026-12-08 simply-1 no：「每次 review 查當機次數」「本輪只記錄」沒有出處 → 同日已刪除，處理方式改問使用者。

## 追加查證（2026-12-08 09:40）

- 使用者 12-08 針對「本輪不動」：「用 /initiative 審核你的建議，我覺得不夠積極」。
- 當機紀錄現為 12 筆（多一筆 08:49）；08:49 之後到 09:40 沒有新的。
- 遊戲唯一一筆 native crash（12-07 14:39）堆疊在顯示繪圖層（`libEGL_adreno` → `glDrawElements`）；`/data/tombstones` 其餘多為 `media.codec`，與遊戲無關。
- 黑畫面那段 logcat 沒有繪圖錯誤，只有遊戲 `Activity pause timeout`（畫面程式沒回應）。
- 模擬器：記憶體可用 5.6 GB、儲存剩 73 GB；Nox 7.0.5.9、`graphic_engine_type=2`、CPU 2 核、`libhoudini` 2021 年版未變。
- 網路查詢沒有找到對這個組合有證實的解法。

## 建議做法（本輪做）

1. 今天排程跑完後用 `hold-lock.ps1 -Action Acquire` 持鎖（SikuliX 行程持鎖，排程會排隊；手動建的鎖擋不住）。
2. 備份 Nox 設定（`conf.ini`、`nox.vbox`）。
3. 用現在的設定反覆啟動遊戲，記每次結果（進到標題／黑畫面／閃退），先確認能重現。
4. 改 Nox 的圖形渲染模式，重開 Nox，同樣方式再量。另一項：Nox 記憶體 8,064 → 4,096 MB（12-08 裁示「降到 4 GB 試」），同樣方式量。
5. 有改善的設定留下，跑一次正式 GF 流程確認辨圖正常；沒改善的設定用備份還原。
6. 收尾 `GFExitGame()` 後放鎖。

- 2026-12-08 simply-1 no（建議做法）：「只改一項」無出處、還原寫兩次、持鎖做法沒寫明 → 同日已刪除／合併／寫明用 hold-lock.ps1。

## 使用者裁示（2026-12-08）

「可以實測
不改核心數
本地端已經 LOADING 夠重了不要再調高了」

## 2026-12-08 10:08:47 再次崩潰
- `data_app_crash`：`tw.txwy.and.snqx` `UnityMain` signal 11 (SIGSEGV)，fault addr 00007e0f0b99190c；10:09 腳本在桌面重開遊戲。當下模擬器 free+cache 約 1.1 GB／7.8 GB、ping 正常。

## 2026-12-08 Nox 記憶體 8→4 GB 試行（裁示「降到 4 GB 試」）
- 模擬器 MemTotal 4036244 kB；主機可用記憶體 2050→7231 MB。原設定備份 `D:\GameKnownGood\GF\2026-12-08_nox-config\`，來源是 `conf.ini` 的 `mem=`。
- 11:1x 查 `dumpsys dropbox`：改後沒有新的 `data_app_crash`（最後一次 10:08:47）。樣本只有約 1 小時，尚不能判定有效；下次 review 比對每日次數。
- 測試啟動時 `GFTitle` 仍要約 4 分鐘。

## 2026-12-08 11:3x 4 GB 試行判定失敗，已改回 8064
- 11:26:33 模擬器 `lowmemorykiller` 砍掉 `com.appautomatic.ankulua.pro2`（遊戲 RES 1.5 GB、free 48 MB），之後 Ankulua 服務 11:27、11:29 又死兩次；`dropbox` 有 `system_server_lowmem` 11:26:29。腳本停住不再動作。
- 已把 `conf.ini` 改回 `mem=8064` 並重啟 Nox（`MemTotal` 8029896 kB）。結論：本機 Nox 不可降到 4 GB。

## 2026-12-08 05:47→06:09 黑／白畫面
- 05:47:30 `Click Good End` 後到 06:09:08 共 21 分鐘，`GFTitleLoop10_0552/0600`、`GFTitleGFExitGame_0555/0603` 都是 2147 bytes（單色畫面）。屬本項，不是宿舍流程。

## 2026-12-09 /game-fix：閃退位置與處置
- 證據：模擬器 `/data/system/dropbox` 的 13 份 `data_app_crash`（UnityMain）堆疊最上層全是 `libhoudini`（ARM 轉譯層；遊戲裝 `arm64-v8a`，houdini 9.0.7a）。另 1 份 `data_app_native_crash`（12-07 14:39）在繪圖層。→ 換繪圖渲染模式對 13 份那一類沒有對應。
- 分布：13 次全在同一次開機（12-08 04:13～10:24，期間只重開遊戲）；之後開機到 12-09 11:35 為 0 次。只有一個出事的開機樣本，「重開模擬器可清掉」是相關性，不是已證實因果。
- 使用者裁示（12-09 AskUserQuestion）：「閃退就重開模擬器 (建議)」。
- 實作：外層 `Ankulua.py` 新增 `gameCrashedSinceBootNew()`（本次開機後的遊戲閃退紀錄）→ `restartNox_inner()`。
- 反向實測 11:34:56 通過（14 筆舊紀錄判定在開機前，未重開）。正向實測：11:35:30 `am crash` 造出紀錄。
- 正向實測通過：12:06:15 外層記 `Game crash recorded since emulator boot, restarting Nox.`（11:35 起被 GF2 單跑持鎖擋住，放鎖後立即處理）→ 模擬器重開（12:10 uptime 203s）→ 12:10:46 GF `Script Load`。
- 待確認：下一輪外層不再重開（舊紀錄應判定在開機前）、遊戲登入完成；接著 5 個排程日觀察（晉升收尾時 `gameCrashedSinceBootNew` 正名）。
- 本輪剩餘未做（12-09 用量上限中斷）：script-exit-white（構想：GF 在白畫面 `scriptExit` 前寫旗標檔，外層看到旗標就 force-stop＋am start AnkuLua）、收尾總表、效率 item「結案成效」。
