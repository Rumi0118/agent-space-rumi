---
name: feedback-synocam-tests-must-be-model-generic
description: synocam-web-ui-autotest 測項要通用於全部 10 款攝影機型號；BC500/FC600/BC800Z/DC400 只是差異大的開發樣本，不得為特定機型設計或放寬
metadata:
  node_type: memory
  type: feedback
  originSessionId: 3a28b3cb-cfe0-44ab-8dd5-882d0b174ba2
  modified: 2026-10-07T17:00:58.673Z
---

synocam-web-ui-autotest 的測項最終是通用攝影機測項，目前已有 10 款機型；開發階段只挑 BC500、FC600、BC800Z、DC400 四台（功能差異大）當樣本。

**Why:** 使用者明說（2026-10-08）「請不要限定只有特定攝影機的情況，要讓他通用化」。

**How to apply:**
- 測項前置狀態（allow list、auto_block、SD 卡容量等）要由測項自己確立與還原，不依賴「這四台剛好如此」。
- 不做機型專屬分支、機型專屬門檻或「只在 X 機驗證」的結論；probe 結論要說明對其他機型的適用範圍與未驗證部分。
- 環境差異（如 FC600 的 16 GB 卡）先判斷是環境問題還是測項對環境的假設太窄；測項假設須能在任意機型成立，或明確宣告前置條件。
- 與 [[feedback-asset-changes-follow-current-asset-set-spec]] 相同精神：先看當前規格再動。
