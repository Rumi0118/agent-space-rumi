# SynoCam to SynoCI 合作資料整理（供 Yuki Chen 填寫 Peer Review 問卷參考）

> 整理者：Rumi（rumilu）｜整理日期：2026-11-24
> 來源：DM 對話（chat 36755）、專案頻道（channel 353735）、2025/2026 會議記錄、細部規格討論紀錄、申請書、python-synocamlib commit 紀錄、週報
> 本文已排除所有帳號密碼與環境登入資訊。

---

## 一、專案概要

| 項目 | 內容 |
| --- | --- |
| 專案 | Synology Camera（SynoCam）支援納入 SynoCI 架構 |
| 委託 AQ 開發期間 | 2025/06/06 ~ 2026/01/31（實際於 2026/02/02 宣告完成） |
| 合作對象 | AAQ：Yuki Chen（主要開發）、Raviede；SNQ：Rumi（窗口 / Host，2025/07 起接手）、hskao、Hew、Ray |
| 主要產出 | `python-synocamlib`（SynoCI 底層共用 lib）、`synoci_project_example` 範例專案、SynoCI 底層重構、synoci-report 重構 |
| 後續延伸 | SNQ 以新 lib 改寫定版測試（#2294）、SynoCam Web UI autotest（#2309）、升級檢查（#2324） |

---

## 二、時間軸

### 2025 年 — 前期合作與需求定義

| 日期 | 事件 |
| --- | --- |
| 2025-05 | Yuki 協助將 synocam-release-test 搬上 SynoCI：建立 `synoci_project_example` 的 `snq_synocam_example` branch，說明 `--ds_version_extra onweb.latest`、SYNOCI_ARGS、`setup_ds.expect_ds_version` 用法；05-14 Rumi 完成第一階段（AUTO_TEST#2255） |
| 2025-06-06 | Kick-off 會議（hskao 安排），確認以「對攝影機發 api」為主、deploy 可用 SRM 的獨立 project 方式處理 |
| 2025-06-10 | Rumi 預約每週五 10:00 @10B103 固定會議 |
| 2025-06-11 | Rumi 將會議記錄與申請書拆成兩份文件，並把討論結果補進申請書 |
| 2025-07-11 | 定義測試資訊欄位（SynoCam / DSM obj 屬性）與 Report 版面；AAQ 承諾協助 WebAPI & Deploy、開 Debug Mode、升降級、FTI |
| 2025-07-14 | hskao 將窗口交接給 Rumi |
| 2025-07-23~25 | Rumi 完成「功能和 api 整理表格」：WebUI / SVS / Cloud(C2) 三種介面的所有可設定項目（自估約八成步驟） |
| 2025-07-30 | Yuki 建議表格加入「UI 操作流程」欄位 |
| 2025-08-01 | Rumi 向 RD 取得 synofiles 路徑公式、release 信件標題對應 |
| 2025-08-08 | Rumi 完成優先度與困難度評估 |
| 2025-08-12 | Rumi 提供一組完整測試環境給 Yuki 開發使用 |
| 2025-08-14 | Rumi 從負責人一路問到 RD，釐清 API 分層：廠商 api ↔ SynoCam api ↔ DSM/SVS api，機型差異已在 SynoCam api 下層處理 |
| 2025-08-21~29 | Rumi 建立攝影機類型與特殊硬體對照表（RD 協助填寫）；Yuki 要求確認能否從 cam conf 取得硬體支援資訊；08-28 找到白光 LED 判斷來源（DP spk 的設定檔）；08-29 決定分類：wifi / fisheye 為攝影機類型，其餘為硬體特性 |
| 2025-09-19 | Yuki 開始借用環境開發；RTSP、reset、FTI、WIFI QR、debug mode 等 Q&A 多在私訊快速處理 |
| 2025-09-26 | Yuki 檢視既有 release-test code，提出 webapi 設計問題（見「四、關鍵決策」） |
| 2025-10-03 | 確認三種測試介面涵蓋範圍（Cam 直連寫完整 deploy / SVS 只定介面 / C2 暫不處理） |
| 2025-10~11 | 每週會議逐項釐清：降版、Report 呈現、帳密加密、debug mode、FC600、cloud mode、BC800Z、自動 trigger 等；Rumi 每次會後整理結論，11-07 將 5 項 RD 問題整理成可直接貼給 RD 的敘述 |
| 2025-11-26 | Yuki 提交 python-synocamlib 主體（#2275，36 檔、+3429 行） |
| 2025-12-26 | Rumi 初估一月底完成 |

