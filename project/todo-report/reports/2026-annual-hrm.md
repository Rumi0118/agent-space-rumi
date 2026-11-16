# 2026 HRM 自評草稿（Rumi Lu）——依 HRM 表格欄位逐格整理

建立：2026-11-16。依 HRM 表格欄位順序逐格整理。
- 「建議分數」只是參考，請自行決定。
- 「補充說明」可直接貼進 Supplementary note。

事證來源：
- 週報 WK01～WK44
- 年度表 SNQ 分頁第 18～26 列（2026-11-16 已寫入）
- 年中面談文件 https://office.synology.com/oo/r/1944DIBEMxUZ4lacXe02y6ydVK3vRzvU

建議分數的原則：
- 有具體成果、主管曾肯定的項目給 5。
- 有做但不突出的給 4。
- 今年較少參與的給 3，並在說明裡寫出下一步，不硬湊。

連結提醒：HRM 要求主管打得開連結，Review 期間也不能刪改連結內容。個人 git repo（rumilu/claude-skills）請先確認主管有權限。

---

## A. Core / Functional Competencies（25）

### 1. 日常出勤

遵守公司彈性工時與假勤規範，無不實補登、濫用病假、缺勤、曠職等之情形。

- 建議分數：5（無違規以 5 分計）
- 補充說明：
  > 本年度遵守公司彈性工時與假勤規範，請假皆事先依流程申請，無不實補登、濫用病假、缺勤或曠職等情形。

### 2. 溝通協調：依對象調整表達、有條理傳達並確認理解

- 建議分數：4
- 補充說明：
  > 每週以週報條列各項工作進度與預定完成日，時程異動即時更新，讓主管與同仁掌握狀態。AI 協作環境依同仁程度拆成三階段（agent-framework / agent-knowledge / agent-workspace），以教學投影片與 wiki 說明，方便不同背景的同仁上手。
  > 週報 https://office.synology.com/oo/r/16StZhR6bze5j8VLapZFkjvJqkWwPDil
  > AI 協作五階段 https://office.synology.com/oo/r/19QTzTNNz2DBcv1TPEFC35M3VW9hasnH

### 3. 溝通協調：專注聆聽、正確解讀，釐清歧異以達成共識

- 建議分數：4
- 補充說明：
  > 推動 SynoCam to SynoCI 時與 AAQ 多次討論架構，彙整會議記錄、釐清需求後於 Q1 協力完成。DP 升級測試與 UI autotest 的 code review 意見逐條回應並修正，與 reviewer 對齊測試邏輯。
  > SynoCI 申請書 https://office.synology.com/oo/r/1361tx9Rm8jGhUjb0rvYTmmWl7Oz4XSp

### 4. 團隊合作：尊重不同意見，以團隊目標為優先

- 建議分數：4
- 補充說明：
  > 自動化測項主動請 Shou、Hew、Ray 進行 test logic 與 code review，採納意見調整測項。Release 時程因大佈建測試延後時，配合團隊決定調整自己的測試與自動化排程。

### 5. 團隊合作：盡責完成分內任務，需要時主動提供協助

- 建議分數：5
- 補充說明：
  > 負責的 Surveillance / Device Pack 與 SRM 系列 release 都完整走過 bug verify、升級測試、release note review、上架後檢查並依時程完成。另外主動協助：DC800 批量測試為 RD 架設環境、DP remote 問題優先處理、協助同仁排除家用 mesh 環境問題（更換 CAP RT6600ax），並把 DC500Z / DC800 定版測試順利交接給 Hew & Hall。

### 6. 團隊合作：分享經驗或資訊，帶動正向氛圍

- 建議分數：5
- 補充說明：
  > 建立 AI 協作環境（SynoMine），整理 skill 分類與 README、Skill wiki、教學投影片，分享給組內。擔任 Auto 定期會議 Host，每月彙整各組自動化進度，促進經驗交流。
  > Skill wiki http://wiki.synology.qc/doku.php?id=ai_%E4%BD%BF%E7%94%A8%E7%AD%86%E8%A8%98:skill_%E8%A8%AD%E8%A8%88
  > Auto 會議 https://office.synology.com/oo/r/16XFPdwQk3aBKsamjabk8Ax10LFyLFUU

