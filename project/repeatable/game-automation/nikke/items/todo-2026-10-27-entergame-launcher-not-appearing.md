# EnterGame：launcher 啟動後沒出現（2026-10-26 晚班起）

來源：使用者 2026-10-27 指示「EnterGame 的問題記錄到 EnterGame item 處理」。對應計畫 `nikke-20261026-evening-launcher-stall`（原記在 `todo-2026-10-26-evening-launcher-not-starting-then-silent-hang.md` 的症狀 2，後續 EnterGame 相關處理都在本檔）。

專案目標對應：維護 Nikke 點擊腳本，追蹤 fail，查成因後決定修／接受／延後。本 item 追的是 `EnterGame`（`Nikke.py:89`）裡「啟動 launcher」這一步為何連試仍看不到 launcher 圖。

## 事實
- 原始碼：`Nikke.py:93` 若 `1722238017424.png` 不存在 → `:100` `utility.RunCMD(r"C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe",10)` → `:101` `pic_click("1722237985536.png", sec=10, method="exist", delay=2, click_away=True)`；累計 tmp>12 印 `StartNikkeLauncher_WhileForceBreak`（`:104–:106`）。
- `utility.py:105–:126` `RunCMD`＝把指令打進 Windows 工作列搜尋框、按 Enter；結尾若搜尋面板還在就印 `RunCMD need check` 並點擊。
- 10-26 19:42～20:17 兩輪：`RunCMD cmd` 共 27 次（13／14 次各一輪），每輪 `1722237985536.png` Not Found，沒有指令後畫面截圖。10-26 17:32 的 `RunCMD cmd` 曾成功（17:33:33 `StartNikkeLauncherEnter`）。
- 10-26 23:13 那輪被動觀察：搜尋框文字為 `C:\NIKKE HMT\L\_ㄅ`、面板「找不到…對應的結果」、遠端輸入法為「中」（證據 `plans/nikke-20261026-evening-launcher-stall/evidence/O1-live-observation-2314-run.md`）。
- 2026-10-27 00:40 O2 探針單跑一次（`LauncherStartProbeNew`，未接線）：`RunCMD cmd` 後 `1722237985536.png` 在 10 秒內回 found；但指令後截圖（`Detail\004127_LauncherProbeAf.png`）是 NIKKE 的 UAC 對話框（發行者 PROXIMA BETA PTE. LIMITED，按鈕「是／否」），遠端畫面變暗。同次沒有 `RunCMD need check`。

## 不能說
- 不能說 19:42～20:17 兩輪也是 UAC 畫面（無截圖）；不能說 UAC 對話框是 launcher 沒出現的成因；不能說 launcher 視窗本身有沒有出現過。
- 不能說 23:13 搜尋框文字被打亂的成因（輸入法、打字速度或其他）；不能說 17:32 成功與失敗輪的差別。
- 不能說 `1722237985536.png` 在 UAC 畫面下為何回 found（該圖與畫面的關係未查）。
- O2 只有這一次單跑，不能外推。

## 待裁示
1. 遠端仍停在 NIKKE 的 UAC 對話框（未回應），要由使用者按「是／否」還是交給流程。
2. 是否追 `EnterGame` 對 UAC 對話框的處理（流程目前沒有點「是」的步驟；未查證這條是否與失敗輪相關），需要證據時可再單跑 O2 探針（附 UAC 前後截圖）。
3. 是否追搜尋框文字被打亂這一點（輸入法／打字方式），目前只有 23:13 一次被動觀察。
4. disposition 暫為 defer。

相關計畫：`nikke-20261026-evening-launcher-stall`
## 2026-12-04 /game-fix 現況
- 仍會發生：11-30 一次、12-02 十次、12-03 一次 `StartNikkeLauncher_WhileForceBreak`（12-04 零次）。已知成因分別有各自 item／修法；UAC 對話框那次維持 defer。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 StartNikkeLauncher_WhileForceBreak 只 12-06 一次。