### 2026 年 — Review、交付與延伸

| 日期 | 事件 |
| --- | --- |
| 2026-01-06/07 | SynoCI 底層重構：Yuki 調整 SRM lib，請 Rumi review python-synosrmdeploy MR（只 approve 不 merge），並當面說明；Rumi merge synosrmwebapi requests_toolbelt 修正並驗證執行 |
| 2026-01-20 | Yuki 展示新版 Report 樣式 |
| 2026-01-23 | Yuki 向 hskao 報告狀態：SynoCI 底層把 DS 客製行為抽到各 lib 的測試 obj、synoci-report 重構並新增 Info 按鈕、python-synocamlib 完成並附大量 README、Cam 支援 CI 預設安裝、提供 example 專案（含多台 Cam 對一台 DSM 的框架） |
| 2026-01-28/29 | Code Review 會議（Hew 安排，兩個上午共約 4 小時；reviewer：Rumi、Ray、Hew） |
| 2026-01-29 | python-synocamlib MR!1 合入 master |
| 2026-02-02 | Yuki 宣告「SynoCam 串接 CI 皆已處理完畢」，條列 SNQ 後續事項（自寫測項、SVS deploy、C2 / jenkins trigger 找 Raviede）；hskao 回覆「Yuki 出產 品質用心 有口皆碑」 |
| 2026-02-12 | Yuki 自製 typing 入門教材並開課介紹（11A102，SNQ 與有興趣的 QA 參加） |
| 2026-03-10~24 | DSM onweb workaround；Yuki 推動 Alex 支援手動 job 的 DSM_VERSION_EXTRA |
| 2026-03-24~26 | device_version 與 debug master 設定問題；Yuki 補 README troubleshooting（MR!2、!3），Rumi review |
| 2026-04-02 | Rumi 的 python-synowebapi MR 1363 由 Yuki review 並 merge |
| 2026-04-29 | Rumi 以新 lib 改寫定版測試，請 Yuki review synowebapi / synocamlib 新增功能 |
| 2026-05-06~26 | Yuki review Rumi 的 synocamlib MR4 與 synowebapi MR1371（#2294）：當面說明建議、審 SVS 介面設計、建議改用 MR 而非直接 commit；05-22 合入，並依 Yuki 建議 cherry-pick 到 DSM 7.3 / 7.4 |
| 2026-05-18 | 協助 debug BC500「Camera has not been activated yet」，補 README 說明 |
| 2026-08-27~31 | Yuki 協助 report DB 設定（`--db_suite_type DEVICE`、device_type SynoCam），並解決 Jenkins 寄信失敗：把寄信 script 放進 python-synociutil/mail，sendmail 設為不過期並加 IP 白名單 |
| 2026-08~11 | Rumi 持續以 python-synocamlib 擴充：#2309（Web UI autotest、相容性修正）、#2324（升級檢查） |

---

## 三、分工

| Yuki（AAQ） | Rumi（SNQ） |
| --- | --- |
| python-synocamlib 設計與開發（webapi + deploy，36 檔 / +3429 行） | 申請書撰寫、會議 Host（每週五固定會議、會議提醒、會後整理結論） |
| 細部規格討論紀錄（owner） | 功能與 api 整理表格（WebUI / SVS / C2 三介面）、優先度 / 困難度評估 |
| synoci_project_example 範例專案（含多 Cam 對一 DSM 框架） | 攝影機類型與特殊硬體對照表（協調 RD 填寫） |
| SynoCI 底層重構（DS 客製行為抽到各 lib obj，含 DS、SRM） | RD 窗口：API 分層、synofiles 路徑、白光 LED / audio in 判斷、build 參數等問題 |
| synoci-report 重構（新增 Info 按鈕、cam 資訊入 DB） | 提供開發環境、協調環境共用 |
| 大量 README 文件（使用方式、特殊邏輯、討論結論、troubleshooting） | Review Yuki 的 lib / README / SRM 相關 MR |
| typing 入門教材與授課 | 以新 lib 改寫定版測試、Web UI autotest、升級檢查並送 MR |
| Review Rumi 的 synocamlib / synowebapi MR，協助 report DB、Jenkins 寄信 | |

---

## 四、關鍵決策（雙方討論後的結論）

