# Web Station 總綱 — INDEX

> **持續專案**：NAS `\\192.168.14.14\web`（DSM Web Station 共用資料夾）上各網頁服務的總綱。
> 建立 2026-10-28｜狀態 active

領域 `web-station` 底下的 topic（各自是獨立的六檔專案）：

| topic | 一句話 | 狀態 |
|---|---|---|
| [`../comic/`](../comic/INDEX.md) | 漫畫收藏整理＋Web 閱讀器（預計放 NAS） | 規劃中，閱讀器未寫 |
| [`../todo-page/`](../todo-page/INDEX.md) | NAS 上的待辦頁（Dashboard：待辦＋通勤天氣） | 已部署，現況見該專案 |
| [`../commute-weather/`](../commute-weather/INDEX.md) | 通勤降雨機率：桌面 WPF 工具（使用中）＋ todo 頁天氣分頁（線上壞） | 持續；原為 one-shot，2026-10-28 搬入 |
| [`../free-game/`](../free-game/INDEX.md) | 免費遊戲情報看板（本機 PowerShell 產 HTML） | active，目前在本機、不在 NAS |

## 這個資料夾怎麼讀

| 檔案 | 放什麼 |
|---|---|
| `requirements-raw.md` | 使用者原話 |
| `agent/AGENT.md` | 新 session 進入點＋紅線 |
| `agent/PROJECT.md` | NAS web 地圖、port 分配、共通設計 |
| `runtime/RESUME.md` | 總綱進度、各子專案狀態 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄 |

## 真相優先序

使用者說法 > 實測的 live NAS 狀態 > `agent/PROJECT.md` > `runtime/PROCESS_LOG.md`。
文件與實測衝突時以實測為準，並回頭修文件。
