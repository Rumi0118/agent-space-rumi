---
name: project-home-devices
description: "家用實體裝置統一清單（遊戲點擊+HA共用的裝置事實來源），含桌機規格與ASUS TS10 VivoStick"
metadata:
  type: project
---

## 用途

家用相關實體裝置的統一清單。獨立存放的原因：遊戲點擊(SikuliX/Ankulua)跟Home Assistant都會處理到同一批實體裝置，裝置規格分散寫在各自的project memory裡容易漂移——這裡當作單一真相來源，其他memory提到具體裝置時改用連結（`[[project-home-devices]]`）指過來，不重複記規格。

## 裝置清單

### ASUS TS10 VivoStick

- 狀態：閒置，尚未決定用途
- 2026-07-24 使用者提出：可以評估拿來運用（例如當作跑遊戲自動化腳本的獨立裝置，避免佔用桌機，見 `workflow-backup/TODO.md`「[遊戲點擊] 評估用VM跑腳本避免佔用桌機」項目）
- 規格/型號細節尚未記錄，待後續補充

### 家用機桌機（本機）

- CPU：Intel i5-4460 @3.2GHz，4核4緒，無超執行緒（2014年代機型）
- 記憶體：總共15.9GB
- 硬碟：C槽465GB、D槽149GB、E槽1000GB
- 虛擬化：CPU韌體VT-x已開，但Hyper-V/Virtual Machine Platform刻意關閉——為了不跟Nox模擬器衝突，見 `[[project-cowork-nox-conflict]]`（Cowork當初也是同一個原因被卡住）
- 用途：24hr常駐跑 `RebootV4.sikuli` 監測、透過Chrome Remote Desktop遠端操作另一台筆電上的遊戲畫面，詳見 `[[Game Automation System]]`（wiki 頁，原 `project-sikulix-game-automation` 專案已拆解）
- 同一台機器上還用Windows VM架設官方HAOS（Home Assistant OS），見下方「Home Assistant主機」
- 2026-07-24資源快照（單次量測，非即時狀態，之後若要判斷「現在能不能再加負載」建議重新量測而非直接引用這份）：
  - 可用記憶體剩0.8GB，Windows已啟動Memory Compression，代表當時記憶體吃緊
  - 佔記憶體最多的行程：NoxVMHandle(617MB)、多個claude session(合計約800MB)、Dropbox(291MB)、Windows Defender(284MB)、兩個java/Sikulix引擎(453MB)、兩個chrome(360MB)
  - 這次量測是為了評估「加開VM跑腳本」是否可行而做，結論記錄在 `workflow-backup/TODO.md`「[遊戲點擊] 評估用VM跑腳本避免佔用桌機」項目裡

### 客廳電視（Sony BRAVIA 50吋 Y-50S20M2）

- 型號：Sony BRAVIA 50吋 Y-50S20M2，已購入；介面 HDMI eARC / ARC（出自使用者貼的比較文件，未另行查證）
- HDMI 孔共 4 個（2026-12-08 使用者回報）；各孔接法見 `project/repeatable/home-assistant/hdmi-wiring`
- 選購脈絡與使用頻率（韓劇>YouTube>電影>Spotify>Switch/PS5）見 `project/repeatable/home-assistant/audio-system/agent/PROJECT.md`，本頁不重複
- 網路：Wi-Fi，router 上以 MAC 綁固定 IP，使用者命名 Sony-TV-1（2.4G）／Sony-TV-2（5G）；2026-10 截圖當下連 5G，連線速率 650 Mbps。MAC 開頭 `46` 疑為隨機化 MAC（推測，未確認）
- 已知問題（2026-10 回報，未解）：訂閱 HBO Max 後觀看卡頓，Netflix 正常；電視 HBO Max app 無畫質設定。已排除電視 Wi-Fi 訊號弱；待做：手機同網路播同片對照、卡頓當下確認電視連 2.4G 還是 5G

