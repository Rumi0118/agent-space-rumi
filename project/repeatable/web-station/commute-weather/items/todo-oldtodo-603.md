# 舊 TODO.md 第 603 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 603–614 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] CWA API key 已進 git 歷史，需換發** <sonnet>
  Notes:
  CommuteWeatherApp 的 cwaAuthKey 於 commit 690e8c4 進入 git 歷史，至今仍在追蹤中的 work-script/CommuteWeatherApp/config.json。
  磁碟上另有 work-script/ipad-todo-app/config.json 帶同一把（2026-08-27 已加 gitignore，未曾進 git）。
  影響評估：該 key 以 URL query 參數傳給 CWA 開放資料 API，濫用後果為配額耗盡，非資料外洩，嚴重度中低。
  處理順序：
  - (1) 使用者到 CWA 開放資料平台換發新 key —— 只有使用者能做，Claude 不碰帳號
  - (2) 換發後 Claude 更新兩份 config.json 與 knowledge asset reference-cwa-opendata-api/CONTENT.md
  - (3) 決定要不要 git rm --cached + 加 config.example.json 停止未來追蹤（代價：全新 clone 還原時缺 config.json，需文件說明）
  - (4) 清歷史需 git filter-repo + origin/nas 雙 force-push，會重寫所有 commit hash，預設不做
  盤點日期 2026-08-27。
