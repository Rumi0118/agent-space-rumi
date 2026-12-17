# Balcony Plants — INDEX

> **長期專案**：前陽台植物本身——擺設、方位、生長狀況，靠使用者陸續、間斷上傳照片累積記錄。
> 建立 2026-09-13，由 `project/one-shot/20260912-balcony-succulent/` 拆分出「植物擺設/照片」這部分內容（原始歷史見 `runtime/PROCESS_LOG.md` 2026-09-11 條目）｜ 狀態 active

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線＋照片收件流程 | 每個新 session 的第一份；收到新照片時先讀 |
| `agent/PROJECT.md` | 空間現況、方位命名、盆栽配置基準資料 | 回答任何擺設/植物問題前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「現在做到哪、接下來做什麼」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個判斷是哪次做的 |
| `runtime/photos/` | 現況照片累積（含 `README.md` 索引） | 查某次擺設的實際樣子 |

## 讀取順序

```
新 session 開場         → agent/AGENT.md → runtime/RESUME.md
收到使用者新上傳的照片   → agent/AGENT.md §照片收件流程
回答擺設/植物問題       → agent/PROJECT.md
收尾                    → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 真相優先序

```
使用者當下的口頭回報／新照片   ← 最高
  > agent/PROJECT.md
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 與其他專案的關係

- **`project/one-shot/20260912-balcony-succulent/`**：自動澆水系統的**建設計畫**（一次性，蓋完就結束）。該專案的分層集水設計需要知道陽台的空間結構（懸吊層/層架層/磁磚窗台層），這部分結構性描述的權威來源是本專案 `agent/PROJECT.md` §一，該專案只保留與施工直接相關的量測待辦（例如層架垂直淨空），不重複維護空間現況本身。
- **`project/repeatable/home-life/balcony-water-system/`**：陽台儲水排水系統（水路基礎設施）。本專案 §一提到的排水風險（滴水到樓下鄰居）與該專案的排水終端設計互相呼應，但設備規格以該專案為準，本專案只管植物與擺設本身。

## 本專案不管的事

自動澆水系統怎麼蓋（管路、集水槽設計、施工步驟）→ `balcony-succulent`（one-shot）。
水路設備規格（濾心、閥門、幫浦）→ `balcony-water-system`。
一般園藝/多肉照顧通識 → 不進本專案，那是通用知識不是這個陽台的特定記錄。
