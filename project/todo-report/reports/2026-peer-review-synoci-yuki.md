# Peer Review 素材：Rumi 在 SynoCam to SynoCI 合作中的工作

> 用途：Yuki Chen 幫 Rumi（rumilu）填寫 peer review 問卷時參考
> 整理：Rumi｜2026-11-24
> 來源：python-synocamlib／python-synowebapi 的 git 紀錄、DM（chat 36755）、專案頻道（channel 353735）、2025／2026 會議記錄
> 已排除所有帳號密碼與環境登入資訊。

---

## 一、背景

SynoCam to SynoCI（2025/06 ~ 2026/02）的開發幾乎都由 Yuki 完成，包括 `python-synocamlib`、範例專案、SynoCI 底層與 synoci-report 重構。Rumi 是 SNQ 端的窗口，負責協助。

交付後，SNQ 用這套 lib 寫自己的測試，Rumi 寫的 code 送 Yuki review。下面依實際改動整理。

---

## 二、Rumi 寫、Yuki review 的 code

| 時間 | 項目 | 實際內容 |
| --- | --- | --- |
| 2025-05 | synocam-release-test 搬上 SynoCI（AUTO_TEST#2255） | 照 Yuki 的範例 branch 修改既有定版測試，改在 SynoCI 上跑 |
| 2026-04 | python-synowebapi #2222（MR 1363，`ddc5007`，+449） | Surveillance Station camera API：移動偵測設定 `camera_set_md`、IVA 智慧分析設定 `camera_list_IVA`／`camera_save_IVA` |
| 2026-05 | python-synowebapi #2222（MR 1371，8 檔、+1183） | 從 Surveillance AutoTest 移植：攝影機精靈 API（把攝影機加進 DS）、SynoCam API、攝影機狀態物件（是否正常、是否處於轉換中）、機型資訊（是否 Wi-Fi／魚眼、首版與最新版韌體、最低 SVS 版本、預設串流設定）。進 master，並 cherry-pick 到 DSM 7.3、7.4 |
| 2026-05 | python-synocamlib #2294（MR 4，`c47fc50`，14 檔、+1050） | 定版測試改用新 lib 所需的功能（見下） |

### python-synocamlib #2294 的內容
- webapi：錄影設定與 SD 卡操作（格式化、掛載、卸載）、事件設定、DVA 設定。
- deploy／攝影機端：SD 卡狀態查詢與等待掛載完成。
- deploy／SVS 端：
  - 透過 SVS 新增、啟用、刪除攝影機。
  - 韌體升級：上傳韌體到 NAS、從 SVS 升級、從 synofiles 或 release system 取韌體升級。
  - 檢查錄影 FPS。
- 共用：在 deploy 物件加上 DS、SVS 攝影機、cam id 與對 DS 下 SSH 指令的存取。
- README：補上「攝影機還沒 active 時不能用 svs obj」的限制（review 期間遇到 BC500 未啟用問題後補的）。
- 加上 `mypy.ini`，照 Yuki 的要求開始寫 typing。

### review 後依建議做的修改
- 從只有 commit 改成開 MR，方便看後續異動。
- 調整 SVS 部分的介面設計；API／deploy 用法另外找熟 DS 的人看。
- merge 前先實測；merge 及 cherry-pick 到 7.3、7.4 後再測一次。

---

## 三、Rumi review Yuki 的 code

| 項目 | 時間 | Rumi 的角色 |
| --- | --- | --- |
| python-synocamlib 主體 `dc8ae46`（#2275，webapi 與 deploy）→ MR!1 | 2026-01-28/29 | review 會議的三位 reviewer 之一（另兩位是 Ray、Hew） |
| python-synosrmdeploy MR5（配合 SynoCI 底層異動） | 2026-01-07 | review 並 approve |
| python-synosrmwebapi MR7、MR8（module 版本問題） | 2026-01-07 | merge 後在 SRM 環境跑過 |
| python-synocamlib README MR!2、MR!3 | 2026-03-25/26 | review、approve |

---

## 四、協助工作（2025/06 ~ 2026/01）

- 預約並主持每週五的固定會議，會後整理會議記錄。
- 整理需求表：三種介面（WebUI／SVS／C2）可設定的項目、攝影機類型與特殊硬體。
- 把 Yuki 的問題轉給 Camera RD 並帶回答案（API 分層、platform 欄位、build 參數等）。
- 提供開發用的攝影機與 NAS 環境。

---

