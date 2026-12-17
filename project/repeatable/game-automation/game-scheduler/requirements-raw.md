# 原始需求（verbatim）

> 逐字保留使用者原話，不改寫、不摘要。新需求 append 在最下面。

---

## 2026-08-28 · 建案

```
建立一個 long term 的 project
叫做 Game scheduler 是協助我修改維護遊戲點擊的
你先把你知道的資訊跟我校對有沒有問題
先讀 WIKI
```

---

## 2026-08-28 · 結構指定（附圖）

```
專案是個資料夾
我預期的結構會是這樣
```

附圖內容（使用者提供的骨架，參考 `vpn-plus-server-upgrade-test` program 的成熟骨架，先建精簡版）：

```
02-project/programs/srm-1.3-update/
├── INDEX.md               導覽索引
├── requirements-raw.md    你的原始需求 (verbatim)
├── agent/
│   ├── AGENT.md           新 session 進入點
│   └── PROJECT.md         專案規格 + 關聯資產
└── runtime/
    ├── RESUME.md          最權威進度/下一步
    └── PROCESS_LOG.md     逐 session 紀錄
```

> 註：`vpn-plus-server-upgrade-test` 與 `02-project/programs/` 不在這台家用機上（已 find 過 C:\ClaudeCode、D:\、R:\ 均無），
> 因此本專案的骨架是**依上圖字面重建**，不是複製自該 program。若之後拿得到原骨架，應回頭比對缺漏的檔案。

---

## 決策紀錄（來自互動選項，非 verbatim 原話）

- 專案落點：**完整專案頁**（不是入口看板、不是沿用既有檔）
- 修正範圍：**只建專案不修** —— 7 處文件不一致列為待辦，本輪不動 SKILL
- 2.43 GB 孤兒 log：**直接刪除**

---

## 2026-08-29 · semaphore 三原則

```
需要調查一下為什麼晚上九點過後會連續跑兩次 NIKKE
應該跑一次就夠了
```

```
這個處理太複雜了
我要的很單純
下面兩件是就獨立事件，一直被混在一起所以變複雜了
1.
就是Nikke / gf2 每天早上 reset 過後跑一次
晚上再跑一次，現在是九點，之後可能改成六點，幫我保留彈性
2.
遊戲跑起來 ankulua / nikke /gf2 / pokecard 都會占用螢幕
都需要獨佔
有人跑起來就佔semaphore 其他人就等
```

```
我們先單純處理 semaphore 就好
只要做到下面幾件事
1.跑起來就佔用
2.跑起來發現被佔用就視窗開著排隊
3.同一個專案只會跑起來一個
```

```
補充
2不要另外寫排隊邏輯 semaphore wait 就是在排隊了
```

```
也就是說
1 是semaphore lock
2 是 semaphore wait
我不知道為什麼agent 一直在創立新的判斷邏輯
```

```
Ankulua 用 Hidden，他頻率太高會干擾使用
這件事情也記起來備註，不然每次都問
```

```
這部分內容新增到 Game scheduler 專案
```

```
你沒有聽懂
我說的是存到 project/longterm/game-scheduler/
```

> 註：本輪需求拆成兩件獨立的事——**件 1 排程規則（早晚各一次、晚上時間可調）本輪不做**，
> 只做**件 2 semaphore 獨佔**。件 1 保留在 RESUME 待辦。

## 2026-11-25

```
先幫我建立一個 Game scheduler 的 SPEC 檔案
把功能規格寫進去
然後建一個 item
內容是把兩個封存整合成一個項目，要照 SPEC 要求處理
```

```
SPEC.md 要寫的是整個 Game scheduler 的 SPEC 喔
不要只寫了封存這裡的
```

```
記得 SPEC.md 也要經過 /simply-check 檢查
```

## 2026-11-25（同日，Dropbox 容量調查）

```
dropbox實際sync目錄是NAS上的目錄，不是D槽
```

```
兩套封存是不是各有目的
你先查清楚再來跟我確認
```

## 2026-11-25（SPEC 範圍裁示，AskUserQuestion 選項）

```
SPEC 只留使用者原話規則
```

## 2026-11-25（SPEC 功能規格補回）

```
這和你一開始要的「整個 Game scheduler 的功能規格」有落差。tick 流程、tray 選單、壓縮、同步封存的功能清單這些現況，都不在 SPEC 裡了

整理一下狀況並參考 simply-check 要求
你再確認一下哪些需要加到 SPEC
有需要裁決的拆項目一項一項 ASK 口語化問我
```

AskUserQuestion 放回方式：「逐塊問你，通過才放（推薦）」。
逐塊裁示（8 塊源碼功能，均答「收」；第 5 塊答「收，註明整併中」）：
1 每輪流程　2 觸發哪些遊戲　3 晚間重置　4 托盤選單　5 同步封存（註明整併中）　6 季末壓縮　7 停止腳本　8 殘留鎖清理

## 2026-11-25（AskUserQuestion 裁示）

```
B10 整併：照建議（托盤程式的 SyncArchive 當唯一封存者，R: 那支鏡像清理腳本只留清舊檔那一步，另一個拉取排程停掉。選項說明：先列要改的清單給使用者看，點頭才動程式與排程）
Photos 5.29 GB：你用 /initiative 確認一下你的建議
11:49–11:50 鎖消失懸案（Q6）：不查了，結案
```

## 2026-11-25（整理 item 的 AskUserQuestion 裁示）

```
B10 動手：先給我看清單
CHANGELOG 亂碼：能還原就還原
三份過期說明文件：現在先改
E3／E6：現在就查
```

## 2026-11-26 game-log-review 後的裁示
- 問：game-scheduler 沒有「改善效率」item，要建一個嗎？
- 使用者原話：「記錄下來 game-scheduler 不需要改善效率，記錄在game-scheduler」
