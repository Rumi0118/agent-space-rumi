---
name: project-home-assistant-maintain
description: "Home Assistant (HAOS) 主機維運與面板/整合客製化——VM 現況、dashboard 痛點、裝置整合評估與執行；裝置規格另見 project-home-devices"
metadata:
  type: project
---

## 用途

維運與客製化家中 Home Assistant 實例**本身**——VM 運行狀態、dashboard 版面調整、裝置整合（本地化 vs 雲端）的評估與執行。

跟同領域的 `home-devices` 分工：本專案管「HA 系統的運作與客製化」；`home-devices` 管「家用實體裝置規格的單一真相來源」。具體裝置型號/規格一律連結 `[[project-home-devices]]`，不在本專案重複記錄。

## 主機現況

> 來源：llm-wiki `Home Infrastructure` 頁（2026-08-26 更新），未於本次骨架建立時重新查證。

- 架設方式：家用機桌機上 **VirtualBox VM** 跑官方 HAOS（Home Assistant OS）
- VM UUID：`a7508f1d-f989-4742-8d15-dcbcfdbc7975`
- **唯一主機，無備援**——桌機或 VirtualBox 一關，HA 整個停掉，不可隨意關機
- 操作偏好：使用者自己開瀏覽器登入 HA（Claude 不碰密碼欄位），登入後 Claude 協助導覽/點選調整，不是純文字引導

> 註：`home-devices/agent/PROJECT.md` 對同一台 VM 的描述寫的是「Windows VM」，與 wiki 的「VirtualBox VM」用詞不一致，兩邊都未標明查證日期。**這項落差 2026-09-08 仍未核對**（見下方「已驗證資訊」是連線層面的確認，不含 VM 類型）。

## 已驗證資訊（2026-09-08，截圖實測）

- HA 可從 `http://192.168.14.99:8123` 正常連線
- **HA Core 版本**：2026.9.1；畫面顯示共 4 項待更新，已知其中 2 項：`Home Assistant Core`→2026.9.1、`eWeLink Smart Home`→1.4.6（另 2 項未記錄）
- **連線方式**：使用者本機的 Chrome（透過 Claude in Chrome extension，`isLocal:true`）對 HA 有既有的持久化登入 session，不需要每次重新輸入帳密——但仍不代表帳密可由 Claude 代填，登入動作本身仍是使用者主導
- **`/config/dashboard` 不是標準 HA 路由**——實際會停在「設定」總覽頁，不是儀表板編輯/清單頁。標準的儀表板管理路徑是 `/config/lovelace/dashboards`
- **操作介面選擇**：沙盒 Browser pane（`Claude_Browser`）雖然能載入頁面，但**使用者端看不到**，不適合這類需要使用者親自操作/確認畫面的任務；改用 Claude in Chrome（使用者本機真實瀏覽器）才是使用者可見的介面

## 目前痛點／待辦

> 來源：`workflow-backup/TODO.md` `[HA]` 區塊 + llm-wiki `Home Infrastructure` 頁，本次骨架建立時整理，**尚未跟使用者逐項核對現況**。

1. **智慧插座卡片版面配置不理想**——Sonoff S31TPB (US) ×4，面板呈現/排列待調整
2. **智慧插座走雲端非本地整合**——目前透過易微聯（eWeLink）雲端服務控制，非 HA 內網本地整合，有延遲/依賴外部服務疑慮。待查證：這批 S31TPB (US) 實際韌體版本是否可刷 Tasmota/ESPHome、刷機是否失保、有無官方或 HACS 現成整合可不刷機走本地控制
3. **洗衣機（Electrolux UltimateCare 700 Wash&Dry）整合評估**——是否支援本地控制或只能走雲端、官方 App／公開 API／HACS 整合，均待查證
4. **掃地機器人（Ecovacs Deebot N9+）整合評估**——同洗衣機，待查證；`TODO.md` 目前未開對應項目
5. **萬用紅外線遙控器按鈕版面待調整**——已整合進 HA 面板，但按鈕版面配置使用者不滿意；型號尚未記錄

## 待補充

- Dashboard 客製化的具體方向——使用者「不熟悉客製化」，尚未展開討論要往哪個方向調整
- 上述 1–5 項的查證結果，目前全部停留在「待查證」
- 主機現況（VirtualBox vs Windows VM 用詞）尚未核對

## 關聯

- `[[project-home-devices]]`（`../../home-devices/`）——裝置規格單一真相來源
- llm-wiki `Home Infrastructure` 頁——VM UUID、主機規格、常駐服務禁止令
- `workflow-backup/TODO.md` `[HA]` 區塊——待辦項目原文
