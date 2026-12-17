# todo — ExitAPP 右鍵叫出工作列選單，改走重開遠端機（2026-12-04）

## 事實
- 12-04 單跑：12:35:10 `ExitAPP_Start` → 12:35:17 `ExitAPP_right click fail` → 12:35:22 `ExitAPP_Fail` → 走既有後備 `utility.RebootRemoteByChrome()`（遠端筆電重開，含等 5 分鐘）。
- 截圖 `Detail\123522_RebootRemoteByC.png`：畫面右下是 Windows 工作列右鍵選單；右鍵座標 (1587,1016) 落在工作列系統匣區。當時工作列有兩個 NIKKE 圖示，遊戲停在同步器增強畫面。
- 同日 12:53:13 的 `ExitAPP` 正常（12:53:21 放鎖）。
- 11～12 月 Nikke log 的 `right click fail` 只有這一次。`ExitAPP_Fail` 另有 12-03 三次（成因未查）。

## 待做
- 再發生時對照當下截圖，看樣板 `1729579032719.png` 命中在哪個位置。

## 不能說
- 不能說 12-03 的三次 `ExitAPP_Fail` 同一成因。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 ExitAPP fail／ForceBreak 4 次（12-06:2、09:1、11:1），成因仍未逐次判定。