- **測試介面範圍**：Cam 直連 → 定介面並寫完基礎 deploy；SVS → 只定介面，deploy 由 SNQ 實作；C2 → 尚未定版先不處理。
- **webapi 設計修正（Yuki 2025-09-26 從既有 code 提出）**：
  - 底層預設 retry 5 次會掩蓋 random fail → 預設改不 retry，需要的 api 再個別加。
  - API 不檢查成功與否 → 比照 DSM WebAPI，預設檢查失敗就丟錯。
  - 每支 API 都用 Digest auth 重新登入 → 改成照 UI 行為：登入取 sid，之後用 sid 發送。
- **安全性**：帳密 api 改成跟 UI 一樣加密傳送；不在 log 印出帳密。
- **攝影機分類**：用物件導向設計，wifi（CC400W）/ fisheye（FC600）為類型，其餘為硬體特性。
- **API 分層**：SynoCam api 層各機型通用，機型差異由 RD 在下層處理，lib 不需另外處理。
- **降版**：不處理多段降版，直接強制降版；版號從升級頁面 api 取得。
- **FC600 解析度**：直接照 UI（F12）整包送，不再自包一層客製化，降低 RD 改版時的維護成本。
- **audio in**：FC600 為獨立 FW code，無法從 UI 判斷 → 在測項以型號篩選並在 README 註記；Synocam 1.3.0 後先全開。
- **cloud mode**：變動大，先用 `operation_mode` 判斷為 svs mode 再執行。
- **svs_min_ver / dp_min_ver**：攝影機本身取不到，lib 底層不處理，在專案從 DSM 取或由 conf 帶入。
- **Report 呈現**：直接沿用 CI 標題顯示 branch / version，機器資訊存在各機器 Log / DB（Info 按鈕）。
- **測項開發分工**：Yuki 只提供 API 用法範例；基礎 function 附基本 check，複雜測項開出介面只看 webapi 回傳成功與否，所有正式測項由 SNQ 自行定義與實作。

---

## 五、Code Review 往來

### Yuki 提交、Rumi 參與 review

| Commit / MR | 日期 | 內容 | Reviewer |
| --- | --- | --- | --- |
| python-synocamlib `dc8ae46`（#2275）→ MR!1 合入 `a6cceef` | 2025-11-26 提交 / 2026-01-29 合入 | add webapi and deploy（36 檔、+3429） | rumilu, raykuo, hewchuang（1/28、1/29 兩場 review 會議） |
| python-synocamlib MR!2 `d54b542` | 2026-03-25 | modify README.md | rumilu |
| python-synocamlib `1068bbe` | 2026-03-26 | README：linux root ssh login 設定 | rumilu |
| python-synosrmdeploy MR（SynoCI 重構） | 2026-01 | SRM lib 配合底層重構 | rumilu（approve） |

### Rumi 提交、Yuki review

| Commit / MR | 日期 | 內容 | 備註 |
| --- | --- | --- | --- |
| python-synowebapi MR 1363 | 2026-04-02 | 新增定版測試用到的 api | Yuki review 後 merge |
| python-synocamlib `c47fc50`（#2294，MR4）| 2026-05-22 | add for_synocam_release_test（14 檔、+1050） | Yuki 當面說明建議、審 SVS 介面設計 |
| python-synowebapi MR1371（#2294） | 2026-05 | 配合定版測試 | 依 Yuki 建議 cherry-pick 到 DSM 7.3 / 7.4 |

Yuki 在 review 中的做法（供問卷參考）：除了文字 comment，複雜處會當面說明；會指出設計層面問題（如 SVS 介面）而非只看語法；提醒流程規範（用 MR 而非直接 commit、cherry-pick 到維護分支）；也告訴 Rumi 不必逐條回覆 comment，降低溝通負擔。

---

## 六、成果

