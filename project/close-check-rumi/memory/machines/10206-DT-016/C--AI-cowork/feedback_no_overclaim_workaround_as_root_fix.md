---
name: feedback-no-overclaim-workaround-as-root-fix
description: 加 retry/重試包裝這類容錯手法只是 workaround，回報時不能用「root-caused」「fix-applied」等字眼讓它聽起來像已解決根因
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 8061fbb8-f44b-42ef-b98d-5a28a7fc8e02
  modified: 2026-09-24T03:19:41.617Z
---

回報修法時，用詞要跟實際解決層級一致：加 retry wrapper（或任何容錯/重試/降級手法）只是讓測試撐過症狀，**沒有解決症狀的成因本身**（例如連線為什麼會斷）。不能用「root-caused」「已解決」「fix-applied」這類字眼描述這類 workaround，即使使用者已核准套用。

**Why**：在 SynoCam FC600 test_0001 連線層瞬斷調查中，把「幫 upgrade_firmware 加 retry」寫成 disposition「root-caused → fix-applied-pending-verification」，被使用者直接糾正：「那只是 workaround，還不是正確解法，先不要那麼大張旗鼓好像完全解決了」。retry 沒有碰底層網路/連線層問題本身，只是讓測試在瞬斷時多撐幾次；即使測法讓姊妹專案（synocam-release-test）先採用過，那邊自己的驗證紀錄也承認效果未經確認。

**How to apply**：
- 任何「加重試」「加 catch 後 fallback」「加降級路徑」類的修法，回報時用「workaround」「緩解症狀」「撐過去」這類字眼，不用「解決」「修復根因」「fixed」。
- disposition 命名要反映實際狀態，例如 `workaround-applied-root-cause-still-unknown`，不要寫 `root-caused` 或 `fix-applied` 除非真的找到並修掉了成因本身。
- 不要在使用者還沒看到真實驗證結果前，就用宣傳式語氣描述「已解決」「四台都過了」——尤其當底層觸發率不明、單輪驗證可能根本沒觸發問題路徑時（見 [[project_srm_1_3_update]] 類似情境的驗證率教訓）。
- 套用範圍要保持謙虛，不要因為一步 workaround 生效就急著擴大套用到其他相似呼叫（例如這次使用者明確只要求包 `upgrade_firmware`，`factory_reset` 刻意先觀察不動）。