### 客廳音響（Sony HT-S40R）

- 型號：Sony HT-S40R（5.1 實體環繞聲霸），2026-09-22 使用者回報已購入；ARC，非 eARC
- 安裝、後環繞布線、電視連動狀況尚未回報，勿假設已裝好
- 詳細規格與決策脈絡見 audio-system 專案

### 路由器／家用網路

- 路由器：Synology RT2600ac（2026-10-13 使用者回報）；管理 app：Synology DS router（先前截圖是此 app，我曾誤認為 Google Home）
- 網段：192.168.14.x；2.4G 與 5G 為不同名稱（使用者以 -1／-2 區分）
- 使用者習慣在 router 上依 MAC 綁定固定 IP
- app 內有「流量狀態」「高優先順序／低優先順序」「暫停網際網路存取」等裝置控制功能，截圖中的 Sony-TV-2 連線速率 650 Mbps 即來自此 app
- ISP、方案頻寬尚未記錄

### MacBook Pro 2019

- 規格：2019 年款，Intel Core i9、記憶體 32GB、儲存 500GB（使用者口述 "i9 32g 500g"）
- 2026-10-13 使用者補充（新增裝置）
- 2026-10-13 使用者回報螢幕尺寸為 15 吋
- 外接顯示輸出：4 個 Thunderbolt 3/USB-C 孔；第三方轉載 Apple 規格的外接上限為 4096×2304@60Hz（未取得 Apple 官方頁原文），故接 ROG 螢幕實際最高約 4K 60Hz，到不了 160Hz
- 2026-12-08 使用者確認：新得到要接 HDMI 的就是本節這台 2019 款
- 2026-12-08 使用者回報：這台要放桌面；效能用來看影片還可以
- 尚未記錄：用途、是否為主力機、是否接 HA/遊戲腳本相關工作

### 桌面螢幕

- AOC E2770S
- ASUS ROG Strix XG27UCSR
- 2026-10-13 使用者補充；使用者說是「桌面螢幕」，尚未說明接哪台主機（家用機桌機／MacBook Pro）、是否同時使用兩台
- 2026-10-13 查證 ROG Strix XG27UCSR（華碩官方名 XG27UCS Gen2）：27 吋 4K 160Hz；輸入 DP 1.4 ×1、HDMI 2.1 ×1、USB-C ×1（DP Alt Mode，供電僅 15W）；來源 https://rog.asus.com/monitors/27-to-31-5-inches/rog-strix-xg27ucs-gen2-xg27ucsr/spec/
- 2026-10-13 使用者想用 USB-C 線直連 ROG 螢幕與 MacBook Pro（選線建議見對話，尚未購線／實測）
- AOC E2770S：1080P（2026-12-08 使用者口述）；其他規格尚未記錄
- 2026-12-08 使用者回報：AOC E2770S 接家用機桌機；ROG 的 HDMI 孔接 PS5
- 桌面喇叭：接 ROG 的 3.5mm 音訊輸出（2026-12-08 使用者回報）；型號尚未記錄
- 另有光纖解 5.1 裝置：即 audio-system 記錄的「5.1CH Digital Audio Converter」（2026-12-08 使用者確認）；Coaxial／SPDIF 輸入 → 六聲道 RCA 線位準輸出、無擴大電路，照片見 `../../audio-system/assets/kinyo-recovery/`；目前接法未提供
- 2026-12-08 使用者回報：兩台螢幕在桌面，桌面位於客廳

### HDMI 切換器（4 進 2 出）