- **python-synocamlib**：Synology Camera 自動化測試的 SynoCI 底層共用 library，已上線並持續被 SNQ 擴充（2026 年 Rumi 後續 commit 7 筆）。
- **SynoCI 平台本身受益**：底層重構讓 SynoCI 能支援 DS 以外更多種類的測試對象；synoci-report 新增 Info 按鈕可看各機器 DB 資訊。
- **文件與傳承**：大量 README（含討論結論與 troubleshooting）、example 專案、typing 教材，讓後續維護者容易上手。
- **SNQ 實際使用成果**：
  - 定版測試改用新 lib（#2294）
  - SynoCam Web UI autotest（#2309）：[UI autotest report](http://synoci-report.synology.qc/UIReport/Index/SynoCam/SynoCam/synocam-web-ui-autotest/basic1792652338.118181)
  - 升級檢查（#2324）
  - 相關簡報：[Web UI 轉 API](https://office.synology.com/oo/r/19WpzzwXVbxm37UOf7ZaVRcAXgGhUBFs)、[定版測試成效](https://office.synology.com/oo/r/12a9YxDinqauw22LM4xQDZ1Clv4WOFIL#slide_id=e9f4HnXr2S)
- **團隊評價**：hskao 於結案時回覆「Yuki 出產 品質用心 有口皆碑」。

---

## 七、問卷可參考的面向（建議）

| 面向 | 可引用的事實 |
| --- | --- |
| 溝通協作 | Rumi 擔任窗口，每週固定會議、會後整理結論；小問題改私訊快速處理，沒議題就取消會議節省時間；主動表示「有蒐集資料需求可直接跟我說」 |
| 需求整理 / 主動性 | Rumi 建立三介面功能 api 表、類型與特殊硬體對照表、把 RD 問題整理成可直接貼上的敘述 |
| 跨部門協調 | Rumi 負責與 Camera RD 釐清 API 分層、synofiles 路徑、LED / audio 判斷、build 參數 |
| 技術品質 | Yuki 主動找出既有 code 的 retry、錯誤檢查、登入方式問題並推動修正；lib 附完整 README 與 typing |
| Code Review | 雙向 review：Rumi review lib 主體與 README；Yuki review Rumi 的 MR 並當面說明、提出設計與流程建議 |
| 知識分享 | Yuki 的 typing 教材與授課、README troubleshooting |
| 後續延續 | 交付後 Rumi 實際以 lib 開發定版測試、UI autotest、升級檢查，Yuki 持續協助 report DB 與 Jenkins 寄信 |

---

## 八、連結清單

### 對話
- DM（Rumi ↔ Yuki）：https://chat.synology.com/#/app/chat/36755
- 專案頻道：https://chat.synology.com/#/app/team/channels/353735

### 文件
- [2026 會議記錄](https://office.synology.com/oo/r/16XFPdwQk3aBKsamjabk8Ax10LFyLFUU#heading_id=MSOFFICE_HEADING_0)
- [2025 會議記錄（完整）](https://office.synology.com/oo/r/13itrLkpaJj73cKp3sxdyaMDNo8u2qJ0#heading_id=sfh9azlDqG)
- [Synology Camera 支援納入 Syno CI 架構申請書](https://office.synology.com/oo/r/1361tx9Rm8jGhUjb0rvYTmmWl7Oz4XSp)
- [To-do-list](https://office.synology.com/oo/r/14AKsGYwOJogOpmQjwiWhGIfgnZ8fasY)
- [細部規格討論紀錄（owner: Yuki）](https://office.synology.com/oo/r/15NczfLZGkJNE40ZfHFFOJP9fc2MDtr0#heading_id=XKdg7V1SFJ)
- [功能和 api 整理表格](https://office.synology.com/oo/r/14B9dKdAgMAhpARRA9E4hKset1NCjiFY#tid=2)／[類型與特殊硬體](https://office.synology.com/oo/r/14B9dKdAgMAhpARRA9E4hKset1NCjiFY#tid=3)
- [typing 入門教材（Yuki）](https://office.synology.com/oo/r/16v6cf0I1yk6U0jsAwDZzBF8tbCXx3MK)

### Git
- [python-synocamlib commits](https://git.synology.inc/synology/python-synocamlib/-/commits/master?ref_type=heads)
- [synoci_project_example（snq_synocam_example_v2）](https://git.synology.inc/yukichen/synoci_project_example/-/tree/snq_synocam_example_v2)
- python-synocamlib MR!1（#2275 主體）、MR!2 / !3（README）、MR4（#2294）
- python-synowebapi MR 1363、MR1371

---

## 九、資料限制

- **MR 討論串內容未收錄**：git.synology.inc 的 MR comment 需 GitLab token 才能讀取，本文只依 commit 紀錄與對話整理 review 往來。
- **沒有找到專門的「SynoCam to SynoCI 成果」投影片**：週報只有 WK06「SynoCam to Syno CI Meeting／申請書／已完成上架」與 Auto Q2 表格「SynoCam to SynoCI｜整合成果｜Q2」（無連結）；上方成果段落改列實際使用該 lib 的相關報告與簡報。UI autotest 成果投影片仍在製作中。
