# 2026 年度報告（Rumi Lu）

建立：2026-11-12。2026-11-16：第一節已依 WK44 進度更新，並寫入線上年度表 SNQ B18:D26（Reference 欄以換行分隔多個連結）。HRM 可貼上的文字另存 `2026-annual-hrm.md`，由使用者自行貼上並填分數。

資料來源：
- Rumi_2026_Weekly_Report WK01～WK43 https://office.synology.com/oo/r/16StZhR6bze5j8VLapZFkjvJqkWwPDil
- 2025 QA Personal Self-Evaluation（去年內容）
- 2026 年度目標文件（含 2026 年中面談）
- QA Team Continuous Improvement & AI Management System https://office.synology.com/oo/r/19HGWb3edVKFZlJ2ErgpyQzq75R9shkN#tid=4
  - AI & Automation Log 有 Rumi 6 筆：A3、A6、A8、A18、A19、A21。
  - Improvement Log 沒有 Rumi 的紀錄。

讀不到的來源：週報「Autotest 本年度目標」連結（16UvFhRWGrVWmRvQq7hsqYhyLWRW8Rxv）。兩種格式匯出都回傳 1003 權限錯誤。

填寫目標：年度表 https://office.synology.com/oo/r/1AUlbld2etFm7mvMqlyteHfjM2InE8v6#tid=20 SNQ 分頁第 18～26 列，以及 HRM 系統表格。

## 一、年度表 SNQ 分頁 Rumi Lu 區塊（B18:D26，共 9 列）

