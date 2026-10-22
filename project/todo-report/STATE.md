# STATE

## 目前進度

- 2026-10-22：專案建立。用 synoagentcli 匯出線上 weekly report（WK01～WK41），WK41 段落存為 `reports/2026-WK41.md` 當基準；下方待辦由 WK41 的 Ongoing Task 整理而來。

## 待辦

依線上 weekly report 的 Ongoing Task 分組；細節與連結見 `reports/2026-WK41.md`。

- SVS
  - SVS 9.3.1 + DP 6.3.2（預定完成日 10/20）：DP remote 優先、bug 有空先處理、升級測試
  - 留意會議記錄有沒有 DP 相關事件
- SRM
  - Android VPN plus app：等上架、手機 rolling 到後檢查
  - Android DS router app：checklist / submit 已送出
  - VPN plus server：看 bug、升級測試
  - iOS VPN plus app & DS router app
  - 同仁家用 mesh 環境問題協助（預定完成日 TBD）
- Autotest
  - SynoCam hardware reset：把 RD 提供的預設值程式碼／預設值 tree 整理進 script
  - SynoCam UI autotest：確認多攝影機套用同一套測項（Working）；code review — Hew（SynoCam UI autotest）、AQ（Synocamlib / Synowebapi，Pending）
  - SynoCam 定版測試 to 新版 synocamlib：新增機型已交接 Hew & Hall（DC500Z、DC800 Done）
- Future Plan：嘗試改用 SQA，取代舊版 jenkins

若待辦項目變多、或單一項目內容變長，改把該項目移到 `items/`（見 `items/README.md`），這裡只留索引。

## Blockers

- （尚無）