- 位置：桌面（2026-12-08 使用者回報）
- 品牌／型號：优联「4K HDMI Matrix 4x2」矩陣（2026-12-08 使用者貼交易快照與商品頁；以下為賣家標示，未實測）
- 版本：HDMI 2.0、18Gbps、最高 4K@60Hz、HDR、4:4:4、HDCP 2.2
- 埠：HDMI In1～In4、HDMI Out1／Out2（兩個輸出可顯示不同畫面）、光纖、3.5mm R/L、DC 5V
- 音訊分離：僅 Out1（光纖＋3.5mm）
- 品牌 unnlink 优联，型號 1474；12.15×8×1.9、180g、電源 5V1A（商品頁輸入欄寫「In1-5」，與實物 4 個輸入不符，以實物為準）
- 線長上限（輸入、輸出相同）：4K30 ≤15 米；**4K60 ≤5 米**（另一張宣傳圖只寫「15 米」，未附條件）
- 切換：Key1 切 Out1、Key2 切 Out2；另有紅外線遙控器；機身有各輸出目前來源的指示燈；內建訊號放大
- EDID 指撥（開關 1／2 依商品圖的上下位置）：上上＝複製 Out1 的 EDID；上下＝4K60＋5.1 環繞聲；下上＝4K30＋2 聲道 LPCM；下下＝1080P＋2 聲道 LPCM。目前撥在哪：未提供
- 圖片：`../assets/hdmi-matrix/`
- 接法見 `project/repeatable/home-assistant/hdmi-wiring`

### HDMI 長線（桌面切換器 → 客廳電視）

- 兩條長線（切換器 → 電視、PS5 → ROG）各約 8～10 米（2026-12-08 使用者憑記憶回報，未量測）；版本規格尚未記錄

### 遊戲用筆電

- 型號 ASUS UX303（2026-12-08 使用者回報，完整型號尾碼未記錄）；跑線上遊戲，效能已不太夠
- 放在桌下，能不動就不動，也用不太到接螢幕
- 目前是 HDMI 切換器唯一接上的裝置（2026-12-08 使用者回報）
- 2026-12-15 使用者回報：不用輸出螢幕，通常遠端連線操作

### Mac mini

- 2026-12-08 使用者回報；用途未決定，暫時不使用；年份／規格尚未記錄

### MOD 機上盒

- 接客廳電視 HDMI 1（2026-12-08 使用者回報）；型號尚未記錄

### 洗衣機（Electrolux UltimateCare 700 Wash&Dry）

- 型號：Electrolux UltimateCare 700 Wash&Dry（洗脫烘一體機）
- 2026-07-24 使用者補充型號
- 待評估：整合進 Home Assistant，見 `workflow-backup/TODO.md`「`[HA]` 評估伊萊克斯洗衣機整合進 Home Assistant」項目——是否支援本地控制或只能走雲端、官方App/是否有公開API或HACS整合，都還待查證

### 掃地機器人（Roborock Qrevo C）

- 型號：Roborock 石頭科技 Qrevo C 全能掃拖機器人（雙重零纏繞/12000Pa吸力/伸縮機械臂/45度烘乾）
- 2026-09-12 使用者回報：原本的 Ecovacs Deebot N9+ 已壞，購入本機汰換
- 購入來源/價格：momo購物網，$11,999（原價$33,999）
- 待評估：是否整合進 Home Assistant（本地控制 vs 雲端、官方App、HACS整合支援都還待查證，尚未開對應TODO項目）

> 舊機（Ecovacs Deebot N9+）已淘汰，不再是現役裝置。

### 客廳冷氣（日立 RAC-50QD／RAS-50QD）

- 品牌：日立冷氣機（Hitachi），台灣日立股份有限公司製造
- 型式：變頻分離式，室外機 RAC-50QD、室內機 RAS-50QD
- 機能：冷氣・除濕
- 冷媒：R410A，冷媒量 1.2kg（銘牌標示值，對應標準配管長度，非現況實測）
- 額定電源：單相 220V、60Hz
- 製造號碼：G02896，103年製（西元2014年）
- 遙控器型號：RE10T1
- 2026-09-28 使用者提供室外機銘牌照片補上以上規格
- 2026-09-28 使用者提出：想自行加冷媒（DIY充填）
- 待查證：機齡已12年（2014年製），加冷媒前應先確認是否為「缺冷媒／有洩漏」而非單純效能衰退——洩漏未修先充填只是治標；DIY充填所需工具（真空幫浦、歧管壓力錶、電子秤）、法規面（部分縣市/情境對冷媒充填有證照要求）、安全風險（高壓, 觸電, 密閉空間冷媒濃度）都尚未確認，見本次對話後續回覆

