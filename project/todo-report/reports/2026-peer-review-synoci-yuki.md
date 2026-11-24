# Peer Review 參考資料：Rumi 在 SynoCam to SynoCI 合作中的工作

> 用途：Yuki Chen 幫 Rumi（rumilu）填寫 peer review 時參考
> 整理：Rumi｜2026-11-24
> 來源：DM（chat 36755）、專案頻道（channel 353735）、2025／2026 會議記錄、python-synocamlib commit 紀錄
> 已排除所有帳號密碼與環境登入資訊。

---

## 一、背景

SynoCam to SynoCI（2025/06 ~ 2026/02）的開發幾乎都由 Yuki 完成，包括 `python-synocamlib`、範例專案、SynoCI 底層與 synoci-report 重構。Rumi 是 SNQ 端的窗口，負責協助：整理需求、找 RD 問問題、提供環境、安排會議。

交付後，Rumi 用這套 lib 寫 SNQ 的測試，送 MR 給 Yuki review。這段往來最能反映 Rumi 寫 code、接受 review 的狀況，所以放在最前面。

---

## 二、Rumi 寫 code、Yuki review（重點）

### 1. 定版測試搬上 SynoCI（2025-05）
- Yuki 準備範例 branch `snq_synocam_example`，說明 SynoCI 參數（`--ds_version_extra onweb.latest`、`setup_ds.expect_ds_version`），並附上 CI 說明文件。
- Yuki 也提醒：對 DS 的操作如果不能讓多台 cam 同時做，要加 semaphore。
- Rumi 照說明修改 synocam-release-test，05-14 把結果更新到 AUTO_TEST#2255。

### 2. Yuki 檢視 SNQ 既有測試 code（2025-09-24）
- Yuki 看了 SNQ 既有的 release-test code，在頻道要求開會討論。她指出三個問題：
  - 底層預設 retry 5 次，會掩蓋 random fail。
  - API 不檢查成功與否。
  - 每支 API 都重新登入。
- 討論後，這三點成為新 lib 的設計方向。

### 3. python-synowebapi MR 1363（2026-04-02）
- Rumi 把舊 MR（1232）關掉，重開成 MR 1363。
- Yuki 先問 Rumi 急不急；Rumi 說不急。Yuki 當天就 review 完並 merge。
- Rumi 刪舊 branch 時被 server hook 擋下，由 Yuki 幫忙刪除。
- merge 後，Rumi 在線上環境實際跑過，確認結果正常。

### 4. 定版測試改用新 lib：synocamlib MR4、synowebapi MR1371（2026-04-29 ~ 05-26）
| 日期 | 往來 |
| --- | --- |
| 04-29 | Rumi 改寫到一段落，在頻道問 Yuki 能否幫忙 review 新加進 synowebapi／synocamlib 的功能 |
| 05-06 | Yuki 先問期限，Rumi 說沒有硬性期限。Yuki 看過大邏輯後，在 commit 討論串留了要確認的點，並建議「先開 MR，只有 commit 的話後續異動不好看」，Rumi 隨即開 MR |
| 05-13 | Yuki 請 Rumi 過去，當面解釋 synocamlib 的建議內容與理由。SVS 部分她只看介面設計，並提醒 API／deploy 用法要另外找人 review |
| 05-15 | Yuki 說明：照建議改、不需要討論的 comment，不必逐條回覆，她會對照新 commit；想討論的再回 |
| 05-18 | Rumi 遇到 BC500「Camera has not been activated yet」，Yuki 找出原因，Rumi 把注意事項補進 README，Yuki 確認 OK |
| 05-19 | Rumi 遇到 MR 需要 rebase，Yuki 指導處理 |
| 05-22 | Yuki 先確認 Rumi 跑過沒問題才 merge。她提醒 synowebapi 要評估是否進其他 branch，兩人討論後決定 cherry-pick 到 DSM 7.3／7.4 |
| 05-25 | cherry-pick 合入，Rumi 用合入後的版本在本地跑過，確認 OK |
| 05-26 | 7.3／7.4 分支馬上派上用場。Rumi 另外發現一筆舊 commit（`ddc5007`）也要 cherry-pick，Yuki 協助處理 |

結果：python-synocamlib `c47fc50`（#2294，14 檔、+1050），synowebapi MR1371 進 master、7.3 和 7.4。

### 5. Rumi 這邊的做法（可供評語參考）
- 主動請 review、開 MR，並說清楚期限的彈性，不催 reviewer。
- 照建議修改設計（SVS 介面、MR 流程）。
- merge 前先自己跑過；merge 和 cherry-pick 後再跑一次確認。
- 把 debug 結果寫進 README，留給後面的人參考。
- 也有不熟的地方，例如 rebase 怎麼做、cherry-pick 要點哪個 commit，都是請 Yuki 指導。

### 6. 其他技術協助（2026-08-27 ~ 31）
- report 存不進 DB：Yuki 告訴 Rumi 要用 `--db_suite_type DEVICE`，Rumi 當天設定完成。
- 舊版 Jenkins 寄不出信：Yuki 追到原因是版本太舊，寫了寄信 script 放進 python-synociutil/mail，並設定 sendmail 白名單。Rumi 負責套用到 SNQ 的 Jenkins，並確認收得到信。

---

## 三、Rumi review Yuki 的 code