### 7. 適變能力：面對變化保持鎮定，了解原因，視為學習機會

- 建議分數：4
- 補充說明：
  > 團隊轉向 AI 應用時，主動把 Claude 導入測試工作，把 SynoCam Web UI 測試轉成 API autotest。SynoCam 定版測試配合 synocamlib 改版，整套改寫並擴充機型。Release 時程多次調整（如 SVS 9.3.1 Release 延到 11/24）時，先了解延期原因再重排測試計畫。

### 8. 適變能力：主動蒐集新資訊，調適工作方式

- 建議分數：5
- 補充說明：
  > 主動研究 Claude 官方 skill 分類與設計方式，整理成 skill 官方分類解說。另外學習 SynoCI 架構、camera api、DS webapi，把這些知識整理成 skill 讓 AI 可沿用，並依此調整自己的測試與開發流程。

### 9. 顧客導向：主動了解顧客需求並即時回應

- 建議分數：4
- 補充說明：
  > DP remote 問題列為優先處理。攝影機批量測試依 RD 需求架設環境並提供 7 天測試資料。協助 Domotz 檢查、PAM AI tag、DP 6.3.1 ACTi https 連線等問題，即時回應需求方。

### 10. 顧客導向：行動前考量對顧客的影響，主動提供資訊

- 建議分數：4
- 補充說明：
  > 每個 release 都做升級測試、release note review 與上架後檢查，確認使用者升級與使用不受影響。DP 升級測試新增最低 Surveillance 支援版本檢查（#2290、#2296），避免使用者裝到不相容的版本。

### 11. 跨團隊協作：共同決定達成方式、分擔責任

- 建議分數：5
- 補充說明：
  > 與 AAQ 共同完成 SynoCam to SynoCI，AAQ 一併把多產品測試對象納入 SynoCI。與 DIT 合作處理 release system 相依套件、架上版 cache，並排除 DVA 安裝 SVS 失敗。與 RD 合作 DC800 批量測試環境與 SNM-307 default param。
  > 功能細節補充 https://office.synology.com/oo/r/14B9dKdAgMAhpARRA9E4hKset1NCjiFY#tid=1

---

## B. Professional Skills（25）

### 1. 品質控制與功能測試，確保符合需求與規格

- 建議分數：5
- 補充說明：
  > 負責以下測試：
  > - Surveillance 9.3.0、DP 6.2.7～6.3.1 release。
  > - SRM 1.3.2 nano 1～3、VPN Plus server、Android VPN Plus / DS Router、TPS。
  > - DSM 7.4 網路套件 checklist。
  >
  > 皆依 checklist 完成功能測試。
  > SVS 時程 https://office.synology.com/oo/r/13xdcggllZU3IfRlSVuBk3AO6fLSsFIB#tid=6
  > SRM Release Checklist https://office.synology.com/oo/r/wn9eStqqmFhyi1wIOqL1lPYpT4B24ZlN#tid=10

### 2. 運用專業流程與工具，執行手動與自動化測試

- 建議分數：5
- 補充說明：
  > release 以手動 checklist 搭配自動化測試進行。DP 升級測試改由 Jenkins 觸發；SynoCam 定版測試以 synocamlib 執行，涵蓋 7 個機型；SynoCam UI autotest 44 個測項已上 SNQ Jenkins。
  > Jenkins Report http://synoci-report.synology.qc/UIReport/Index/SynoCam/SynoCam/synocam-web-ui-autotest/basic1792652338.118181

### 3. 制定、修改與執行測試計劃，善用 AI 提升效率，完整記錄結果

- 建議分數：5
- 補充說明：
  > 用 Claude 建立「checklist → testcase → code → 執行成功 → 回驗」流程，由 checklist 產出 SynoCI 測項：產出的測項 SynoCI code 比例 100%、可執行率 100%；建置後執行不耗 token。測試結果記錄在 Jenkins Report 與跨機型成果表。
  > 跨機型成果 https://office.synology.com/oo/r/17JNMVmDbnpc3c0Fcxs5mrI3KBAPzOul#tid=7

### 4. 驗收測試（Alpha / Beta），解決測試中發現的問題

