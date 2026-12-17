# RESUME — 最權威進度／下一步

> **這份是進度的唯一權威**。與其他檔案衝突時以本頁為準。
> 每個 session 結束前必須更新。

**最後更新**：2026-09-08 ｜ 第一次實際連上 HA，記錄連線方式與現況（畫面實測，見下方）

> ⚠️ 下方「下一步」多數仍是從 `TODO.md` `[HA]` 區塊與 llm-wiki 反推整理，**未向使用者逐項確認現況**（第 1 項的連線層面已於本次確認，VM 類型/整合現況等仍未確認）。
> 下次接手時先確認這些項目是否仍然有效。

---

## 現在的狀態

專案骨架已建立。**第一次實際連上 HA**（本次 session）：

- 確認可從 `http://192.168.14.99:8123` 連線，使用者本機 Chrome（透過 Claude in Chrome）已有既有登入 session
- HA Core 版本 2026.9.1，共 4 項待更新（已知 2 項：Core、eWeLink Smart Home 1.4.6）
- `/config/dashboard` 非標準路由，實際導向「設定」總覽頁；標準儀表板管理路徑是 `/config/lovelace/dashboards`，**尚未實際點進去看**
- 確認操作介面要用 Claude in Chrome（使用者可見），沙盒 Browser pane 使用者端看不到，不適用

細節與截圖判讀過程見 `runtime/PROCESS_LOG.md` 2026-09-08 第二筆紀錄、`agent/PROJECT.md` 「已驗證資訊」段落。

`home-devices` 專案已於本次 session 前由使用者手動從 `home-life` 領域移入同一個 `home-assistant` 領域（詳見 `../home-devices/`），兩者現在同層並列。

## 下一步（依優先序）

### 1. 進「儀表板」頁看實際內容　`S`

使用者要求先記錄現況，還沒點進「儀表板」設定項目。這是承接本次連線後最直接的下一步——確認儀表板管理頁（`/config/lovelace/dashboards`）長什麼樣、有哪些既有 dashboard。

### 2. 跟使用者核對主機 VM 類型　`S`

`agent/PROJECT.md` 記的 VM 資訊（VirtualBox vs Windows VM 用詞不一致）本次連線測試**沒有核對到**（只確認了網路連線層面，沒查 VM 層）。待辦清單其餘項目也都來自舊記錄／文件整理，未做過現場核對。

### 3. 智慧插座本地化查證　`M`

Sonoff S31TPB (US) ×4 是否可刷 Tasmota/ESPHome、刷機是否失保、有無免刷機的官方/HACS 本地整合方案——目前全部未查證。
→ 對應 `TODO.md` `[HA]` 區塊。

### 4. 洗衣機／掃地機器人整合評估　`M`

Electrolux 洗衣機、Ecovacs N9+ 是否支援本地控制或只能走雲端、有無公開 API 或 HACS 整合，均待查證。掃地機器人尚未在 `TODO.md` 開對應項目。

### 5. Dashboard 版面調整　`S`~`M`

插座卡片、紅外線遙控器按鈕版面使用者都不滿意，但具體想要的呈現方式還沒討論過。下次動手前先跟使用者釐清方向，而不是直接猜。

## 未提交的變更

本次骨架建立當時的 commit 已完成（`taxonomy:` + `home-assistant-maintain:` 兩筆）。**本次連線記錄的更新（本檔／`agent/PROJECT.md`／`agent/AGENT.md`／`runtime/PROCESS_LOG.md`）尚未 commit**。
