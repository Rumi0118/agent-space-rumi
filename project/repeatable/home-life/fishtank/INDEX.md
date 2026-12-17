# Fishtank — INDEX

> **長期專案**：三缸共用一個沉水過濾槽（sump）的水族系統——生物飼養、水路維護、繁殖處置。
> 建立 2026-08-28（由單一檔 `project/repeatable/home-life/fishtank.md` 轉為資料夾）｜ 狀態 active

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始提問（verbatim，不改寫） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 系統基準資料：缸體、生物、流道、目前問題 | 回答任何飼養/水質/水流問題前 |
| `runtime/CURRENT_STATUS.md` | **最新現況快照**（生物、設備、現行問題、下一步、已作廢清單；2026-12-02 新增） | 想知道「現在是什麼狀態」——**先讀這份** |
| `runtime/RESUME.md` | 歷史進度（2026-08-31 ~ 10-20，含已過期項目） | 追溯當時做到哪、舊的待辦與決策脈絡 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個判斷是哪次做的 |
| `runtime/WATER_CHANGE_LOG.md` | **換水紀錄**（append-only，日期/時長/換水量/備註） | 記錄或查詢某次換水；2026-09-12 新增 |

## 資訊分類：哪種資訊放哪裡（2026-12-02 整理，防止漏記）

> 起因：使用者說過的「加溫棒設 25°C」沒進整理後的文件，導致誤判水溫。原則：**每種資訊只有一個權威存放處**，使用者一開口就當場入帳；其他檔只引用、不各存一份。

| 資訊類別 | 權威存放處 | 使用者提到時怎麼做 |
|---|---|---|
| 使用者原話 | `requirements-raw.md` | 逐字 append，不改寫 |
| 生物現況（種類、隻數、生死） | `runtime/CURRENT_STATUS.md` §1 | 當場改；未提及＝未變動 |
| 設備、設定值、環境數值（加溫棒、打氣、燈時、溫度計、馬達、濾材、水源） | `runtime/CURRENT_STATUS.md` §2「已知設備清單」 | **當場補一列**（含來源與日期） |
| 現行問題與成因評估 | `runtime/CURRENT_STATUS.md` §3 | 候選成因分開列，不合併 |
| 使用者裁示（不買什麼、優先序、每次建議要查證） | 規則類 → `agent/AGENT.md`；現行意向 → `CURRENT_STATUS.md` §4 | 領域規則寫常駐文件，不只留在 item |
| 下一步與完成判定 | `runtime/CURRENT_STATUS.md` §5 | 實施後從清單移除，歷史進 PROCESS_LOG |
| 基準資料與完整推論、查證來源 | `agent/PROJECT.md`（2026-08 基準快照，含歷史；與現況衝突以 CURRENT_STATUS 為準） | 新推論／查證結果 append 到對應 §問題 |
| 逐 session 過程、犯過的錯 | `runtime/PROCESS_LOG.md` | 收尾 append |
| 換水 | `runtime/WATER_CHANGE_LOG.md` | 每次 append |
| 舊進度、已作廢決策 | `runtime/RESUME.md`（歷史，不再更新） | 只讀不寫 |
| 證據（照片、截圖） | `runtime/evidence/<日期-主題>/`（含 MANIFEST.md） | 新增資料夾並附 MANIFEST |

**開口即入帳檢查（每次使用者回報後、回答前）：** ① 這句話含設備／設定／數值嗎？有 → 先補 §2。② 含生物變動嗎？有 → 先改 §1。③ 原話已 append 嗎？④ 然後才分析與建議（AGENT.md §1.5）。

**整理或改寫現況時：** 從 `requirements-raw.md` 回掃一遍，逐項核對沒漏掉使用者說過的設備與數值。

## 讀取順序

```
新 session 開場       → agent/AGENT.md → runtime/CURRENT_STATUS.md
回答飼養/水質問題     → agent/PROJECT.md §基準資料
動缸體/設備前         → agent/AGENT.md §紅線 → PROJECT.md §目前問題
收尾                  → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 真相優先序

```
使用者當下的口頭回報（生物死亡、新增、設備更換、水質測試）  ← 最高
  > agent/PROJECT.md §基準資料
  > runtime/PROCESS_LOG.md 的歷史判斷
```

基準資料是**快照**，不是即時狀態。使用者說變了就是變了，直接改 PROJECT.md。

## 現在的重點

**最新（2026-12-02）**：2 尺缸孔雀魚成魚與鼠魚幾乎死光，多發生在 11 月降溫後，成因未定；降流與關打氣尚未實施。**細節看 `runtime/CURRENT_STATUS.md`。**

### 〔歷史〕2026-08-30 版（已過期，僅供追溯）

1. **新魚觀察窗——唯一的硬期限，2026-09-09 前**。08-30 一次入 8 隻新魚且未檢疫，三缸共用 sump 代表病原可直通另外兩缸。
2. **螯蝦繁殖期倒數**——是否抱卵仍未確認；稚蝦方案 A／B／C 未定（C＝1 尺缸為 08-30 新增選項）。
3. **孔雀魚成長停滯已量化**——6 週族群死亡率 42%、小魚只長到 1.2cm。新入的 6 隻母魚是分辨「環境 vs 近親衰退」的天然對照組，錯過這批要等下一批。

> 實體世界要動手的事全部收在 `runtime/RESUME.md` §5（R1–R4），**不進全域 `TODO.md`**。
> ~~2尺缸溢流濾網改造~~ 已於 2026-08-30 取消——溢流孔本來就有網罩，先前記錄為誤判。

## 本專案不管的事

一般水族通識（不特定於本系統的物種習性、通用設備知識）不進本專案。
跨專案可重用的踩雷與方法論 → `llm-wiki/`。
