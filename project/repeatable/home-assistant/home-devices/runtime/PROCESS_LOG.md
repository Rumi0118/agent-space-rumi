# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-08-29 · session `claudecode-7b` · 由單一 md 轉為資料夾骨架

**使用者要求**：`project/` 三個 bucket 一律改為目錄形式，既有單一 md 專案全部轉換（含已結案的 onetime）。

**做了什麼**

1. `project/longterm/home-devices.md` → `agent/PROJECT.md`，**內容未改動，僅搬移**。
2. 補上 INDEX / requirements-raw / AGENT / RESUME / PROCESS_LOG 五檔。
3. 同步更新 root `TAXONOMY.md` 與 `TAXONOMY.rules.json`（新增 R7：project 項目必須是目錄且具六檔骨架）。

**沒有做的事**

- `agent/PROJECT.md` 的內容**未對現實校對**，只是搬移。
- 轉換前的逐 session 歷史不存在（原本就沒記），本檔自本次起累積。
- `requirements-raw.md` 無原話可回填，標記為無原始記錄。

---

## 2026-09-12 · session `claudecode-45` · 掃地機器人換機

**使用者回報**：原本掃地機器人（Ecovacs Deebot N9+）已壞，新購 Roborock Qrevo C（momo，$11,999，原價$33,999），附商品頁截圖。

**做了什麼**

1. `requirements-raw.md` append 使用者原話。
2. `agent/PROJECT.md` 掃地機器人一節：型號從 Ecovacs Deebot N9+ 改為 Roborock Qrevo C，註記舊機已淘汰、新機購入來源與價格。
3. `runtime/RESUME.md` 更新最後更新時間、待辦註記、未提交變更清單。

**沒有做的事**

- 新機是否整合進 Home Assistant 尚未評估，維持「待評估」狀態，未開新 TODO 項目。
- 尚未 commit（本 repo 共用 git index，只在真正要收尾時才 add 這幾個檔案）。

---

## 2026-09-28 · session `claudecode-45` · 新增客廳冷氣裝置

**使用者回報**：客廳冷氣是日立的（先報品牌，型號後補）→ 附室外機銘牌照片（RAC-50QD/RAS-50QD、R410A、103年製）→ 提出想自己加冷媒，並補充遙控器型號 RE10T1。

**做了什麼**

1. `requirements-raw.md` append 三段使用者原話（品牌預告、銘牌照片、加冷媒需求+遙控器型號）。
2. `agent/PROJECT.md` 新增「客廳冷氣（日立 RAC-50QD／RAS-50QD）」一節，規格取自銘牌照片逐字轉錄。
3. `runtime/RESUME.md` 新增待辦項「5. 客廳冷氣 DIY 加冷媒」，更新最後更新時間、未提交變更清單。
4. 對話中針對「自己加冷媒」給出安全與可行性方面的初步建議（見對話紀錄，非本專案文件範圍）。

**沒有做的事**

- 未確認冷氣是否確實缺冷媒／有洩漏（使用者只說「想加」，未提供症狀如不冷、結冰、異音等）。
- 未查證台灣對於一般消費者自行充填R410A冷媒是否有法規/證照限制。
- 尚未 commit。

---

## 2026-10-13 · session `claudecode-45` · 新增 MacBook Pro 與桌面螢幕

**使用者回報**：新增 2019 MacBook Pro（i9／32GB／500GB）；桌面螢幕為 AOC E2770S 與 ROG Strix XG27UCSR。

**做了什麼**

1. `requirements-raw.md` append 原話。
2. `agent/PROJECT.md` 新增「MacBook Pro 2019」「桌面螢幕」兩節，只記使用者提供的資訊，未查證規格。

**沒有做的事**

- 未問 MacBook 尺寸/用途、螢幕接哪台主機。
- 未更新 `runtime/RESUME.md`；尚未 commit。

**同日續**：使用者同意登記電視、音響、路由器。`agent/PROJECT.md` 新增三節（電視含 HBO Max 卡頓排查現況、音響、路由器／家用網路）；`audio-system` 專案的「待補充」註記與 RESUME 第 3 項同步改為已完成。路由器型號我先誤判為 Google Nest Wifi（把 Synology DS router app 截圖認成 Google Home），使用者更正為 Synology RT2600ac 並說明截圖來自 DS router app，已全部改寫，無遺留疑問。

---

## 2026-12-08 · session「客廳 HDMI 接線配置」· HDMI 相關裝置

- 使用者提供客廳 HDMI 概況；`agent/PROJECT.md` 新增切換器（4進2出）、長線、MOD 機上盒，電視與螢幕兩節補充。
- 接法另記在 `../hdmi-wiring`。
- 同日續：新增遊戲用筆電、Mac mini；補 PS5 位置與接法、MacBook Pro 待接。
- 同日續：遊戲筆電型號 ASUS UX303；MacBook Pro 放桌面。
- 同日續：使用者貼切換器（优联 4x2 矩陣）商品圖 5 張，規格記入 home-devices，圖存 home-devices/assets/hdmi-matrix/。
- 同日續：切換器再 4 張圖（EDID、切換方式、介面、產品資訊 unnlink 1474）；更正線長宣稱為 4K30 ≤15m／4K60 ≤5m。
- 同日續：兩條長線各約 8～10 米（記憶值）。
- 同日續：使用者回覆必要資訊（MBP＝2019 款、PS5 接 ROG HDMI、4K 需求、聲音分流、黑畫面 3 秒～1 分鐘、AOC 接家用機桌機）。
- 同日續：桌面喇叭接 ROG 3.5mm；另有光纖解 5.1 裝置。
- 同日續：解碼裝置確認為 5.1CH Digital Audio Converter。
