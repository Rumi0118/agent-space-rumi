# Home Devices — INDEX

> **長期專案**：家用實體裝置統一清單——SikuliX 遊戲自動化與 Home Assistant 共用的裝置事實來源。
> 骨架建立 2026-08-29（由單一 md `project/repeatable/home-life/home-devices.md` 轉為資料夾）｜ 狀態 active

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 專案規格 / 基準資料 | 要回答或動手前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「現在做到哪、接下來做什麼」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個決定是哪次做的 |

## 讀取順序

```
新 session 開場   → agent/AGENT.md → runtime/RESUME.md
要動手改東西     → agent/PROJECT.md
收尾             → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 注意

`agent/PROJECT.md` 的內容是 2026-08-29 轉檔時**原封搬移**，未逐項對現實校對。
引用具體數字、路徑、版本前先確認。
