# Balcony Succulent — INDEX

> **一次性專案**：前陽台多肉澆水系統建設——分層接力集水設計已定案，施工尚未開始。
> 骨架建立 2026-08-29（由單一 md `project/repeatable/home-life/balcony-succulent.md` 轉為資料夾）
> **2026-09-12 由 `project/repeatable/home-life/balcony-succulent/` 移到本 one-shot 位置**——使用者澄清此為「還沒實現、只是個計劃」的建設工程，屬做完就結束的一次性專案，不是持續維運的長期專案。狀態：施工未開始，**且已改為以 `project/repeatable/home-life/balcony-water-system/`（陽台儲水排水系統）為前提**，見下方「與其他專案的關係」。

## 與其他專案的關係（2026-09-12 新增，2026-09-13 更新）

- **`project/repeatable/home-life/balcony-water-system/`（陽台儲水排水系統，新建）**：使用者裁示「多肉澆水要實現的話會跟儲水排水整合在一起，先以儲水排水為主」。本專案§五「分層接力集水系統」定案的收集桶／排水路徑，之後應以該專案定案的儲水排水基礎設施為準，**施工前先讀該專案 `agent/PROJECT.md` 確認排水路徑與容量前提是否有變化**，不要逕行沿用本檔舊方案。
- **`project/repeatable/home-life/balcony-plants/`（陽台植物本身，2026-09-13 新建）**：本專案原本記載的「空間現況」「方位命名」「擺設照片」已拆分過去（那部分是持續累積、沒有結束日的記錄，跟本專案「建設完就結束」的 one-shot 性質不符）。**要查陽台目前長怎樣、擺設現況、實測數字，去該專案，不要看本檔的舊記錄。** 本專案只保留與施工方案直接相關的空間結構摘要。
- **`project/repeatable/home-life/fishtank/`**：本專案 §二既有設備記載「水源：室內魚缸換水」——與魚缸換水路徑有實體關聯，兩專案基準資料若出現矛盾，以各自最新使用者回報為準，不要互相覆寫。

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