### Home Assistant主機（HAOS）

- 架設方式：家用機桌機上用Windows VM跑官方 HAOS（Home Assistant OS）
- 現況：主控面板(dashboard)呈現方式使用者不滿意，但不熟悉客製化，細節見 `workflow-backup/TODO.md`「`[HA]` Home Assistant 主控面板不滿意，需要協助調整」項目
- 操作偏好：使用者要自己開瀏覽器登入HA(Claude不碰密碼欄位)，登入後Claude協助導覽/點選調整，不是純文字引導

### 智慧插座（Sonoff S31TPB (US) ×4）

- 型號：Sonoff S31TPB (US)，共4個
- 官方App：易微聯（eWeLink）
- 現況：目前透過易微聯雲端服務控制，不是走Home Assistant內網本地整合(local integration)，有延遲/依賴外部服務的疑慮
- 待查證（尚未動手，只是根據型號名稱的一般印象，非已查證資訊）：S31系列是常見Tasmota/ESPHome刷機對象，但這批實際韌體版本是否可刷、刷機是否失去保固、有沒有官方或HACS現成整合可以不刷機就走本地控制，都待查證
- HA面板上目前的痛點：插座卡片版面配置不理想
- 詳見 `workflow-backup/TODO.md`「`[HA]` Home Assistant 主控面板不滿意，需要協助調整」項目

### 萬用紅外線遙控器

- 型號：尚未記錄
- 現況：已整合進HA面板，但按鈕版面配置使用者不滿意
- 詳見 `workflow-backup/TODO.md`「`[HA]` Home Assistant 主控面板不滿意，需要協助調整」項目

### PS5（初代機型）

- 型號：PlayStation 5 最早一代機器
- 放在電視旁，用長線接到桌面的 ROG 螢幕（2026-12-08 使用者回報）
- 2026-07-24 使用者補充
- 用途/待整合方向：尚未記錄

### Switch（初代機型）

- 型號：Nintendo Switch 第一代
- 2026-07-24 使用者補充
- 用途/待整合方向：尚未記錄

### 行動裝置——現役

- Samsung Note 10 Plus
- iPhone 11 Pro
- Lenovo Legion Tab 8.8" 第三代（2026-07-24 使用者確認「3」是指第三代）
- 2026-07-24 使用者補充，用途/待整合方向尚未記錄

### 行動裝置——舊裝置

- iPhone 6 Plus
- iPhone 7
- iPhone 8
- iPad 2
- 2026-07-24 使用者補充，狀態（是否還在用/純保留/待處理）尚未記錄

## 待補充

- 跑遊戲的遠端筆電、本機Nox模擬器尚未搬進本檔，細節仍在 `[[Game Automation System]]`（wiki 頁，原 `project-sikulix-game-automation` 專案已拆解）。之後如果裝置資料開始在多份memory間重複，可以考慮把那些也搬過來統一管理。
- 萬用紅外線遙控器的實際型號待後續補充。
- PS5/Switch兩台主機使用者只給了機型，還沒說明想拿來做什麼（例如是否也考慮整合進HA、或跟遊戲點擊系統有關），待後續補充。
- 行動裝置（現役+舊裝置）目前只有機型清單，用途、保管狀態、是否要處理（例如舊機出售/資料清除/回收）都還沒談，待後續補充。

## 電視更新率（2026-12-08 查）

- Y-50S20M2：面板 60Hz（依 https://www.sony.ca/en/electronics/support/televisions-projectors-lcd-tvs-android-/k-50s20m2/specifications ，加拿大同型 K-50S20M2）。
