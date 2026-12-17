# AGENT — 新 session 進入點

> 接手本專案的第一份文件。**照順序做完再動手。**

---

## 0. 開場檢查（每個新 session）

1. 讀本頁。
2. 讀 `../runtime/RESUME.md` —— 現在做到哪、下一步是什麼。
3. 讀 `PROJECT.md` —— 專案的基準資料 / 規格。
4. 非瑣碎工作 → 依 root `CONTRACT.md` 開 `plans/<name>/`，先寫 Contract 再動 targets。

## 1. 真相優先序

```
使用者當下的口頭回報／現實量測          ← 最高
  > agent/PROJECT.md
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 2. 紅線

- **HA 登入頁不碰密碼欄位**——使用者要自己開瀏覽器登入 Home Assistant，Claude 不輸入帳密。登入後才協助導覽/點選調整，不是純文字引導。（2026-09-08 發現：使用者本機 Chrome 對 HA 常有既有的持久化 session，不一定每次都會跳登入頁——先截圖確認畫面狀態再判斷，不要預設一定要走登入流程。）
- **連 HA 要用 Claude in Chrome，不要用沙盒 Browser pane**——2026-09-08 實測沙盒 `Claude_Browser` 能載入頁面但使用者端看不到，使用者需要親自確認畫面/輸入帳密時完全沒用。改用 `claude-in-chrome`（使用者本機已連線的真實瀏覽器）。
- **HA 主機是唯一主機、無備援**——桌機或 VirtualBox 一關，HA 整個停掉。不要建議或執行任何可能導致桌機/VirtualBox VM 關機、重啟的操作，除非使用者明確要求。
- **裝置規格不在這裡記**——具體裝置型號/規格一律連結 [`../../home-devices/`](../../home-devices/agent/PROJECT.md)（`[[project-home-devices]]`），本專案只記 HA 系統本身的維運與客製化狀態，避免規格分散漂移。
- **這台 PC 禁止新增常駐 server/service**（2026-08-22 確認，見 llm-wiki `Home Infrastructure`）——記憶體長期接近滿載，任何新常駐服務一律部署到 NAS，不要跑在這台桌機。
- **git 不准 `add -A` / `add .`** —— 本 repo 永遠有其他 session 的進行中修改混在 working tree，一律只 `git add` 當次真正改到的檔案。
- **不要在使用者沒明說狀態變更時，假設專案現況已改變。**
- **本專案骨架剛建立（2026-09-08），尚無實際維運內容**——`agent/PROJECT.md` 的痛點/待辦清單是從 `TODO.md` `[HA]` 區塊與 llm-wiki `Home Infrastructure` 頁反推整理，不是使用者當場逐項確認過；引用前先跟使用者核對現況。