| 列 | Category | Contribution | Reference |
|---|---|---|---|
| 18 | Major Project | Surveillance / Device Pack release：Surveillance 9.3.0、DP 6.2.7 / 6.2.9 / 6.2.10 / 6.3.0 / 6.3.1 release（bug verify、升級測試、release note review、上架後檢查），DP remote 問題優先處理；SVS 9.3.1 + DP 6.3.2 進行中（Official Release 延到 11/24） | SVS 時程 https://office.synology.com/oo/r/13xdcggllZU3IfRlSVuBk3AO6fLSsFIB#tid=6 |
| 19 | Major Project | SRM 系列 release：SRM 1.3.2 nano 1 / 2 / 3、VPN Plus server（05/26、07/22、09/08 for iOS 27、1.4.12 10/29）、Android VPN Plus app、Android DS Router 2.2.0、TPS（07/07、1.3.4）；VPN Plus server 1.4.13、TPS 1.3.5、SRM 1.3.2 nano4、iOS VPN Plus / DS Router 進行中 | SRM Release Checklist https://office.synology.com/oo/r/wn9eStqqmFhyi1wIOqL1lPYpT4B24ZlN#tid=10 / SRM 時程 https://office.synology.com/oo/r/19kPh4Za5Blci7sAYoBMbmuAhr3SEqXb#tid=18 |
| 20 | Major Project | DSM 7.4：網路套件 checklist、ATS 套件升級測試、Error 檢查、Internal test case（SVS coredump）；Epyc7003 / IcelakeD 套件定版測試 | DSM 7.4 管理文件 https://office.synology.com/oo/r/17Hd4cpvUwkZ6l7gc5IbcgRuihyzVZ2K#tid=7 |
| 21 | Minor Project | 攝影機批量測試：DC500Z（03/04～03/12）、DC800（04/09～05/08，架設環境提供 RD、滿 7 天）；Domotz 檢查、PAM AI tag 協助、DP 6.3.1 ACTi https 連線；Claude 協助 camera-integration-system 驗證、DP 新攝影機驗證 | DC500Z bug 紀錄 https://workplus.synology.inc/key/CAM/issues/1764 / DC800 測試紀錄 https://office.synology.com/oo/r/17T5GxWkZs1ftFuS1nJrYJ0oXoSJjSx2#tid=1 / Domotz https://workplus.synology.inc/key/SPP/issues/1254 |
| 22 | Tool / Enhancement | Device Pack 升級測試 autotest（Done）：每月 DP release 改由 Jenkins 觸發，大幅減少環境蒐集建置人力；新增最低 Surveillance 支援版本檢查（#2290）、最低支援版本邏輯修正（#2296）、SQA 對應 RPS all platform 機器資訊（MR 860）；autotest 日常維護（SSH key / token 更新、SRM 9366 擋版本修正、與 DIT 排除 DVA 安裝 SVS 失敗） | #2285 https://workplus.synology.inc/key/AUTO_TEST/issues/2285 / Wiki http://wiki.synology.qc/doku.php?id=surveillance_devicepack_upgrade / 成果報告 https://office.synology.com/oo/r/17ON6hKffF89gH5bOYznKI75fkSdACvu#slide_id=e9f4HnXr2S |
| 23 | Tool / Enhancement | SynoCam Web UI 轉 API autotest（Claude 協作）：教 AI synocam / DS 配置、camera api、DS webapi、SYNOCI 架構與 lib、checklist 轉程式碼規範，由 checklist 產出 SynoCI 測項，產出的測項 SynoCI code 比例 100%、可執行率 100%；建置後和 AI 脫鉤，執行不耗 token，skill pool 可沿用、易交接。階段 1、2 完成（44 測項，BC500 / BC800Z / DC400 / FC600 4 機全綠，上 SNQ Jenkins），階段 3 修排除測項、階段 4 新增 FC600 魚眼測項進行中；11/10 起階段性結案驗收（驗收 1 Done、成果投影片製作中） | Checklist（BC500）https://office.synology.com/oo/r/17JNMVmDbnpc3c0Fcxs5mrI3KBAPzOul#tid=5 / DC400 成果 https://office.synology.com/oo/r/pvBKzqFRFaOGtopJsuVtBgkFFT3tTSBK#tid=16 / 跨機型 https://office.synology.com/oo/r/17JNMVmDbnpc3c0Fcxs5mrI3KBAPzOul#tid=7 / Jenkins Report http://synoci-report.synology.qc/UIReport/Index/SynoCam/SynoCam/synocam-web-ui-autotest/basic1792652338.118181 |
| 24 | Tool / Enhancement | SynoCam 定版測試擴充機型：改用新版 synocamlib，完成 BC800Z、BC/TC510、CC410W、DC400、FC600，DC500Z、DC800 交接 Hew & Hall 完成；重構 python-synowebapi 攝影機能力資料架構（分散設定集中成 class，方便新增編輯）；synocamlib / synowebapi 延伸項目（Bug#2222、#2294）。SynoCam Hardware Reset 維護 skill（Done）：AI 可增修攝影機設定檔、依新攝影機功能差異編修 script | #2298 https://workplus.synology.inc/key/AUTO_TEST/issues/2298 / synocamlib https://git.synology.inc/synology/python-synocamlib / HW reset SKILL https://git.synology.inc/rumilu/claude-skills/-/tree/master/03-skills/automation/synocam-hw-reset / 定版測試 branch https://git.synology.inc/snq/synocam-release-test/-/tree/Fit-python-synocamlib / #2222 https://workplus.synology.inc/key/AUTO_TEST/issues/2222 / #2294 https://workplus.synology.inc/key/AUTO_TEST/issues/2294 |
| 25 | Leadership / Teamwork | SynoCam to SynoCI（Done）：提出 Synology Camera 納入 SynoCI 架構申請，Q1 與 AAQ 協力完成，AAQ 一併把多產品測試對象納入 SynoCI，不再只限 DSM；擔任 Auto 定期會議 Host，彙整各組自動化進度 | 申請書 https://office.synology.com/oo/r/1361tx9Rm8jGhUjb0rvYTmmWl7Oz4XSp / 2026 會議記錄 https://office.synology.com/oo/r/13itrLkpaJj73cKp3sxdyaMDNo8u2qJ0 / 功能細節補充 https://office.synology.com/oo/r/14B9dKdAgMAhpARRA9E4hKset1NCjiFY#tid=1 / Auto 會議 https://office.synology.com/oo/r/16XFPdwQk3aBKsamjabk8Ax10LFyLFUU |
| 26 | Sharing / Documentation | AI 協作環境（SynoMine）：建立 SKILL（技能知識與新增 / 編輯 / 整合規範）、Command（流程）、LLM wiki（經驗）、TODO / Project（跨機多人協作）、QA mode / TDD 工作流程、Intro（跨機環境套用）、Subagent 驗證；拆成 agent-framework / agent-knowledge / agent-workspace 三階段方便上手，整理成教學投影片與 Skill wiki 分享給組內；統整 Claude skill 分類與 README（含 skill 官方分類解說），效能工具 skill：投影片建立避雷、QA wiki 編輯、桌面程式建立避雷；小工具：自動 allow 與 permission 管理、定時送訊息、查剩餘 token | https://git.synology.inc/snq / AI 協作五階段 https://office.synology.com/oo/r/19QTzTNNz2DBcv1TPEFC35M3VW9hasnH / agent-workspace 教學 https://office.synology.com/oo/r/1AAjlyn8UlUun61f2c7ygMqkPjXGWWDX / project-run https://office.synology.com/oo/r/1AAycphM3XL1a0BIJlI6G0neOFzCl8f6 / snq-wiki https://office.synology.com/oo/r/1ABhOR0NvwMw5pAO7pYun395RjB3ois2 / Skill wiki http://wiki.synology.qc/doku.php?id=ai_%E4%BD%BF%E7%94%A8%E7%AD%86%E8%A8%98:skill_%E8%A8%AD%E8%A8%88 / Skill repo https://git.synology.inc/rumilu/claude-skills |

## 二、HRM 自評

### A. 核心 / 職能（25）、B. 專業技能（25）
分數由你自評。以下是可以引用的事證：
- **當責與回報**（回應 2025 主管回饋「主動回報、任務完整度」）：
  - 全年每週更新週報，每項都標預定完成日與進度。
  - 每個 release 都包含 bug verify、升級測試、release note review、上架後檢查。
- **專業技能**：
  - 開發與維護 SynoCI、SQA、python-synowebapi、synocamlib。
  - 設計 Claude skill 與 AI 工作環境。
  - 上過 Typing 課程（WK07）。
