# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-09-08 · 建立六檔骨架

**使用者要求**：使用者手動建立空資料夾 `project/repeatable/home-assistant/home-assistant-maintain/`，並手動把既有的 `home-devices` 專案從 `home-life` 領域移入同一個新領域 `home-assistant`，要求把 `home-assistant-maintain` 專案補齊。

**做了什麼**

1. 讀 root `TAXONOMY.md`／`CONTRACT.md`，確認六檔骨架格式與新領域登記規則。
2. 讀既有的 `home-devices/` 六檔內容，釐清跟本專案的分工邊界：`home-devices` 管裝置規格單一真相來源，本專案管 HA 系統本身的維運/客製化。
3. 查 `TODO.md` `[HA]` 區塊與 llm-wiki `Home Infrastructure` 頁，整理出目前已知痛點/待辦清單，寫入 `agent/PROJECT.md`。
4. 補上 `INDEX.md` / `requirements-raw.md` / `agent/AGENT.md` / `agent/PROJECT.md` / `runtime/RESUME.md` / 本檔六份文件。
5. 同步更新 root `TAXONOMY.md` 與 `TAXONOMY.rules.json`，登記新領域 `home-assistant`（比照 2026-09-08 `asset-maintain` 新增領域的登記方式）。

**沒有做的事**

- 沒有對 `agent/PROJECT.md` 的痛點/待辦清單做任何現場查證或跟使用者逐項確認——內容全部來自既有文件反推整理。
- 沒有動手改過 HA 面板、任何裝置整合、或 VM 設定。
- 沒有把 `home-devices` 的內容搬過來或改動——那個資料夾使用者已自行移動完成，本次未動它。

---

## 2026-09-08 · 第一次實際連上 HA，記錄連線方式與現況

**使用者要求**：「嘗試連到 Home assistant 介面 http://192.168.14.99:8123/config/dashboard」，之後要求「先記錄狀況」。

**做了什麼**

1. 先用沙盒 Browser pane（`Claude_Browser`）導航到該網址——**頁面實際成功載入到登入頁，但使用者端看不到這個 pane**，回報「你頁面沒有開給我啊」。判定：這個沙盒瀏覽器不是使用者可見/可操作的介面，不適合需要使用者親自輸入帳密的場景。
2. 改用 **Claude in Chrome**（使用者本機已連線的真實 Chrome，`list_connected_browsers` 確認有一台 `isLocal:true` 的瀏覽器）開新分頁導航到同一網址。
3. 截圖確認：**這個分頁不是登入頁，是已登入狀態**（左下角帳號「Rumi」），代表使用者這台 Chrome 對 HA 有既有的持久化登入 session，不是每次都要重新輸入帳密。
4. 讀取畫面內容記錄現況（見下方「發現」）。

**發現（已用截圖驗證，非文件推測）**

- HA 可從 `http://192.168.14.99:8123` 正常連線，使用者本機 Chrome 有既有登入 session
- **HA Core 版本**：2026.9.1（畫面顯示「4 項更新」，其中列出 2 項：Home Assistant Core → 2026.9.1、eWeLink Smart Home → 1.4.6；另 2 項更新項目畫面未完整顯示，未記錄)
- `http://192.168.14.99:8123/config/dashboard` **不是標準 HA 路由**——瀏覽器實際停在「設定」總覽頁（設定分類清單：HA Cloud／裝置與服務／自動化與場景／分區分類與區域／應用程式／儀表板／語音助理／紅外線…），不是儀表板編輯/清單頁本身。HA 標準的儀表板管理路徑應為 `/config/lovelace/dashboards`；`/config/dashboard` 很可能被導回 `/config`。
- 尚未實際點進「儀表板」項目查看內容，使用者要求先記錄現況，還沒繼續往下操作。

**沒有做的事**

- 沒有輸入任何帳密（本來就不需要，session 已存在）。
- 沒有點進儀表板管理頁或做任何實際客製化操作。
- 沒有核對「VirtualBox VM vs Windows VM」的用詞落差（`agent/PROJECT.md` 已記錄的既有問題，本次未觸及）。
- 沒有記錄另外 2 項待更新的具體內容。
