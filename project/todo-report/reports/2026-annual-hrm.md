# 2026 HRM 自評：可直接貼上的文字（Rumi Lu）

建立：2026-11-16。分數請自行填寫。以下每段複製後可直接貼進 HRM 對應欄位。
事證都整理自週報 WK01～WK44、年度表 SNQ 分頁第 18～26 列（已於 2026-11-16 寫入），以及年中面談文件 https://office.synology.com/oo/r/1944DIBEMxUZ4lacXe02y6ydVK3vRzvU（2026 書面記錄與主管回饋、2025 年中 HS 回饋）。

---

## A. 核心 / 職能

今年針對 2025 年主管回饋的「溝通回報的主動性、任務完整度（關連 issue、文件更新）、交辦事項的跟進、測項細心度」逐項改善：
1. 主動回報：全年每週更新週報，每個項目都標注預定完成日與目前進度；每週主動對照 SVS PM 時程表與 SRM 時程表，時程有異動就同步更新，主管不必另外追問。
2. 任務完整度：每個 release 都完整走過 bug verify、升級測試、release note review、上架後檢查。每項工作都附上關連的 issue、wiki、報告連結，例如 DP 升級測試 wiki、成果報告，以及 SynoCam UI autotest 的 QA wiki 頁。
3. 交辦事項跟進：擔任 Auto 定期會議 Host，每月彙整各組自動化進度並追蹤會後事項；SNQ 週會指派的上架後檢查等事項都依時程完成並回報。
4. 測項細心度：SynoCam UI autotest 建立「checklist → testcase → code → 執行成功 → 回驗」的流程，並請同仁對照 checklist review；被排除的測項逐一蒐證、修復，不直接略過。
2026 年中面談時，主管肯定「AI／自動化」與「工作條理分明」是今年的亮點，下半年持續保持。

## B. 專業技能

1. 自動化：開發與維護 SynoCI、SQA、python-synowebapi、synocamlib。完成 Device Pack 升級測試 autotest，並把 SynoCam 定版測試擴充到 7 個機型。
2. AI 運用：設計 Claude skill 與 AI 協作環境（SynoMine），把 SynoCam Web UI checklist 轉成 SynoCI API 測項。產出的測項 SynoCI code 比例 100%、可執行率 100%，執行時不耗 token。
   - 效能工具 skill：投影片建立避雷、QA wiki 編輯、桌面程式建立避雷。
   - 小工具：自動 allow 與 permission 管理、定時送訊息、查剩餘 token。
   - 用 Claude 協助 camera-integration-system 驗證、DP 新攝影機驗證。
3. 跨組合作：
   - 與 AAQ 合作推動 SynoCI。
   - 與 DIT 處理 release system 相依套件與架上版 cache，並排除 DVA 安裝 SVS 失敗的問題。
   - 為 RD 架設 DC800 批量測試環境，並追蹤 SNM-307。
4. 上過 Typing 課程，提升文件與程式撰寫效率。

## C. 年度目標 / 專案任務

對照 2026 年中面談訂的目標：
1. 重點工作 1「協助各項 Release 與測試（DSM / SRM / SynoCam / DP）」：
   - Surveillance 9.3.0 與 DP 6.2.7～6.3.1 release 已完成，SVS 9.3.1 + DP 6.3.2 進行中，預計 11/24 Official Release。
   - SRM 已完成 1.3.2 nano 1～3、VPN Plus server（含 1.4.12）、Android VPN Plus / DS Router、TPS 1.3.4。VPN Plus 1.4.13、TPS 1.3.5、SRM nano4、iOS 兩支 app 進行中。
   - 另外負責 DSM 7.4 網路套件 checklist、ATS 升級測試、Epyc7003 / IcelakeD 定版測試，以及 DC500Z、DC800 攝影機批量測試。
2. 重點工作 2「Autotest 維護與執行」：
   - Device Pack 升級測試 autotest 已完成，每月 DP release 改由 Jenkins 觸發，大幅減少環境蒐集與建置的人力；另外新增最低支援版本檢查。
   - SynoCam 定版測試改用新版 synocamlib，擴充到 BC800Z、BC/TC510、CC410W、DC400、FC600、DC500Z、DC800 共 7 個機型。
   - synocamlib / synowebapi 延伸項目（AUTO_TEST Bug#2222、#2294）。
   - 日常維護：更新 SSH key / token、修正 SRM 擋版本問題。
3. 下半年目標「AI 運用」：
   - SynoCam Web UI 轉 API autotest：階段 1、2 共 44 個測項在 4 個機型全綠，已上 SNQ Jenkins；11/10 起進行階段性結案驗收。
   - SynoCam Hardware Reset 維護 skill 已完成：AI 能增修攝影機設定檔，並依新攝影機的功能差異修改 script。
   - 建立 AI 協作環境 SynoMine，並分享給組內。

## D. 特殊貢獻

1. 統整分類 Claude skill 並建立 README，整理 skill 官方分類解說與 Skill wiki；在此基礎上建立 AI 協作環境 SynoMine，內容包括 SKILL、Command、LLM wiki、跨機 TODO / Project、QA mode / TDD 流程、Subagent 驗證，並拆成三階段方便同仁上手。教學投影片與 Skill wiki 已分享給組內。
2. 跨 EG 推動 SynoCam to SynoCI：提出把 Synology Camera 納入 SynoCI 架構的申請，Q1 與 AAQ 協力完成。AAQ 也一併把多產品測試對象納入 SynoCI，SynoCI 因此不再只限於 DSM。
3. Device Pack 升級測試自動化後，每月 DP release 需要的環境建置人力大幅下降。

## E. Peer Review（從以下 4 位挑 3 位貼上）

**Shou**
今年在 DP upgrade test 的 test logic 與 SynoCam UI autotest 的 checklist 對照上，都幫忙做了仔細的 review，讓測項邏輯更完整。也主動把自己負責的 synocam bug 驗證自動化，是組內推動自動化的好榜樣。

**Hew**
協助 DP upgrade test 與 UI autotest 的 code review，提出的意見很具體。也順利承接 DC500Z / DC800 的定版測試機型，交接過程溝通清楚、完成度高。

**Hall**
順利承接 DC500Z / DC800 機型，並完成 synocamlib 定版測試的 code review。另外主動架設 skill-marketplace，方便組內共用 AI skill，對團隊 AI 推廣很有幫助。

**Ray**
協助 DP upgrade test 的 code review，並擴增 SynoCam 定版測試環境：把攝影機架設補到 DC800，也申請了 microSD，讓自動化測試能涵蓋更多機型與情境。

## 對主管 / 公司的建議（選填）

1. 建議統整同仁的 AI 項目，建立共用清單，避免各組重工，也方便互相沿用 skill。
2. 建議增加 token 資源，讓 AI 協作能在更多專案上穩定使用。