- **跨組合作**：
  - AAQ：SynoCI。
  - DIT：release system 相依套件、架上版 cache。
  - RD：DC800 批量環境、SNM-307。

### C. 年度目標 / 專案任務（40）
以下對照 2026 年中面談訂的目標：
1. 重點工作 1「協助各項 Release 與測試（DSM / SRM / SynoCam / DP）」：上表 18～21 列。
2. 重點工作 2「Autotest 維護與執行」：上表 22～24 列。
   - 其中 DP 升級測試已 Done。
   - SynoCam 定版測試已擴充到 7 個機型。
3. 下半年「AI 運用」：
   - SynoCam Web UI autotest 已上 Jenkins，產出的測項 SynoCI code 比例 100%、可執行率 100%（23 列）。
   - Hardware Reset skill 已完成（24 列）。
   - AI 協作環境已建立（26 列）。

### D. 特殊貢獻（10）
- 建立 AI 協作環境，並以投影片與 wiki 分享給組內（26 列）。
- 跨 EG 推動 SynoCam to SynoCI，SynoCI 因此擴展到 DSM 以外的產品（25 列）。
- DP 升級測試自動化後，每月 release 的人力大幅下降（22 列）。

### E. Peer Review（任挑 3 位同仁的建議）
人選與內容要由你決定。週報與 AI & Automation Log 看得到的合作對象：
- **Shou**：
  - DP upgrade test 的 test logic review。
  - SynoCam UI autotest checklist 對照 review。
  - 自己的 synocam bug 自動化驗證（AI Log A5）。
- **Hew**：
  - DP upgrade test code review、UI autotest code review。
  - 承接 DC500Z / DC800 定版測試機型（AI Log A13）。
- **Hall**：
  - 承接 DC500Z / DC800 機型（AI Log A12）。
  - synocamlib 定版測試 code review。
  - 架設 skill-marketplace（Improvement Log A20）。
- **Ray**：
  - DP upgrade test code review。
  - SynoCam 定版測試環境擴增：攝影機架設補到 DC800、申請 microSD（Improvement Log A29）。

### 對主管 / 公司的建議（選填）
年中面談寫過的建議：
- 統整同仁的 AI 項目，避免重工。
- 增加 token 資源。

## 三、AI & Automation Log 對照（Rumi 6 筆）

| 列 | 日期 | Project | 狀態 | 對應年度表 |
|---|---|---|---|---|
| A3 | 08-17 | Camera Web UI 轉 API Test Cases | Doing / High | 23 |
| A6 | 08-28 | SynoCam 定版測試擴充 Model | Doing / High | 24 |
| A8 | 08-31 | AI 測試環境建立 > SynoMine | Doing / Medium | 26 |
| A18 | 08-28 | SynoCam to SynoCI | Done | 25 |
| A19 | 08-28 | Device Pack 的升級測試 auto test | Done | 22 |
| A21 | 08-28 | Synocam Hardware Reset | Done | 24 |

使用者可自行決定是否處理的事項（只是觀察，不會自動寫入）：
- A6 在 Log 中仍是 Doing。不過依週報，DC500Z、DC800 已交接 Hew & Hall 完成，可考慮改成 Done。
- Improvement Log 沒有 Rumi 的紀錄。週報 WK42～43 提到「績效考核 11/06 開始，更新 2026 工作流程改善項目」，可以考慮補登，例如 autotest 日常維護、與 DIT 排除 DVA 安裝問題。

## 四、使用者裁示（2026-11-16）

1. 分類與順序：照草稿排（3 Major、1 Minor、3 Tool、1 Leadership、1 Sharing）。
2. 「Autotest 本年度目標」文件：用 synoagentcli 重試，`auth --force --host office` 後 export（xlsx／md）與 `drive get` 仍回 1003（get file infomation failed），判斷是沒有分享給這個帳號。改以 2026 年中面談的目標為準。
3. DSM 7.5 Checklist 轉自動化先鋒：不列。
4. HRM：只要可貼上的文字（`2026-annual-hrm.md`），分數自己填。
5. 年中面談文件 https://office.synology.com/oo/r/1944DIBEMxUZ4lacXe02y6ydVK3vRzvU 加入整理：21、24、26 列補上年中面談列的項目（Claude 協助驗證、synocamlib / synowebapi 延伸 #2222 #2294、skill 分類與效能工具），使用者確認後寫入線上年度表；HRM A 段改成逐項回應 2025 主管回饋，B／C／D 段補年中面談項目。
6. 2026-11-18 排版：參考 Daphne / Kathy 的格式，把線上表 C18:D26 改成多行排版，文字與連結不變。
   - Contribution：標題一行，空一行，接「1. 2. 3.」分段，子項縮排 4 格並以「- 」開頭。
   - Reference：每組先寫「標籤」一行，下一行是縮排的「- 連結」，組與組之間空一行。
   - 寫入後比對整張分頁，只有這 18 格有變動。
   - 上方表格保留單行版的內容，供對照。
