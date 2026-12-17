# requirements-raw — 使用者原始需求（verbatim）

> 逐字保留，不改寫、不摘要。新需求往下 append，標日期。

---

## 2026-08-28 — 專案建立

> 建立一個 long term 的 project
> 叫做 GF2 是協助我修改維護遊戲點擊的
> 你先把你知道的資訊跟我校對有沒有問題
> 先讀 WIKI

（Claude 完成 wiki + 源碼 + log + 行程校對，提出 8 項落差與 5 個待定問題後）

> 只管 GF2.py 腳本本身
> game-scheduler有他自己的專案
> 專案是個資料夾
> 我預期的結構會是這樣

附圖指定結構（參考 `vpn-plus-server-upgrade-test` program 的成熟骨架，先建精簡版）：

```
02-project/programs/srm-1.3-update/
├── INDEX.md                    導覽索引
├── requirements-raw.md         你的原始需求 (verbatim)
├── agent/
│   ├── AGENT.md                新 session 進入點
│   └── PROJECT.md              專案規格 + 關聯資產
└── runtime/
    ├── RESUME.md               最權威進度/下一步
    └── PROCESS_LOG.md          逐 session 紀錄
```

**Claude 的落點決策**：這台機器沒有 `02-project/programs/`（那是另一台的結構）。依 `TAXONOMY.md`，長期專案落在 `workflow-backup/project/longterm/`，因此實建於 `project/longterm/gf2/`，內部結構完全照上圖。

---

## 2026-09-07 — 今日 log 異常回報

> 今天運作
> 08:17:41_LimitEvent_No reward
> 08:17:19_[pic_click][wait][08:17:19] Failed: 1753840012312.png
> 08:16:57_[pic_click][wait][08:16:57] Failed: 1753839932534.png
> 08:16:46_EnterPage_WhileForceBreak
> 08:12:20_LimitEvent_Start
> 08:12:20_Guild_Guild end
> 08:12:20_Guild_Complete guild daily mission
> 08:11:43_[pic_click][wait][08:11:43] Failed: 1753838602480.png
> 08:11:21_[pic_click][wait][08:11:21] Failed: 1753838567117.png
> 08:10:55_Guild_Get guild reward
> 08:10:44_[pic_click][wait][08:10:44] Failed: 1753838479564.png
> 08:10:12_Guild_Start
>
> 還有一些找不到圖的部分
> 需要檢查這個部分會不會影響到運作
> 先把這個待辦事項加到專案裡面

---

## 2026-09-17 — 查這幾天的 log，記錄 fail 待辦

> 檢查一下gf2這幾天的log把fail的部分記錄起來，存在C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\gf2的待辦事項，分成條列的條目
