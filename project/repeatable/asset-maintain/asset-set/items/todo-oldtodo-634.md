# 舊 TODO.md 第 634 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 634–639 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] runtime log 被 git 追蹤造成 status 噪音** <haiku>
  Notes:
  CommuteWeatherApp 的 error.log、ask-gemini-web 的 gui-error.log 等是執行期產物，每次查 git status 都會出現。
  已追蹤的檔案要先解除追蹤（保留本機檔案的那種模式）才會停止出現，並補上 gitignore pattern。
  注意先確認這些 log 沒有被任何 SOP 當成除錯依據需要跨機器共享。
