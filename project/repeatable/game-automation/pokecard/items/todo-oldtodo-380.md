# 舊 TODO.md 第 380 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 380–388 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] PokeCard: RunSelfPVP(5) 結束後視窗未關閉，拖垮遠端筆電** <sonnet>
  Notes:
  使用者原文（2026-09-12）：「RunSelfPVP(5) 結束後沒有把視窗關掉，造成跑
  RunPool(target="limit", win_target=50) 的時候兩個 account 都還在，遠端
  筆電不堪負荷運作極慢」。尚未查證根因（`RunSelfPVP()`/`CloseRemote()`
  相關程式碼、`ExitAPP()` 呼叫時機），只記錄使用者回報現象。依「診斷收斂
  紀律」（`commands/game-shared-change-guard.md` D 節）先存待辦，本輪
  優先處理另一件事（`friend_click` 收取失敗）。