## 五、交付後的延續（非 Yuki review）

- python-synocamlib #2309：SynoCam Web UI autotest 需要的功能（安全性、影像、UI capability、系統設定等，+1251），以及 DC400／BC500 相容性修正。reviewer 是 Ray、Hew、shouhung。
- python-synocamlib #2324：升級檢查功能。reviewer 是 shouhung。
- python-synowebapi #2298：FC600、DC400 的支援。reviewer 是 Ray、Hew、shouhung。
- 成果：
  - [SynoCam Web UI autotest report](http://synoci-report.synology.qc/UIReport/Index/SynoCam/SynoCam/synocam-web-ui-autotest/basic1792652338.118181)
  - [Web UI 轉 API 簡報](https://office.synology.com/oo/r/19WpzzwXVbxm37UOf7ZaVRcAXgGhUBFs)
  - [定版測試成效簡報](https://office.synology.com/oo/r/12a9YxDinqauw22LM4xQDZ1Clv4WOFIL#slide_id=e9f4HnXr2S)

---

## 六、問卷可參考的面向

| 面向 | 可引用的事實 |
| --- | --- |
| 技術產出 | synowebapi 新增 SVS 攝影機 API 與機型資訊（+1632），synocamlib 新增定版測試所需功能（+1050），定版測試改用新 lib |
| 接受 review | 照建議改開 MR、調整介面設計、補 README；merge 前後都實測 |
| 協助角色 | 整理會議與需求表、代問 RD、提供環境；參與 synocamlib 主體的 review |
| 延續 | 交付後持續用 lib 開發 Web UI autotest、升級檢查 |

### Yuki 提過的建議（可填在「建議」欄）
- 2025-09：SNQ 既有測試 code 底層預設 retry 5 次會掩蓋 random fail、API 不檢查成功與否、每支 API 都重新登入。
- 2025-11-14：會議結論漏了「BC800Z API 與其他機型不一致」這個待確認項目。
- 2026-05：改動用 MR 而不是只有 commit；API／deploy 用法要找熟 DS 的人 review；開始寫 typing。

---

## 七、連結清單

### Code
- [python-synowebapi MR 1363](https://git.synology.inc/synology/python-synowebapi/-/merge_requests/1363)
- [python-synowebapi MR 1371](https://git.synology.inc/synology/python-synowebapi/-/merge_requests/1371)
- [python-synocamlib MR 4](https://git.synology.inc/synology/python-synocamlib/-/merge_requests/4)
- [python-synocamlib commits](https://git.synology.inc/synology/python-synocamlib/-/commits/master?ref_type=heads)
- [python-synosrmdeploy MR 5](https://git.synology.inc/synology/python-synosrmdeploy/-/merge_requests/5)
- [python-synosrmwebapi MR 7](https://git.synology.inc/synology/python-synosrmwebapi/-/merge_requests/7)／[MR 8](https://git.synology.inc/synology/python-synosrmwebapi/-/merge_requests/8)
- [python-synocamlib MR 2](https://git.synology.inc/synology/python-synocamlib/-/merge_requests/2)／[MR 3](https://git.synology.inc/synology/python-synocamlib/-/merge_requests/3)

### 對話與文件
- DM（Rumi ↔ Yuki）：https://chat.synology.com/#/app/chat/36755
- 專案頻道：https://chat.synology.com/#/app/team/channels/353735
- [2026 會議記錄](https://office.synology.com/oo/r/16XFPdwQk3aBKsamjabk8Ax10LFyLFUU#heading_id=MSOFFICE_HEADING_0)
- [2025 會議記錄（完整）](https://office.synology.com/oo/r/13itrLkpaJj73cKp3sxdyaMDNo8u2qJ0#heading_id=sfh9azlDqG)
- [申請書](https://office.synology.com/oo/r/1361tx9Rm8jGhUjb0rvYTmmWl7Oz4XSp)
- [功能和 api 整理表格](https://office.synology.com/oo/r/14B9dKdAgMAhpARRA9E4hKset1NCjiFY#tid=2)／[類型與特殊硬體](https://office.synology.com/oo/r/14B9dKdAgMAhpARRA9E4hKset1NCjiFY#tid=3)
- [AUTO_TEST#2255](https://workplus.synology.inc/key/AUTO_TEST/issues/2255)

---

## 八、資料限制

- MR 裡的 comment 原文沒有收錄（需要 GitLab token）；改動內容依 git 紀錄（commit 訊息、異動檔案與新增函式）整理。