- 建議分數：4
- 補充說明：
  > 參與 SVS 9.3.1 + DP 6.3.2 的 Bug Verification 2（大佈建測試、CMS checklist）與 Private Beta 階段。SRM 各產品依時程走 Verify、Checklist、Upgrade、Verify Milestone 到 Rolling Release。

### 5. 落實品保政策，建立與維護 Bug 追蹤機制

- 建議分數：4
- 補充說明：
  > 每週在週報追蹤 Bug Status（Assigned / Create / Verified / Re-do）。攝影機批量測試發現的問題都開單追蹤（如 DC500Z CAM-1764）；release 的 bug 逐張 verify。
  > DC500Z bug 紀錄 https://workplus.synology.inc/key/CAM/issues/1764

### 6. 開發流程改善方法與自動化測試軟體 / 腳本

- 建議分數：5
- 補充說明：
  > 完成以下自動化：
  > - DP 升級測試 autotest：每月 DP release 改由 Jenkins 觸發，大幅減少環境蒐集與建置人力。
  > - SynoCam 定版測試改用 synocamlib，並重構 python-synowebapi 攝影機能力資料架構。
  > - SynoCam Hardware Reset 維護 skill。
  > - SynoCam Web UI 轉 API autotest。
  >
  > 成果報告 https://office.synology.com/oo/r/17ON6hKffF89gH5bOYznKI75fkSdACvu#slide_id=e9f4HnXr2S
  > #2298 https://workplus.synology.inc/key/AUTO_TEST/issues/2298

### 7. 開發設計階段早期評估，降低後期風險

- 建議分數：3
- 補充說明：
  > 在自動化工具設計階段先盤點風險，例如 DP 升級測試加入最低支援版本檢查，避免後期誤裝。產品開發設計階段的早期評估今年參與較少，明年希望在新產品 spec review 階段就提出測試觀點。

### 8. 缺陷分析與 RD / 廠商協作改正

- 建議分數：4
- 補充說明：
  > DC500Z、DC800 批量測試整理 bug 紀錄並與 RD 協作改正。與 DIT 分析並排除 DVA 安裝 SVS 失敗的問題。與 RD 追蹤 SNM-307 default param 架構，作為 Hardware Reset 自動化的前置。
  > DC800 測試紀錄 https://office.synology.com/oo/r/17T5GxWkZs1ftFuS1nJrYJ0oXoSJjSx2#tid=1

### 9. 專案計畫與執行管理，調配資源，符合規格、品質、成本與時程

- 建議分數：4
- 補充說明：
  > 主導 SynoCam Web UI autotest 專案：
  > - 規劃四階段並設階段性結案驗收。
  > - 以 skill 讓成果可交接、執行不耗 token，控制 AI 成本。
  > - SynoCam 定版測試的 DC500Z、DC800 機型分配給 Hew & Hall 完成，讓擴充進度如期推進。

### 10. 變更管理，評估風險並把關發布

- 建議分數：3
- 補充說明：
  > 每週對照 PM 與 SRM 時程表追蹤 release 變更（如 Code Freeze 2 與 Release 延期），評估對測試範圍的影響並調整；上架後檢查把關發布品質。跨部門品質決策的主導經驗較少，是明年想加強的方向。

---

## C. Annual Goals / Project Tasks（40）——用「＋ Add goal item」新增 3 項

### Goal 1：協助各項 Release 與測試（DSM / SRM / SynoCam / DP）

- 建議分數：5
- 補充說明：
  > Surveillance / DP：Surveillance 9.3.0 與 DP 6.2.7～6.3.1 release 已完成；SVS 9.3.1 + DP 6.3.2 進行中，預計 11/24 Official Release。
  > SRM：已完成 1.3.2 nano 1～3、VPN Plus server（含 1.4.12）、Android VPN Plus / DS Router、TPS 1.3.4；VPN Plus 1.4.13、TPS 1.3.5、SRM nano4、iOS 兩支 app 進行中。
  > DSM 7.4：網路套件 checklist、ATS 升級測試、Epyc7003 / IcelakeD 定版測試。
  > 攝影機：DC500Z、DC800 批量測試。
  > SRM 時程 https://office.synology.com/oo/r/19kPh4Za5Blci7sAYoBMbmuAhr3SEqXb#tid=18