| 項目 | 日期 | Rumi 的角色 |
| --- | --- | --- |
| python-synosrmdeploy MR5（配合 SynoCI 底層異動） | 2026-01-07 | review 並 approve；Yuki 主動說可以當面解釋 |
| python-synosrmwebapi MR7、MR8（Yuki 發現的 module 版本問題） | 2026-01-07 | 依 Yuki 指示 merge，之後在 SRM 環境跑過 |
| python-synocamlib 主體 `dc8ae46`（#2275）→ MR!1 | 2026-01-28/29 review 會議 | 三位 reviewer 之一（另兩位是 Ray、Hew） |
| python-synocamlib README MR!2、MR!3 | 2026-03-25/26 | review、approve |

---

## 四、窗口與協助工作（2025/06 ~ 2026/01）

- 會議：預約每週五固定會議；沒有議題就提前取消；會後把結論整理進會議記錄，11-14 起把「有結論」與「處理中」分開寫。
- 需求整理：
  - 07-23~25 整理三種介面（WebUI／SVS／C2）的可設定項目表。
  - 08-21 依 Yuki 要求整理攝影機類型與特殊硬體表，RD 協助填寫。
- 問 RD：
  - 08-14 把 Yuki 問的 API 分層問題，從負責人一路問到 RD，當天回覆。
  - 11-07 把要問 RD 的 5 個問題寫成可以直接轉貼的敘述。
- 環境：08-12 提供開發環境；文件權限問題當天開好。

---

## 五、交付後的延續

- 交付後，Rumi 在 python-synocamlib 有 7 筆 commit：
  - #2294 定版測試。
  - #2309 Web UI autotest、相容性修正。
  - #2324 升級檢查。
- 其中 #2309、#2324 的 reviewer 是 Hew、shouhung 等人，不是 Yuki。
- 成果：
  - [SynoCam Web UI autotest report](http://synoci-report.synology.qc/UIReport/Index/SynoCam/SynoCam/synocam-web-ui-autotest/basic1792652338.118181)
  - [Web UI 轉 API 簡報](https://office.synology.com/oo/r/19WpzzwXVbxm37UOf7ZaVRcAXgGhUBFs)
  - [定版測試成效簡報](https://office.synology.com/oo/r/12a9YxDinqauw22LM4xQDZ1Clv4WOFIL#slide_id=e9f4HnXr2S)

---

## 六、問卷可參考的面向

| 面向 | 可引用的事實 |
| --- | --- |
| 寫 code／接受 review | 主動請 review、開 MR、照建議修改設計、merge 前後都實際跑過驗證、把 debug 結果補進 README |
| 溝通 | 期限說清楚、不催 reviewer；不熟的 git 操作會直接問 |
| 協助角色 | 整理會議與需求表、代問 RD、提供環境 |
| 延續 | 交付後持續用 lib 開發並送 MR |

### 合作中 Yuki 提過的建議（可填在「建議」欄）
- 2025-09：SNQ 既有測試 code 的 retry、成功檢查、登入方式需要改善。
- 2025-11-14：會議結論漏了「BC800Z API 與其他機型不一致」這個待確認項目。
- 2026-05：
  - 用 MR 而不是只有 commit。
  - SVS 介面設計的調整。
  - API／deploy 用法要找熟 DS 的人 review。

---

## 七、連結清單

### 對話
- DM（Rumi ↔ Yuki）：https://chat.synology.com/#/app/chat/36755
- 專案頻道：https://chat.synology.com/#/app/team/channels/353735

### Review 往來（MR／commit）
- [python-synowebapi MR 1363](https://git.synology.inc/synology/python-synowebapi/-/merge_requests/1363)
- [python-synocamlib MR 4](https://git.synology.inc/synology/python-synocamlib/-/merge_requests/4)
- [python-synowebapi MR 1371](https://git.synology.inc/synology/python-synowebapi/-/merge_requests/1371)
- [python-synocamlib commit f366ca2（05-06 commit 討論串）](https://git.synology.inc/synology/python-synocamlib/-/commit/f366ca2c5617d84f73977dd23eaa1953c463fc5f)
- [python-synosrmdeploy MR 5](https://git.synology.inc/synology/python-synosrmdeploy/-/merge_requests/5)
- [python-synosrmwebapi MR 7](https://git.synology.inc/synology/python-synosrmwebapi/-/merge_requests/7)／[MR 8](https://git.synology.inc/synology/python-synosrmwebapi/-/merge_requests/8)
- [python-synocamlib MR 2](https://git.synology.inc/synology/python-synocamlib/-/merge_requests/2)／[MR 3](https://git.synology.inc/synology/python-synocamlib/-/merge_requests/3)
- [python-synocamlib commits](https://git.synology.inc/synology/python-synocamlib/-/commits/master?ref_type=heads)

### 文件
- [2026 會議記錄](https://office.synology.com/oo/r/16XFPdwQk3aBKsamjabk8Ax10LFyLFUU#heading_id=MSOFFICE_HEADING_0)
- [2025 會議記錄（完整）](https://office.synology.com/oo/r/13itrLkpaJj73cKp3sxdyaMDNo8u2qJ0#heading_id=sfh9azlDqG)
- [申請書](https://office.synology.com/oo/r/1361tx9Rm8jGhUjb0rvYTmmWl7Oz4XSp)
- [功能和 api 整理表格](https://office.synology.com/oo/r/14B9dKdAgMAhpARRA9E4hKset1NCjiFY#tid=2)／[類型與特殊硬體](https://office.synology.com/oo/r/14B9dKdAgMAhpARRA9E4hKset1NCjiFY#tid=3)
- [AUTO_TEST#2255](https://workplus.synology.inc/key/AUTO_TEST/issues/2255)

---

## 八、資料限制

- MR 裡的 comment 原文沒有收錄（需要 GitLab token）；本頁的 review 往來是依 DM 對話與 commit 紀錄整理，細節請點上方 MR 連結。
