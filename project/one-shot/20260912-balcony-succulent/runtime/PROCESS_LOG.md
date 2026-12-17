# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-08-29 · session `claudecode-7b` · 由單一 md 轉為資料夾骨架

**使用者要求**：`project/` 三個 bucket 一律改為目錄形式，既有單一 md 專案全部轉換（含已結案的 onetime）。

**做了什麼**

1. `project/longterm/balcony-succulent.md` → `agent/PROJECT.md`，**內容未改動，僅搬移**。
2. 補上 INDEX / requirements-raw / AGENT / RESUME / PROCESS_LOG 五檔。
3. 同步更新 root `TAXONOMY.md` 與 `TAXONOMY.rules.json`（新增 R7：project 項目必須是目錄且具六檔骨架）。

**沒有做的事**

- `agent/PROJECT.md` 的內容**未對現實校對**，只是搬移。
- 轉換前的逐 session 歷史不存在（原本就沒記），本檔自本次起累積。
- `requirements-raw.md` 無原話可回填，標記為無原始記錄。

---

## 2026-09-11 · session `claudecode-b7` · 使用者提出擺設/擴充問題

> **2026-09-13 已搬移**：本條完整內容（擺設/擴充問題、7 張現況照片存檔、方位命名、擺設兩難）已原樣複製到 `project/repeatable/home-life/balcony-plants/runtime/PROCESS_LOG.md`，本檔不重複保留全文——那些內容屬於「陽台植物擺設」範疇，跟本專案「自動澆水系統建設」的一次性性質不符，已拆分過去。

---

## 2026-09-12 · session `claudecode-a3` · 移為 one-shot ＋ 新建 balcony-water-system

**使用者要求**（原話見 `requirements-raw.md`）：先要求建一個記錄魚缸換水和陽台儲水排水系統的專案；經 AskUserQuestion 詢問「陽台儲水排水系統跟現有多肉澆水是否同一套水路」，使用者未走該問答流程，直接說明：「多肉澆水還沒實現，只是個計劃。要實現的話會跟儲水排水整合在一起。先以儲水排水為主。把多肉澆水的建設改去一次性的專案」。

**做了什麼**

1. 用 `git mv` 把本資料夾（含 `runtime/photos/`）從 `project/repeatable/home-life/balcony-succulent/` 移到 `project/one-shot/20260912-balcony-succulent/`，歷史以 rename 方式保留。
2. 更新 `INDEX.md`／`RESUME.md`：框架由「長期專案」改為「一次性專案」，新增與 `balcony-water-system`（新建的儲水排水 repeatable 專案）、`fishtank/` 的關係說明。
3. 新建 `project/repeatable/home-life/balcony-water-system/`（見該專案 PROCESS_LOG），承接「陽台儲水排水系統」這個新主題。

**關鍵判斷**

| 主題 | 結論 | 依據 |
|---|---|---|
| bucket 歸屬 | repeatable → one-shot | 使用者明說「還沒實現，只是個計劃」——是做完就結束的建設工程，不是持續維運項目，符合 TAXONOMY one-shot 定義 |
| 日期前綴 | 用 `20260912`（移動當天），不是原始 2026-07-18 記錄日 | TAXONOMY 對 one-shot 的日期前綴定義是「建立日期」；本次是本專案首次進入 one-shot bucket 的時間點 |
| 內容改寫範圍 | 只在 INDEX/RESUME 加關係說明與暫緩註記，**不改寫 PROJECT.md 既有方案內容** | 既有分層接力集水設計是已確認的技術決策，未被使用者推翻；只是排水終端要等新專案定案，屬「下一步待辦」層級的變化，不是方案本身作廢 |

**沒有做的事**：未逕自更動 §五方案的具體設計（例如收集桶容量），因為使用者只說「先以儲水排水為主」，沒有說方案要改，避免超出授權範圍臆測技術內容。

---

## 2026-09-12（第 2 次）· session `claudecode-a3` · 確認與 balcony-water-system 為同一組設備

**背景**：使用者在 `balcony-water-system` 專案下提供 9 張照片，逐段確認從廁所取水點到陽台水盆/20L水桶的完整水路，證實本檔 §二「既有設備」記載的 20L 水桶、水盆等，跟 balcony-water-system 記錄的是**同一組實體設備**，不是待確認的猜測。

**做了什麼**：`agent/PROJECT.md` §二加註，指向 balcony-water-system 作為設備規格的權威來源，原始記錄內容不改寫（避免遺失原始脈絡），僅加註衝突時的優先順序。

**沒有做的事**：沒有把 balcony-water-system 的完整水路內容複製過來——本專案只管多肉的澆水方法與方案，設備規格一律去 balcony-water-system 查。

---

## 2026-09-13 · session `claudecode-a3` · 拆分出 balcony-plants 專案

**使用者要求**：問「陽台植物要一併存進來本專案，還是另開一個」，比較選項後選擇「另開新 repeatable 專案」（因為之後會陸續間斷上傳陽台照片，是沒有結束日的長期記錄，跟本專案 one-shot 性質不符）。

**做了什麼**

1. 建立 `project/repeatable/home-life/balcony-plants/`，把本專案的「空間現況」「方位命名」「擺設兩難」「7 張現況照片」搬過去（見該專案 PROCESS_LOG 同日條目）。
2. 本檔 `agent/PROJECT.md` §一空間現況縮減為施工方案需要的結構摘要，加註指向 balcony-plants 作為完整現況的權威來源。
3. `requirements-raw.md`、`runtime/RESUME.md`、本檔（PROCESS_LOG）對應段落改為指向 balcony-plants 的簡短說明，不重複保留全文。

**關鍵判斷**：本專案定位收斂回「自動澆水系統怎麼蓋」，不再混雜「陽台現在長怎樣」。兩者混在一起是上次（2026-09-12）從 repeatable 轉 one-shot 時一併搬過來的殘留，這次是把誤放的部分挪正，不是新的架構決定。

**沒有做的事**：沒有更動 §五既定的分層接力集水設計本身——這次只是把「現況描述」搬家，方案內容不受影響。
