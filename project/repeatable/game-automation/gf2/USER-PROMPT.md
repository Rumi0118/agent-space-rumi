# USER-PROMPT

（append-only；以下依時間順序累積使用者原文，不修改、不刪減既有內容）

---

2026-08-28 — 專案建立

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

2026-09-07 — 今日 log 異常回報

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

2026-09-17 — 查這幾天的 log，記錄 fail 待辦

> 檢查一下gf2這幾天的log把fail的部分記錄起來，存在C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\gf2的待辦事項，分成條列的條目

---

2026-09-17 — 儲存樣式統一

> 把
> C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\gf2
> 依照下面這個做為範例修改資料儲存樣式
> \\192.168.14.14\download\claude-skills\02-project\repeatable\asset-maintain\project-running-maintain

（Claude 詢問套用範圍後，使用者回覆）

> Nikke 和 pokecard 現在也同步在其他 session 處理一樣的事情
> 你們三個統一下做法

---

2026-09-18 — Week free 一直沒成功

> 檢查一下這幾天跑的˙LOG
> 有一個 week free buy 今天禮拜五了都還沒有成功
> 應該禮拜一就可以成功的

---

2026-10-09 — 每周派遣次數收取失敗：開始設計修法

> /project-run 開始設計修法，先過 checklist

---

2026-10-15 — 派遣點擊後多存一幀＋Bahamut 路徑修

> 3 點擊後多存可以
> Bahamas 路徑幫他修
> 用 /project-run 處理

---

2026-10-15 — 再選一個有把握的項目處理

> /project-run 再選一個有把握的項目處理

---

2026-10-15 — 再選一個有把握的項目處理（再一次）

> /project-run 再選一個有把握的項目處理

---

2026-10-16 — 「25」領取失敗回報

> 25」領取 今天看是失敗的
> 前幾天的有領去

---

2026-10-16 — 先做第一個，加診斷存幀

> 先做第一個，加診斷存幀

---

2026-10-16 — 診斷存幀後晚上輪，25 領取仍失敗（附主畫面截圖）

> 派遣次數領取剛剛跑完還是失敗

---

2026-10-17 — 把有問題的派遣片段改寫成 state flow

> 把有問題的片段改寫成 state flow的方式
> 走 /project-run

---

2026-10-18 — 新 state flow 第一輪後回報

> 本周領取次數還是領取失敗

2026-10-18 — 要求用 sikulix-maintain-method 的單函式方法處理本週領取次數

> C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\sikulix-maintain-method
> 有一個只跑一個函式的方法
> 蒐集並處理好每周收取次數的問題

---

2026-10-18 — 遇到 Nikke 佔鎖時

> 你跟 NIKKE 那個 session 自己講老輪流處理好
> 不要像現在這樣停下來

---

2026-10-18 — 預設處理模式與輪流處理

> 預設模式已寫入：sop-default-fix-flow.md，
>
> 另一個 nikke session有修改了預設處理模式，你這邊記得跟進方法，另外等nikke處理好接著你處理GF2的每週領取次數的問題

---

2026-10-18 — 問派遣領取是否已是 state flow 時

> 領取的部分已經改好是 state flow 的模式了嗎

---

2026-10-18 — 回答「只有形式上的 state flow」之後

> 要改
> 現在改


## 2026-11-22 偵察腳本 import 規則歸屬（game-fix simply-check 逐條詢問）

> 剛剛好幾個說記在遊戲專案，不只是記在NIKKE。像這個是 pokecard，然後前一個大廳的是 nikke 的，然後有的是 GF2 的，還有一些可能是 GF 的

（對應規則：偵察腳本不要 `import Nikke`/`import GF2` 借用函式，會把整套生產流程跑一遍；Nikke 與 GF2 兩邊適用，已從 game-fix 刪除。）
