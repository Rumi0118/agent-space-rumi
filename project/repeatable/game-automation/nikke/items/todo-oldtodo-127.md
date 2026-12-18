# 舊 TODO.md 第 127 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 127–130 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] 修 Nikke InfinitePass() 呼叫未定義函式crash**
  原文：
  Nikke.py:262 的 InfinitePass() 呼叫 InfinitePassGetCheck()，但這個函式全檔案沒有任何 def 定義，是個一直存在的舊bug。2026-07-27、2026-07-28 log都各自撞到一次(Exception Error: global name 'InfinitePassGetCheck' is not defined)，都發生在該次執行快跑完(InfinitePass階段)時，watchdog隨後自動重啟，沒有造成資料損失，但每次都提早結束當輪任務。發現於「Nikke加速計畫」驗證過程中，跟該計畫本身無關。
