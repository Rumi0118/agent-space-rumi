# 舊 TODO.md 第 17 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 17–26 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] 驗證 GF2.py 補回的 semaphore 實跑** <sonnet>
  Notes:
  2026-08-29 補回 GF2.py 的 wait/lock/finally release（L718/L720/L743-745），Jython 語法檢查已過，但未實跑。
  同批的 Ankulua.py、Bahamut.py 已實跑驗證通過。
  驗證方式：GF2 下次被觸發後查 GF2_<date>_Log.txt，應依序出現
  「RemoteRun_lock.txt wait.」→「created.」→「GF2_Start.」→ 流程 →「deleted.」。
  這條沒通過之前，plans/game-script-semaphore-restore/ 的 Contract O2 不得宣稱 GREEN。
  另一條線：2026-08-29 GF2 被觸發三次（06:02、18:05、23:17），只有清晨那次跑完；
  18:05 那次 log 停在 EnterGame_StartGF2Launcher，23:17 那次完全沒寫 log，待查。
