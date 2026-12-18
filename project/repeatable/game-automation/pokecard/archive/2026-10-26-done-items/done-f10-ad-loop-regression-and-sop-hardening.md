# 兩起回歸事故（不同根因）+ 診斷截圖加強 + 方法論固化進command

**狀態**：已完成
**記錄日期**：2026-09-09～09-10

## 內容

`c05a187`部署後跑的兩輪，兩帳號都同時卡在`friend_click`逾時（比修復前更差）。使用者用`/project-run`要求判定是不是這次修復造成回歸——開`plans/pokecard-f10-ad-loop-regression/`，判定第一起事故（17:xx）**不是`c05a187`回歸**，是MuMu廣告異常高頻復發（16次vs歷史1-4次）＋兩帳號完賽時間巧合接近兩個環境因素疊加。兩輪獨立審核都獨立重新推導過關鍵數字，結論一致。

晚上9點又發生一次，使用者直接指出「你聲稱成功第三次了」——查證後發現**這次是不同根因**：幾乎沒有廣告干擾，卡在另一個模板（「他人的收藏」分頁按鈕）當天檢查22次、0次成功。使用者要求在`friend_click()`這個檢查點失敗時就截圖（commit`0aeb89a`）。

使用者要求把這幾輪教訓固化進`commands/game-shared-change-guard.md`：C節追加「已派出獨立審核不等於可以先講完成語氣的話」判準；新增C-1小節「排除性結論的範圍只到當次事故，不是對症狀本身的永久結論」——直接以這兩起同一天但不同根因的事故當案例。GF2、Game scheduler兩個peer session都已確認無異議並各自補充案例。

完整Evidence見`plans/pokecard-f10-ad-loop-regression/pokecard-f10-ad-loop-regression.md`（O1/O2皆GREEN）。
