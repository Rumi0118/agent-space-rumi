# Balcony Water System — INDEX

> **長期專案**：陽台儲水排水系統——從廁所取水、過濾、魚缸換水、溢流排水，到陽台水盆與水桶儲水的整條水路。
> 建立 2026-09-12｜ 狀態 active（完整水路基準資料已於 2026-09-12 確立）

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 系統基準資料：儲水/排水現況、容量、路徑 | 回答任何儲水/排水問題前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「現在做到哪、接下來做什麼」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個判斷是哪次做的 |
| `runtime/photos/` | 現況照片（含 `README.md` 逐張索引） | 查水路某一段實際長怎樣 |
| `runtime/diagrams/` | **5 張水系統說明圖**（PNG＋HTML 原始檔） | 想快速看懂整套水路的運行與配置，或要對別人講解 |

## 讀取順序

```
新 session 開場       → agent/AGENT.md → runtime/RESUME.md
回答儲水/排水問題     → agent/PROJECT.md §完整水路
快速看懂整套水路     → runtime/diagrams/（5 張說明圖）
收尾                  → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 真相優先序

```
使用者當下的口頭回報（現況、設備、管路變更）  ← 最高
  > agent/PROJECT.md §基準資料
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 與其他專案的關係

- **`project/one-shot/20260912-balcony-succulent/`**：陽台多肉植物澆水建設計畫（一次性專案，施工尚未開始）。使用者裁示：多肉澆水若要實現，會跟本專案（儲水排水）整合，**本專案是水路基礎設施，多肉澆水的施工方案以本專案定案的儲水排水路線為前提**。目前該一次性專案已有「分層接力集水系統」設計草案（收集桶、排水路徑），本專案定案時應核對是否沿用或修改。
- **`project/repeatable/home-life/fishtank/`**：現有魚缸系統。魚缸滴流換水的水路、排水去向若與陽台儲水排水系統有實體關聯（例如共用排水路徑、魚缸廢水用於澆灌），需在兩專案間核對基準資料，不要在兩處各自記一份可能矛盾的版本。

## 現在的重點（2026-09-25）

完整水路已確立（廁所取水 → 過濾 → 球閥 → 滴流入魚缸 → 溢流 → 水位偵測抽水 → 冷氣排水路徑 → 陽台水盆 → 20L 水桶），並已做成 5 張說明圖，見 `runtime/diagrams/`。細節與待確認事項見 `agent/PROJECT.md`、`runtime/RESUME.md`。

## 本專案不管的事

多肉植物本身的種植/照顧知識不進本專案，那屬於 `project/one-shot/20260912-balcony-succulent/`。
跨專案可重用的踩雷與方法論 → `llm-wiki/`。