### Goal 2：Autotest 維護與執行

- 建議分數：5
- 補充說明：
  > DP 升級測試 autotest 已完成，每月 DP release 改由 Jenkins 觸發，並新增最低支援版本檢查。
  > SynoCam 定版測試改用新版 synocamlib，擴充到 7 個機型（BC800Z、BC/TC510、CC410W、DC400、FC600、DC500Z、DC800），另完成 synocamlib / synowebapi 延伸項目（#2222、#2294）。
  > 日常維護：SSH key / token 更新、SRM 擋版本修正。
  > Wiki http://wiki.synology.qc/doku.php?id=surveillance_devicepack_upgrade

### Goal 3：AI 運用（下半年目標）

- 建議分數：5
- 補充說明：
  > SynoCam Web UI 轉 API autotest：階段 1、2 共 44 個測項在 BC500 / BC800Z / DC400 / FC600 4 機全綠並上 SNQ Jenkins；11/10 起階段性結案驗收。
  > SynoCam Hardware Reset 維護 skill 已完成：AI 可增修攝影機設定檔並依新機型修改 script。
  > 另外做了幾個效能工具 skill：投影片建立避雷、QA wiki 編輯、桌面程式建立避雷。
  > Checklist https://office.synology.com/oo/r/17JNMVmDbnpc3c0Fcxs5mrI3KBAPzOul#tid=5

---

## D. Exceptional Contributions（10）——用「＋ Add goal item」新增 2～3 項

### 1. 建立 AI 協作環境 SynoMine，分享給組內

- 建議分數：5
- 補充說明：
  > 統整分類 Claude skill 並建立 README，整理 skill 官方分類解說。建立 SKILL、Command、LLM wiki、跨機 TODO / Project、QA mode / TDD 流程、Subagent 驗證，拆成三階段方便同仁上手，並以教學投影片與 Skill wiki 分享。
  > https://git.synology.inc/snq
  > agent-workspace 教學 https://office.synology.com/oo/r/1AAjlyn8UlUun61f2c7ygMqkPjXGWWDX

### 2. 跨 EG 推動 SynoCam to SynoCI

- 建議分數：5
- 補充說明：
  > 提出 Synology Camera 納入 SynoCI 架構申請，Q1 與 AAQ 協力完成。AAQ 一併把多產品測試對象納入 SynoCI，SynoCI 不再只限 DSM，其他產品也能沿用。
  > 2026 會議記錄 https://office.synology.com/oo/r/13itrLkpaJj73cKp3sxdyaMDNo8u2qJ0

### 3. DP 升級測試自動化，每月 release 人力大幅下降

- 建議分數：5
- 補充說明：
  > 每月 DP release 的升級測試原本需人工蒐集與建置環境，改由 Jenkins 觸發後大幅節省人力，並由 Shou、Hew、Ray review 確保測試邏輯正確。
  > #2285 https://workplus.synology.inc/key/AUTO_TEST/issues/2285

---

## E. General Comments and Feedback（不計分）

### 1. Peer Review（從以下 4 位挑 3 位）

**Shou**
> 今年在 DP upgrade test 的 test logic 與 SynoCam UI autotest 的 checklist 對照上，都幫忙做了仔細的 review，讓測項邏輯更完整。也主動把自己負責的 synocam bug 驗證自動化，是組內推動自動化的好榜樣。

**Hew**
> 協助 DP upgrade test 與 UI autotest 的 code review，提出的意見很具體。也順利承接 DC500Z / DC800 的定版測試機型，交接過程溝通清楚、完成度高。

**Hall**
> 順利承接 DC500Z / DC800 機型，並完成 synocamlib 定版測試的 code review。另外主動架設 skill-marketplace，方便組內共用 AI skill，對團隊 AI 推廣很有幫助。

**Ray**
> 協助 DP upgrade test 的 code review，並擴增 SynoCam 定版測試環境：把攝影機架設補到 DC800，也申請了 microSD，讓自動化測試能涵蓋更多機型與情境。

### Suggestions for your manager / the company

> 1. 建議統整同仁的 AI 項目，建立共用清單，避免各組重工，也方便互相沿用 skill。
> 2. 建議增加 token 資源，讓 AI 協作能在更多專案上穩定使用。
